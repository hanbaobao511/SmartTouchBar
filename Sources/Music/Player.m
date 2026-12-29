#import "QQMusic.h"
#import "Player.h"

MusicPlayer choosePlayer(MusicPlayer preference, MusicPlayer current, int qq, int cloud) {
    if (preference == PlayerQQ || preference == PlayerCloud)
        return preference;
    // Keep the current source on ties, including during a brief overlap.
    if (qq == cloud && current != PlayerAutomatic)
        return current;
    return cloud > qq ? PlayerCloud : PlayerQQ;
}

NSRunningApplication *cloudMusicApp(void) {
    for (NSString *identifier in @[@"com.netease.163music", @"com.netease.cloudmusic"]) {
        NSRunningApplication *app =
            [NSRunningApplication runningApplicationsWithBundleIdentifier:identifier].firstObject;
        if (app) return app;
    }
    return nil;
}

NSString *cloudTrack(pid_t pid) {
    AXUIElementRef app = AXUIElementCreateApplication(pid);
    AXUIElementSetMessagingTimeout(app, 0.12);
    id window = readAX(app, @"AXMainWindow");
    CFRelease(app);
    if (!window) return nil;
    NSString *title = readAX((__bridge AXUIElementRef)window, @"AXTitle");
    if (![title isKindOfClass:NSString.class]) return nil;
    for (NSString *suffix in @[@" - 网易云音乐", @" - NetEase Cloud Music"])
        if ([title hasSuffix:suffix])
            title = [title substringToIndex:title.length - suffix.length];
    return [title containsString:@" - "] && title.length < 200 ? title : nil;
}

BOOL cloudLyricWindow(CGSize size, NSInteger layer, NSString *title) {
    if (layer == 1000 || size.width < 220 || size.width > 2500 || size.height < 24 || size.height > 240 ||
        size.width < 3 * size.height)
        return NO;
    BOOL named = title.length && ([title containsString:@"歌词"] ||
                                  [title localizedCaseInsensitiveContainsString:@"lyric"]);
    return named || (layer > 0 && (!title.length || [title isEqual:@"网易云音乐"]));
}

// Find the dominant text band in a transparent floating window. Reject opaque
// panels and small toolbar rows. Line-by-line lyrics need no moving color edge.
LyricFrame *cloudLyricLine(CGImageRef image) {
    if (!image) return nil;
    int w = (int)CGImageGetWidth(image), h = (int)CGImageGetHeight(image);
    if (w < 32 || w > 5000 || h < 32 || h > 480) return nil;
    CGColorSpaceRef space = CGColorSpaceCreateDeviceRGB();
    CGContextRef ctx = CGBitmapContextCreate(NULL,w,h,8,4*w,space,
        kCGImageAlphaPremultipliedLast | kCGBitmapByteOrder32Big);
    CGColorSpaceRelease(space);
    if (!ctx) return nil;
    CGContextDrawImage(ctx,CGRectMake(0,0,w,h),image);
    unsigned char *pixels = CGBitmapContextGetData(ctx);
    int start = 0, end = 0, score = 0, best = 0, top = 0, bottom = 0;
    for (int y = 0; y <= h; y++) {
        int ink = 0, clear = 0;
        if (y < h) {
            for (int x = 0; x < w; x++) {
                unsigned char *p = pixels + 4*(y*w+x);
                if (p[3] < 85) clear++;
                if (p[3] > 140 && MAX(p[0],MAX(p[1],p[2])) > 90) ink++;
            }
        }
        if (ink >= 3 && clear >= w/8) {
            if (!score) start = y;
            end = y+1;
            score += ink;
        } else if (score && (y == h || y-end >= 2)) {
            if (end-start >= 12 && end-start <= 148 && score > best) {
                best = score;
                top = start;
                bottom = end;
            }
            score = 0;
        }
    }
    CGContextRelease(ctx);
    if (best < 60) return nil;
    int y = MAX(0,top-12);
    CGImageRef row = CGImageCreateWithImageInRect(image, CGRectMake(0,y,w,MIN(h,bottom+12)-y));
    if (!row) return nil;
    LyricFrame *frame = extractBand(row,YES,150);
    CGImageRelease(row);
    return frame;
}

// NetEase 3.1.8 exposes the action available to the user, not the current state.
NSInteger cloudPlaybackState(pid_t pid) {
    AXUIElementRef app = AXUIElementCreateApplication(pid);
    AXUIElementSetMessagingTimeout(app, 0.12);
    id bar = readAX(app, @"AXMenuBar");
    CFRelease(app);
    if (!bar) return -1;
    for (id item in readAX((__bridge AXUIElementRef)bar, @"AXChildren")) {
        NSString *title = readAX((__bridge AXUIElementRef)item, @"AXTitle");
        if (![title isEqual:@"控制"] && ![title isEqual:@"Controls"]) continue;
        for (id menu in readAX((__bridge AXUIElementRef)item, @"AXChildren")) {
            for (id action in readAX((__bridge AXUIElementRef)menu, @"AXChildren")) {
                NSString *name = readAX((__bridge AXUIElementRef)action, @"AXTitle");
                if ([name isEqual:@"暂停"] || [name isEqual:@"Pause"]) return 1;
                if ([name isEqual:@"播放"] || [name isEqual:@"Play"]) return 0;
            }
        }
    }
    return -1;
}

CGRect cloudDetailRegion(CGSize size) {
    if (size.width < 780 || size.height < 480) return CGRectZero;
    return CGRectIntegral(CGRectMake(size.width * .50, size.height * .492 - 76,
                                     size.width * .465, 152));
}

// In the 3.1.8 detail view the active row is bright, with muted rows above
// and below on a dark album gradient. Ignore the white library background.
LyricFrame *cloudDetailLine(CGImageRef image) {
    if (!image) return nil;
    int w = (int)CGImageGetWidth(image), h = (int)CGImageGetHeight(image);
    if (w < 100 || w > 5000 || h < 220 || h > 400) return nil;
    CGColorSpaceRef space = CGColorSpaceCreateDeviceRGB();
    CGContextRef ctx = CGBitmapContextCreate(NULL,w,h,8,4*w,space,
        kCGImageAlphaPremultipliedLast | kCGBitmapByteOrder32Big);
    CGColorSpaceRelease(space);
    if (!ctx) return nil;
    CGContextDrawImage(ctx,CGRectMake(0,0,w,h),image);
    unsigned char *pixels = CGBitmapContextGetData(ctx);
    // The client centers the whole active block. A translation shifts the
    // original about 30 pixels above the midpoint on a 2x capture.
    int dark = 0, bright[400] = {0}, sideInk = 0;
    for (int y = 0; y < h; y++) {
        unsigned char *edge = pixels + 4*y*w;
        int bg = (edge[0]+2*edge[1]+edge[2])/4;
        for (int x = 0; x < w; x += 2) {
            unsigned char *p = edge + 4*x;
            int v = (p[0]+2*p[1]+p[2])/4;
            if (p[3] > 200 && v < 175) dark++;
            if (v >= 195 && v - bg > 60) bright[y]++;
            if (abs(y-h/2) > 65 && v-bg > 28 && v < 195) sideInk++;
        }
    }
    CGContextRelease(ctx);
    if (dark < w*h*.35 || sideInk < 18) return nil;

    int start = 0, end = 0, weight = 0, count = 0;
    int tops[3], bottoms[3];
    for (int y = 0; y <= h; y++) {
        if (y < h && bright[y] >= 2) {
            if (!weight) start = y;
            end = y;
            weight += bright[y];
        } else if (weight && (y == h || y-end > 5)) {
            if (weight >= 28 && end-start >= 12 && end-start <= 60) {
                if (count == 3) return nil;
                tops[count] = start;
                bottoms[count++] = end;
            }
            weight = 0;
        }
    }
    if (!count || abs(tops[0]+bottoms[count-1]-h) > 68) return nil;
    int top = tops[0], bottom = bottoms[0];
    int pad = count > 1 ? MIN(12, (tops[1]-bottom)/2) : 12;
    if (pad < 5 || top < pad || bottom+pad >= h) return nil;
    CGImageRef row = CGImageCreateWithImageInRect(image, CGRectMake(0,top-pad,w,bottom-top+2*pad+1));
    if (!row) return nil;
    LyricFrame *frame = extractLine(row,YES);
    CGImageRelease(row);
    return frame;
}
