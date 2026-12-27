#import "Shared.h"
#define QQ @"com.tencent.QQMusicMac"
id findLyricItem(AXUIElementRef el, int depth);
BOOL audioRunning(pid_t pid);
NSString *recentTrack(void);
NSString *playerTitle(id app);
NSInteger playerState(id app);
NSImage *trim(CGImageRef img, BOOL fallback, NSData **shape, CGRect *bounds);
BOOL showTrackAfterGap(CFTimeInterval start, CFTimeInterval now);
