#import "Shared.h"
#define QQ @"com.tencent.QQMusicMac"
BOOL audioRunning(pid_t pid);
NSString *recentTrack(void);
NSString *playerTitle(id app);
NSInteger playerState(id app);
BOOL showTrackAfterGap(CFTimeInterval start, CFTimeInterval now);
CGRect lyricRegion(CGSize size, BOOL detail);
BOOL playerUnavailable(NSRunningApplication *app);
@interface LyricFrame : NSObject
@property(nonatomic, strong) NSImage *picture;
@property(nonatomic, strong) NSData *outline;
@property CGRect bounds;
@property int sung;
@property int edge;
@end
LyricFrame *extractLine(CGImageRef image, BOOL detail);
BOOL advancingLine(LyricFrame *a, LyricFrame *b);
LyricFrame *extractBand(CGImageRef image, BOOL detail, int maxHeight);
