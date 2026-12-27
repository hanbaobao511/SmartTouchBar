#import "Shared.h"
@interface NSTouchBar (Local)
+ (void)presentSystemModalTouchBar:(NSTouchBar *)bar systemTrayItemIdentifier:(NSString *)key;
+ (void)dismissSystemModalTouchBar:(NSTouchBar *)bar;
@end
@interface ClockLabel : NSTextField
@end
@interface Board : NSView
@property(strong) NSTextField *clockText;
@property(strong) NSButton *lyric;
@property(strong) NSArray<NSButton *> *badges;
@property(strong) NSArray *separators;
@property(copy) NSArray *modes;
@property(copy) NSString *lastLayout;
- (void)arrange;
@end
