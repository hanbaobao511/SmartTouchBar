#import "Shared.h"
NSURL *newsURL(NSString *text, NSURL *base);
NSArray<NSDictionary *> *parseFeed(NSData *data, NSURL *base);
NSArray<NSArray<NSString *> *> *newsPresets(void);
NSMutableURLRequest *newsRequest(NSURL *url);
