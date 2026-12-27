#import "QQMusic.h"
id findLyricItem(AXUIElementRef el, int depth) {
    if (depth > 4)
        return nil;
    if (depth >= 3) {
        NSString *title = readAX(el, @"AXTitle");
        if ([title isEqual:@"打开桌面歌词"] || [title isEqual:@"关闭桌面歌词"])
            return (__bridge id)el;
    }
    if (depth < 4)
        for (id child in readAX(el, @"AXChildren")) {
            id result = findLyricItem((__bridge AXUIElementRef)child, depth + 1);
            if (result)
                return result;
        }
    return nil;
}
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
// Trim transparent margins without saving any images.
NSImage *trim(CGImageRef img, BOOL fallback, NSData **shape, CGRect *bounds) {
    NSInteger tint = NUM(@"Tint");
    BOOL highlight = ON(@"Highlight");
    unsigned char colors[][3] = {
        {0, 0, 0}, {44, 238, 168}, {78, 188, 255}, {255, 198, 73}, {255, 255, 255}};

    if (!img)
        return nil;
    size_t w = CGImageGetWidth(img), h = CGImageGetHeight(img);
    if (!w || !h || w > 8192 || h > 2048)
        return nil;
    unsigned char *pixels = calloc(w * h, 4);
    if (!pixels)
        return nil;
    CGColorSpaceRef rgb = CGColorSpaceCreateDeviceRGB();
    CGContextRef c = CGBitmapContextCreate(
        pixels, w, h, 8, w * 4, rgb, kCGImageAlphaPremultipliedLast | kCGBitmapByteOrder32Big);
    CGColorSpaceRelease(rgb);
    if (!c) {
        free(pixels);
        return nil;
    }
    CGContextDrawImage(c, CGRectMake(0, 0, w, h), img);
    NSMutableData *outline = [NSMutableData dataWithLength:((w + 3) / 4) * ((h + 3) / 4)];
    unsigned char *bins = outline.mutableBytes;
    int left = (int)w, right = -1, top = (int)h, bottom = -1;
    int last = -1;
    for (int y = 0; y < h; y++) {
        if (last >= 0 && last - top > 7 && y - last > 8)
            break;
        unsigned char bg[4];
        memcpy(bg, pixels + 4 * (y * w + 3), 4);
        for (int x = 0; x < w; x++) {
            unsigned char *p = pixels + 4 * (y * w + x);
            if (fallback) {
                if (x < 14 || x >= w - 14) {
                    memset(p, 0, 4);
                    continue;
                }
                int d = 0;
                for (int k = 0; k < 4; k++)
                    d = MAX(d, abs((int)p[k] - bg[k]));
                if (d < 25) {
                    memset(p, 0, 4);
                    continue;
                }
            }
            if (!fallback && p[3] > 0 && MAX(MAX(p[0], p[1]), p[2]) < p[3] * 0.5)
                p[0] = p[1] = p[2] = p[3];
            if (p[3] > 95) {
                int delta = MAX(MAX(p[0], p[1]), p[2]) - MIN(MIN(p[0], p[1]), p[2]);
                if (!highlight || delta > 32) {

                    if (!highlight && !tint)
                        p[0] = p[1] = p[2] = p[3];
                    else if (tint > 0 && tint <= 4)
                        for (int k = 0; k < 3; k++)
                            p[k] = colors[tint][k] * p[3] / 255;
                }
                bins[(y / 4) * ((w + 3) / 4) + x / 4]++;
                last = y;
                left = MIN(left, x);
                right = MAX(right, x);
                top = MIN(top, y);
                bottom = MAX(bottom, y);
            }
        }
    }
    *shape = outline;
    CGImageRef normalized = CGBitmapContextCreateImage(c);
    CGContextRelease(c);
    free(pixels);
    if (right - left < 5 || bottom - top < 3 || bottom - top > h * 0.83) {
        CGImageRelease(normalized);
        return nil;
    }
    *bounds = CGRectMake(left, top, right - left + 1, bottom - top + 1);
    NSImage *result = [[NSImage alloc] initWithCGImage:normalized size:NSMakeSize(w, h)];
    CGImageRelease(normalized);
    return result;
}

BOOL showTrackAfterGap(CFTimeInterval start, CFTimeInterval now) {
    return start > 0 && now - start > 5.0;
}
