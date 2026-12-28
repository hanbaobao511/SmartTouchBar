#import "Ticker.h"
@implementation Ticker {
    CATextLayer *headline;
    NSTimer *timer;
}
- (instancetype)initWithFrame:(NSRect)frame {
    if ((self = [super initWithFrame:frame])) {
        self.bordered = NO;
        self.title = @"";
        self.wantsLayer = YES;
        self.layer.masksToBounds = YES;
        self.target = self;
        self.action = @selector(open:);
        // A view-backed label rasterizes only its initially visible portion on Touch Bar.
        headline = [CATextLayer layer];
        headline.contentsScale = 2;
        headline.actions = @{@"string":NSNull.null, @"position":NSNull.null, @"bounds":NSNull.null};
        [self.layer addSublayer:headline];
    }
    return self;
}
- (NSView *)hitTest:(NSPoint)p {
    return [super hitTest:p] ? self : nil;
}
- (void)mouseDown:(NSEvent *)event {
    self.pressedStory = self.story;
    [super mouseDown:event];
    self.pressedStory = nil;
}
- (void)open:(id)sender {
    NSDictionary *row = self.pressedStory ?: self.story;
    self.pressedStory = nil;
    if (row && self.openStory) self.openStory(row);
}
- (void)setFrameSize:(NSSize)size {
    BOOL changed = !NSEqualSizes(size, self.frame.size);
    [super setFrameSize:size];
    if (changed) [self restart];
}
- (void)setHidden:(BOOL)hidden {
    BOOL changed = hidden != self.hidden;
    [super setHidden:hidden];
    if (changed) [self restart];
}
- (void)setStory:(NSDictionary *)story {
    if ([_story isEqual:story] || _story == story) return;
    BOOL animate = _story && story && !self.hidden &&
        !NSWorkspace.sharedWorkspace.accessibilityDisplayShouldReduceMotion;
    _story = [story copy];
    if (animate) {
        CATransition *push = [CATransition animation];
        push.type = kCATransitionPush;
        push.subtype = kCATransitionFromBottom;
        push.duration = 0.38;
        [self.layer addAnimation:push forKey:@"next"];
    }
    [self restart];
}
- (void)restart {
    [timer invalidate];
    timer = nil;
    [headline removeAnimationForKey:@"scroll"];
    if (!_story || self.hidden || self.bounds.size.width < 1) {
        headline.string = @"";
        return;
    }
    NSString *title = _story[@"title"];
    self.accessibilityLabel = title;
    int colors[] = {0xffffff, 0xc2c6cc, 0x70bcff, 0x50e7b0, 0xffce68};
    NSColor *color = rgb(colors[MIN(4, MAX(0, NUM(@"NewsColor")))]);
    if ([[PREF arrayForKey:@"NewsRead"] containsObject:_story[@"url"]])
        color = [color colorWithAlphaComponent:0.65];
    CGFloat size = NUM(@"NewsSize") ?: NUM(@"ClockSize");
    NSAttributedString *text = styled(title, size, color);
    headline.string = text;
    CGFloat width = ceil(text.size.width) + 2, height = ceil(text.size.height) + 1;
    CGFloat overflow = MAX(0, width - self.bounds.size.width);
    headline.frame = NSMakeRect(MAX(0, round((self.bounds.size.width - width)/2)),
        round((self.bounds.size.height - height)/2),width,height);
    double duration = MAX(3, NUM(@"NewsSeconds"));
    if (overflow > 0) {
        CABasicAnimation *scroll = [CABasicAnimation animationWithKeyPath:@"transform.translation.x"];
        scroll.fromValue = @0;
        scroll.toValue = @(-overflow);
        scroll.beginTime = [headline convertTime:CACurrentMediaTime() fromLayer:nil] + 1;
        scroll.duration = overflow / 42;
        scroll.fillMode = kCAFillModeForwards;
        scroll.removedOnCompletion = NO;
        [headline addAnimation:scroll forKey:@"scroll"];
        duration = MAX(duration, scroll.duration + 2.2);
    }
    __weak Ticker *weak = self;
    timer = [NSTimer scheduledTimerWithTimeInterval:duration repeats:NO block:^(NSTimer *t) {
        Ticker *view = weak;
        if (view.advance) view.advance();
    }];
}
@end
