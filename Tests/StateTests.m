#import "AI/TaskMonitor.h"
#import "Music/QQMusic.h"
#import <assert.h>

// Generated strokes only. No QQ Music content, screen access or settings changes.
static LyricFrame *synthetic(BOOL detail, int progress) {
    size_t w=340,h=detail ? 112 : 68;
    CGColorSpaceRef cs=CGColorSpaceCreateDeviceRGB();
    CGContextRef c=CGBitmapContextCreate(NULL,w,h,8,4*w,cs,
        kCGImageAlphaPremultipliedLast | kCGBitmapByteOrder32Big);
    CGColorSpaceRelease(cs);
    CGContextSetRGBFillColor(c, .95, .94, .92, 1);
    CGContextFillRect(c,CGRectMake(0,0,w,h));
    for (int i=0;i<10;i++) {
        if (i>=progress)
            CGContextSetRGBFillColor(c,.15,.15,.15,1);
        else if (detail)
            CGContextSetRGBFillColor(c,.97,.45,.2,1);
        else
            CGContextSetRGBFillColor(c,.18,.76,.49,1);
        CGContextFillRect(c,CGRectMake(18+i*25,h/2-12,12,24));
    }
    CGImageRef image=CGBitmapContextCreateImage(c);
    LyricFrame *f=extractLine(image,detail);
    CGImageRelease(image);
    CGContextRelease(c);
    return f;
}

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
        CGSize window = CGSizeMake(1046,670);
        CGRect bar = lyricRegion(window,NO), page = lyricRegion(window,YES);
        assert(CGRectGetMaxY(bar)<window.height && bar.origin.x==300);
        assert(CGRectGetMidY(page)==352 && page.origin.x<110);
        assert(CGRectIsEmpty(lyricRegion(CGSizeMake(300,100),NO)));
        LyricFrame *a = [LyricFrame new], *b = [LyricFrame new];
        a.edge = b.edge = 88;
        a.sung = b.sung = 470;
        assert(!advancingLine(nil,b));
        assert(!advancingLine(a,b));
        b.sung=890;
        b.edge=140;
        assert(advancingLine(a,b));
        for (int detail=0; detail<2; detail++) {
            LyricFrame *start=synthetic(detail,2);
            LyricFrame *end=synthetic(detail,8);
            assert(start && end && end.sung>start.sung && end.edge>start.edge);
            assert(CGRectEqualToRect(start.bounds,end.bounds));
            assert(advancingLine(start,end) && !advancingLine(end,end));
        }
        assert(!extractLine(NULL,NO));
        puts("Task transitions, playback regions, motion and timing passed.");
    }
    return 0;
}
