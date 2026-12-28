#import "Ticker.h"
@interface News : NSObject
@property(strong) Ticker *ticker;
@property(copy) void (^changed)(void);
- (void)setup:(NSMenu *)menu;
- (void)configure:(BOOL)suspended;
- (void)edit:(id)sender;
@end
