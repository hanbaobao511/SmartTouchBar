#import "Shared.h"

typedef NS_ENUM(NSInteger, MusicPlayer) {
    PlayerAutomatic = 0,
    PlayerQQ = 1,
    PlayerCloud = 2
};

// A negative state means closed, 0 means idle and 1 means playing.
MusicPlayer choosePlayer(MusicPlayer preference, MusicPlayer current, int qq, int cloud);
NSRunningApplication *cloudMusicApp(void);

@class LyricFrame;
NSString *cloudTrack(pid_t pid);
BOOL cloudLyricWindow(CGSize size, NSInteger layer, NSString *title);
LyricFrame *cloudLyricLine(CGImageRef image);
NSInteger cloudPlaybackState(pid_t pid);
CGRect cloudDetailRegion(CGSize size);
LyricFrame *cloudDetailLine(CGImageRef image);
