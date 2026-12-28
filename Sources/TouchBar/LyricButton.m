#import "LyricButton.h"

@implementation LyricButton {
    CALayer *strip;
    NSUInteger sentence;
    NSSize pictureSize;
}

- (void)displayPicture:(NSImage *)image sentence:(NSUInteger)key {
    if (!strip) {
        self.wantsLayer = YES;
        self.layer.masksToBounds = YES;
        strip = [CALayer layer];
        strip.actions = @{@"contents": NSNull.null, @"bounds": NSNull.null,
                          @"position": NSNull.null};
        [self.layer addSublayer:strip];
    }
    // Replace karaoke pixels without resetting the current sentence's animation.
    strip.contents = (__bridge id)[image CGImageForProposedRect:NULL context:nil hints:nil];
    if (sentence == key && NSEqualSizes(pictureSize, image.size))
        return;
    sentence = key;
    pictureSize = image.size;
    [self positionStrip];
}

- (void)setFrameSize:(NSSize)size {
    BOOL changed = !NSEqualSizes(size, self.frame.size);
    [super setFrameSize:size];
    if (changed && strip)
        [self positionStrip];
}

- (void)positionStrip {
    [strip removeAnimationForKey:@"lyricScroll"];
    CGFloat width = self.bounds.size.width;
    CGFloat overflow = pictureSize.width - width;
    strip.frame = NSMakeRect(MAX(0, round(-overflow / 2)),
                             round((self.bounds.size.height - pictureSize.height) / 2),
                             pictureSize.width, pictureSize.height);
    if (width <= 0 || overflow <= 0)
        return;
    CABasicAnimation *scroll = [CABasicAnimation animationWithKeyPath:@"transform.translation.x"];
    scroll.fromValue = @0;
    scroll.toValue = @(-overflow);
    scroll.beginTime = [strip convertTime:CACurrentMediaTime() fromLayer:nil] + 0.4;
    scroll.duration = MIN(4, MAX(0.6, overflow / 52));
    scroll.fillMode = kCAFillModeForwards;
    scroll.removedOnCompletion = NO;
    [strip addAnimation:scroll forKey:@"lyricScroll"];
}
@end
