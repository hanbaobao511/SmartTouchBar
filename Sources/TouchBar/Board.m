#import "Board.h"
@implementation ClockLabel
- (void)drawRect:(NSRect)dirty {
    NSAttributedString *t = self.attributedStringValue;
    NSSize s = t.size;
    CGFloat scale = MIN(1, self.bounds.size.width / MAX(1, s.width));
    [NSGraphicsContext saveGraphicsState];
    NSAffineTransform *transform = [NSAffineTransform transform];
    [transform scaleBy:scale];
    [transform concat];
    [t drawAtPoint:NSMakePoint(0, round((self.bounds.size.height / scale - s.height) / 2))];
    [NSGraphicsContext restoreGraphicsState];
}
@end
@implementation Board
- (NSSize)intrinsicContentSize {
    return NSMakeSize(NSViewNoIntrinsicMetric, 30);
}
- (instancetype)initWithFrame:(NSRect)f {
    if ((self = [super initWithFrame:f])) {
        self.wantsLayer = YES;
        _clockText = [[ClockLabel alloc] initWithFrame:NSZeroRect];
        _clockText.bordered = NO;
        _clockText.drawsBackground = NO;
        _clockText.editable = NO;
        _clockText.selectable = NO;
        _clockText.alignment = NSTextAlignmentCenter;
        _clockText.usesSingleLineMode = YES;
        _clockText.maximumNumberOfLines = 1;
        _clockText.lineBreakMode = NSLineBreakByClipping;
        [self addSubview:_clockText];
        NSMutableArray *btns = [NSMutableArray array], *seps = [NSMutableArray array];
        for (int i = 0; i < 3; i++) {
            NSButton *b = [NSButton buttonWithTitle:@"" target:nil action:NULL];
            b.bordered = NO;
            b.tag = i;
            b.imagePosition = NSImageLeading;
            b.imageScaling = NSImageScaleNone;
            NSURL *url =
                [NSWorkspace.sharedWorkspace URLForApplicationWithBundleIdentifier:appIDs()[i]];
            if (url) {
                NSImage *icon = [[NSWorkspace.sharedWorkspace iconForFile:url.path] copy];
                icon.size = NSMakeSize(19, 19);
                b.image = icon;
            }
            [self addSubview:b];
            [btns addObject:b];
        }
        // Clock, lyrics, ticker and three alerts need up to five dividers.
        for (int i = 0; i < 5; i++) {
            NSView *sep = [NSView new];
            sep.wantsLayer = YES;
            sep.layer.backgroundColor = rgb(0x41434a).CGColor;
            [self addSubview:sep];
            [seps addObject:sep];
        }
        _badges = btns;
        _separators = seps;
        _modes = @[ @0, @0, @0 ];
    }
    return self;
}
- (void)setFrameSize:(NSSize)s {
    [super setFrameSize:s];
    [self arrange];
}
- (void)arrange {
    if (!self.lyric || self.bounds.size.width < 40)
        return;
    CGFloat w = self.bounds.size.width - 2, h = self.bounds.size.height;
    BOOL lyrics = self.lyricsVisible;
    NSMutableArray *order = [NSMutableArray array];
    for (int severity = 2; severity >= 1; severity--)
        for (int i = 0; i < 3; i++)
            if ([_modes[i] intValue] == severity)
                [order addObject:@(i)];
    CGFloat cw =
        _clockText.stringValue.length ? ceil(_clockText.attributedStringValue.size.width) + 2 : 0;
    // Keep room for three compact alerts and at least one readable content slot.
    CGFloat gap = 10;
    CGFloat compactAlerts = order.count * (28 + gap);
    CGFloat minimum = (lyrics || _ticker.story) ? 110 : 0;
    if (lyrics && _ticker.story && w >= 600)
        minimum = 220;
    cw = MIN(cw, MAX(0, w - compactAlerts - minimum));
    // Neither edge depends on the width of the current lyric.
    BOOL news = _ticker.story != nil;
    NSString *layout = [NSString stringWithFormat:@"%.0f-%.0f-%.0f-%@-%ld-%d-%d-%ld", w, h, cw, _modes,
                                                  (long)NUM(@"Style"), lyrics, news, (long)NUM(@"NewsWidth")];
    if ([layout isEqual:_lastLayout])
        return;
    if (_lastLayout && ON(@"Fade") && self.window &&
        !NSWorkspace.sharedWorkspace.accessibilityDisplayShouldReduceMotion) {
        CATransition *fade = [CATransition animation];
        fade.duration = 0.13;
        fade.type = kCATransitionFade;
        [self.layer addAnimation:fade forKey:@"modules"];
    }
    _lastLayout = layout;
    NSInteger style = NUM(@"Style");
    CGFloat aw = 0;
    NSInteger count = (NSInteger)order.count + (cw > 0) + lyrics + news;
    CGFloat spacing = gap * MAX(0, count - 1);
    CGFloat reserved = (news ? 205 : 0) + (lyrics ? (news ? 135 : 200) : 0);
    for (;;) {
        aw = 0;
        for (NSNumber *num in order) {
            int i = num.intValue;
            NSButton *b = _badges[i];
            BOOL wait = [_modes[i] intValue] == 2;
            NSString *text = wait ? L(@"待确认") : L(@"已完成");
            NSString *name = L(names()[i]);
            if (style == 0)
                text = [NSString stringWithFormat:@"%@ %@", name, text];
            if (style == 2)
                text = @"";
            b.attributedTitle = styled(text, 13, rgb(wait ? 0xffc15a : 0x51e5ae));
            b.imagePosition = style == 2 ? NSImageOnly : NSImageLeading;
            b.toolTip = [name stringByAppendingString:wait ? L(@" 待确认") : L(@" 已完成")];
            b.wantsLayer = YES;
            b.layer.cornerRadius = 5;
            b.layer.borderWidth = style == 2 ? 1 : 0;
            b.layer.borderColor = rgb(wait ? 0xffc15a : 0x51e5ae).CGColor;
            aw += ceil(b.attributedTitle.size.width) + 28;
        }
        if (cw + aw + reserved + spacing <= w || style == 2 || !order.count)
            break;
        style++;
    }
    // Collapse news only when even icon-only alerts leave too little space.
    CGFloat available = w - cw - aw - spacing;
    if (lyrics && news && available < 200)
        news = NO;
    CGFloat left = 0, right = w;
    for (NSView *v in _separators)
        v.hidden = YES;
    for (NSButton *b in _badges)
        b.hidden = YES;
    _clockText.hidden = !cw;
    if (cw) {
        _clockText.frame = NSMakeRect(left, 0, cw, h);
        left += cw;
    }
    NSUInteger sepIndex = 0;
    for (NSNumber *num in order.reverseObjectEnumerator) {
        NSButton *b = _badges[num.intValue];
        CGFloat width = ceil(b.attributedTitle.size.width) + 28;
        right -= width;
        b.frame = NSMakeRect(right, round((h - 23) / 2), width, 23);
        b.hidden = NO;
        if (![num isEqual:order.firstObject] || lyrics || news) {
            right -= gap;
            NSView *sep = _separators[sepIndex++];
            sep.hidden = NO;
            sep.frame = NSMakeRect(right + gap / 2, round((h - 15) / 2), 1, 15);
        }
    }
    if (cw && (lyrics || news)) {
        NSView *sep = _separators[sepIndex++];
        sep.hidden = NO;
        sep.frame = NSMakeRect(left + gap / 2, round((h - 15) / 2), 1, 15);
        left += gap;
    }
    _ticker.hidden = !news;
    if (news) {
        CGFloat space = MAX(0, right - left - (lyrics ? gap : 0));
        CGFloat width = space;
        if (lyrics) {
            NSInteger percent = NUM(@"NewsWidth");
            // A stable lyric slot avoids restarting the ticker on every new line.
            CGFloat lyricSlot = MIN(164, round(space * 0.40));
            width = percent ? round(w * percent / 100.) : space - lyricSlot;
            width = MAX(100, MIN(width, space - 90));
        }
        right -= width;
        _ticker.frame = NSMakeRect(right, 0, width, h);
        if (lyrics) {
            right -= gap;
            NSView *sep = _separators[sepIndex++];
            sep.hidden = NO;
            sep.frame = NSMakeRect(right + gap / 2, round((h - 15) / 2), 1, 15);
        }
    }
    _lyric.hidden = !lyrics;
    _lyric.frame = NSMakeRect(left, 0, MAX(0, right - left), h);
}
@end
