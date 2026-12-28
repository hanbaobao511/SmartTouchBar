#import "TouchBar/Board.h"
#import <assert.h>

// Offscreen AppKit geometry checks. No hardware, permissions or network required.
int main(void) {
    @autoreleasepool {
        [NSApplication sharedApplication];
        Board *board = [[Board alloc] initWithFrame:NSMakeRect(0, 0, 621, 30)];
        board.lyric = [NSButton new];
        board.ticker = [[Ticker alloc] initWithFrame:NSZeroRect];
        [board addSubview:board.lyric];
        [board addSubview:board.ticker];
        for (NSNumber *width in @[ @420, @500, @621, @685, @800, @1004 ]) {
            [board setFrameSize:NSMakeSize(width.doubleValue, 30)];
            for (int mask = 0; mask < 8; mask++) {
                board.lyricsVisible = (mask & 1) != 0;
                board.ticker.story = (mask & 2) ? @{@"title":@"资讯标题测试",
                                                   @"url":@"https://example.org"} : nil;
                for (int alerts = 0; alerts <= 3; alerts++) {
                    board.modes = @[ @(alerts ? 2 : 0), @(alerts > 1), @(alerts > 2) ];
                    for (NSNumber *point in @[ @14, @16, @18, @20, @22, @24 ]) {
                        int size = point.intValue;
                        NSString *clock = (mask & 4) ? @"2026年12月28日 周一 20:20:33" : @"";
                        board.clockText.attributedStringValue = styled(clock, size, NSColor.whiteColor);
                        [board arrange];
                        NSMutableArray *visible = [NSMutableArray array];
                        for (NSView *view in board.subviews) {
                            if (view.hidden) continue;
                            assert(NSMinX(view.frame) >= 0 && NSMaxX(view.frame) <= width.doubleValue);
                            for (NSView *other in visible)
                                assert(!NSIntersectsRect(view.frame, other.frame));
                            [visible addObject:view];
                        }
                        assert(board.lyric.hidden == !(mask & 1));
                        if ((mask & 2) && width.intValue >= 621) assert(!board.ticker.hidden);
                    }
                }
            }
        }
        puts("1152 layout combinations passed.");
    }
    return 0;
}
