#import "AI/TaskMonitor.h"
#import "Music/QQMusic.h"
#import <assert.h>

// Synthetic status fields only. This test never opens a live database or AX window.
int main(void) {
    @autoreleasepool {
        TaskMonitor *monitor = [TaskMonitor new];
        for (int i = 0; i < 2; i++) {
            [monitor compare:@{@"old" : @[ @"completed", @1 ]} index:i];
            assert([monitor statusAtIndex:i] == 0);
            [monitor compare:@{@"new" : @[ i ? @"working" : @"inProgress", @0 ]} index:i];
            [monitor compare:@{@"new" : @[ @"completed", @2 ]} index:i];
            assert([monitor statusAtIndex:i] == 1);
            [monitor clear:i];
            [monitor compare:@{@"new" : @[ @"completed", @2 ]} index:i];
            assert([monitor statusAtIndex:i] == 0);
        }
        Hints idle = {.nodes = 20, .web = YES, .list = YES, .bubbles = 1, .read = 1};
        [monitor observe:idle index:2];
        assert([monitor statusAtIndex:2] == 0);
        Hints streaming = {.nodes = 22, .web = YES, .list = YES, .bubbles = 2};
        [monitor observe:streaming index:2];
        idle.bubbles = 2;
        [monitor observe:idle index:2];
        assert([monitor statusAtIndex:2] == 1);
        [monitor clear:2];
        [monitor observe:idle index:2];
        assert([monitor statusAtIndex:2] == 0);
        Hints request = {
            .nodes = 25, .web = YES, .accept = 1, .cancel = 1, .dialog = YES, .bubbles = 2};
        [monitor observe:request index:2];
        assert([monitor statusAtIndex:2] == 2);
        [monitor observe:idle index:2];
        [monitor observe:idle index:2];
        assert([monitor statusAtIndex:2] == 1);
        assert(!showTrackAfterGap(0, 42));
        assert(!showTrackAfterGap(10, 15));
        assert(showTrackAfterGap(10, 15.01));
        puts("Task transitions and lyric timing passed.");
    }
    return 0;
}
