#import "Shared.h"
@interface Ticker : NSButton
@property(nonatomic,copy) NSDictionary *story;
@property(copy) NSDictionary *pressedStory;
@property(copy) void (^openStory)(NSDictionary *);
@property(copy) void (^advance)(void);
- (void)restart;
@end
