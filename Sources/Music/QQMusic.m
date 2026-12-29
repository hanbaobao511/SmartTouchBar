#import "QQMusic.h"
BOOL audioRunning(pid_t pid) {
    AudioObjectPropertyAddress a = {kAudioHardwarePropertyTranslatePIDToProcessObject,
                                    kAudioObjectPropertyScopeGlobal, 0};
    UInt32 size = 4, proc = 0, on = 0;
    if (AudioObjectGetPropertyData(kAudioObjectSystemObject, &a, sizeof(pid), &pid, &size, &proc) ||
        !proc)
        return NO;
    a.mSelector = kAudioProcessPropertyIsRunningOutput;
    return !AudioObjectGetPropertyData(proc, &a, 0, NULL, &size, &on) && on;
}
// When the player is on a different Space, QQ Music can hide AXWindows.
// Read only the latest local history entry. Never change the music library.
NSString *recentTrack(void) {
    NSString *path = [@"~/Library/Containers/com.tencent.QQMusicMac/Data/Library/Application "
                      @"Support/QQMusicMac/qqmusic.sqlite" stringByExpandingTildeInPath];
    sqlite3 *db = NULL;
    sqlite3_stmt *stmt = NULL;
    NSString *name = nil;
    if (sqlite3_open_v2(path.fileSystemRepresentation, &db, SQLITE_OPEN_READONLY, NULL) ==
        SQLITE_OK) {
        const char *q = "SELECT s.name || ' - ' || replace(s.singer,char(10),' / ') FROM "
                        "NEWFOLDERSONGS n JOIN SONGS s USING(id,type) JOIN NEWFOLDERS f USING(seq) "
                        "WHERE f.folderName='最近播放' ORDER BY n.rowid DESC LIMIT 1";
        if (!sqlite3_prepare_v2(db, q, -1, &stmt, NULL) && sqlite3_step(stmt) == SQLITE_ROW &&
            sqlite3_column_text(stmt, 0))
            name = [NSString stringWithUTF8String:(const char *)sqlite3_column_text(stmt, 0)];
    }
    sqlite3_finalize(stmt);
    if (db)
        sqlite3_close(db);
    return name;
}
NSString *playerTitle(id app) {
    for (id window in readAX((__bridge AXUIElementRef)app, @"AXWindows")) {
        for (id group in readAX((__bridge AXUIElementRef)window, @"AXChildren")) {
            if (![readAX((__bridge AXUIElementRef)group, @"AXDescription") isEqual:@"播放控制栏"])
                continue;
            for (id child in readAX((__bridge AXUIElementRef)group, @"AXChildren")) {
                NSString *text = readAX((__bridge AXUIElementRef)child, @"AXDescription");
                if ([text hasPrefix:@"歌曲名："])
                    return [[text substringFromIndex:4]
                        stringByReplacingOccurrencesOfString:@" - 歌手名："
                                                  withString:@" - "];
            }
        }
    }
    return nil;
}
NSInteger playerState(id app) {
    id menu = readAX((__bridge AXUIElementRef)app, @"AXMenuBar");
    if (menu)
        for (id item in readAX((__bridge AXUIElementRef)menu, @"AXChildren")) {
            if (![readAX((__bridge AXUIElementRef)item, @"AXTitle") isEqual:@"播放控制"])
                continue;
            for (id sub in readAX((__bridge AXUIElementRef)item, @"AXChildren"))
                for (id c in readAX((__bridge AXUIElementRef)sub, @"AXChildren")) {
                    NSString *t = readAX((__bridge AXUIElementRef)c, @"AXTitle");
                    if ([t isEqual:@"暂停"] || [t isEqual:@"暂停播放"])
                        return 1;
                    if ([t isEqual:@"播放"] || [t isEqual:@"继续播放"])
                        return 0;
                }
        }
    return -1;
}
BOOL showTrackAfterGap(CFTimeInterval start, CFTimeInterval now) {
    return start > 0 && now - start > 5.0;
}

@implementation LyricFrame
@end

// Coordinates are points in the QQ Music window, measured from its top left.
CGRect lyricRegion(CGSize size, BOOL detail) {
    if (size.width < 780 || size.height < 480)
        return CGRectZero;
    if (detail)
        return CGRectIntegral(CGRectMake(size.width * .09, size.height / 2 - 11,
                                         size.width * .47, 56));
    return CGRectIntegral(CGRectMake(300, size.height - 86,
                                     MIN(300, size.width / 2 - 372), 34));
}

BOOL playerUnavailable(NSRunningApplication *app) {
    if (!app || app.hidden)
        return YES;
    if (!AXIsProcessTrusted())
        return NO;
    AXUIElementRef ax = AXUIElementCreateApplication(app.processIdentifier);
    AXUIElementSetMessagingTimeout(ax, 0.12);
    NSArray *windows = readAX(ax, @"AXWindows");
    CFRelease(ax);
    // AXWindows may be empty on another Space; do not treat that as minimized.
    for (id w in windows)
        if ([readAX((__bridge AXUIElementRef)w, @"AXMinimized") boolValue])
            return YES;
    return NO;
}

// Use the background at both edges of each column so light and dark album
// gradients are removed without converting the currently sung text to white.
LyricFrame *extractBand(CGImageRef image, BOOL detail, int maxHeight) {
    if (!image)
        return nil;
    int w = (int)CGImageGetWidth(image), h = (int)CGImageGetHeight(image);
    if (w < 32 || w > 5000 || h < 32 || h > 200)
        return nil;
    CGColorSpaceRef color = CGColorSpaceCreateDeviceRGB();
    CGContextRef ctx = CGBitmapContextCreate(NULL, w, h, 8, 4*w, color,
        kCGImageAlphaPremultipliedLast | kCGBitmapByteOrder32Big);
    CGColorSpaceRelease(color);
    if (!ctx)
        return nil;
    CGContextDrawImage(ctx, CGRectMake(0, 0, w, h), image);
    unsigned char *pixels = CGBitmapContextGetData(ctx);
    int tint = (int)NUM(@"Tint");
    int palette[] = {0,0x2ceea8,0x4ebcff,0xffc649,0xffffff};
    int chosen = palette[tint >= 0 && tint <= 4 ? tint : 0];
    BOOL highlight = ON(@"Highlight");
    int left=w, right=-1, top=h, bottom=-1, sung=0, edge=0, ink=0;
    int stride = (w+3)/4;
    NSMutableData *mask = [NSMutableData dataWithLength:stride*((h+3)/4)];
    unsigned char *bins = mask.mutableBytes;
    int padding = detail ? 10 : 8;
    for (int x=0; x<w; x++) {
        unsigned char *a = pixels+4*(2*w+x), *b = pixels+4*((h-3)*w+x);
        for (int y=padding; y<h-padding; y++) {
            unsigned char *p = pixels + 4*(y*w+x);
            int hi=0, lo=255, dmax=0, delta[3];
            for (int k=0; k<3; k++) {
                int bg = (a[k]*(h-3-y)+b[k]*(y-2))/(h-5);
                delta[k] = p[k]-bg;
                dmax = MAX(dmax,abs(delta[k]));
                hi=MAX(hi,p[k]);
                lo=MIN(lo,p[k]);
            }
            int chroma=MAX(delta[0],MAX(delta[1],delta[2]))-MIN(delta[0],MIN(delta[1],delta[2]));
            BOOL colored = hi-lo>33 && chroma>32;
            int alpha = MIN(255,MAX(0,(dmax-(detail ? 25 : 12))*(detail ? 3 : 2)));
            if (p[3]<100 || alpha<40) {
                memset(p,0,4);
                continue;
            }
            if (alpha>110) {
                ink++;
                left=MIN(left,x);right=MAX(right,x);
                top=MIN(top,y);bottom=MAX(bottom,y);
                bins[(y/4)*stride+x/4]++;
                if (colored) {
                    sung++;
                    edge=MAX(edge,x);
                }
            }
            int rgb = highlight && colored ? (p[0]<<16 | p[1]<<8 | p[2]) : 0xffffff;
            if (chosen && (!highlight || colored))
                rgb=chosen;
            if (highlight && !colored && chosen==0xffffff)
                rgb=0x969696;
            for (int k=0;k<3;k++)
                p[k]=((rgb>>(16-8*k))&255)*alpha/255;
            p[3]=alpha;
        }
    }
    memset(pixels,0,4*w*padding);
    memset(pixels+4*w*(h-padding),0,4*w*padding);
    LyricFrame *f=nil;
    if (ink>28 && right-left>5 && bottom-top>6 && bottom-top<maxHeight
        && ink < w*h*0.45) {
        CGImageRef result=CGBitmapContextCreateImage(ctx);
        f=[LyricFrame new];
        f.picture=[[NSImage alloc] initWithCGImage:result size:NSMakeSize(w,h)];
        f.outline=mask;
        f.bounds=CGRectMake(left, top, right-left+1, bottom-top+1);
        f.sung=sung;
        f.edge=edge;
        CGImageRelease(result);
    }
    CGContextRelease(ctx);
    return f;
}

BOOL advancingLine(LyricFrame *a, LyricFrame *b) {
    if (!a || !b || b.sung < 25)
        return NO;
    return abs(b.edge - a.edge) >= 3 && abs(b.sung - a.sung) >= 18;
}

LyricFrame *extractLine(CGImageRef image, BOOL detail) {
    return extractBand(image, detail, detail ? 78 : 43);
}
