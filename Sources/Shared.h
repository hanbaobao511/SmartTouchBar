#import <Cocoa/Cocoa.h>
#import <ScreenCaptureKit/ScreenCaptureKit.h>
#import <QuartzCore/QuartzCore.h>
#import <CoreAudio/CoreAudio.h>
#import <sqlite3.h>
#define PREF NSUserDefaults.standardUserDefaults
#define ON(k) [PREF boolForKey:k]
#define NUM(k) [PREF integerForKey:k]

#define L(t) NSLocalizedString(t, nil)
NSArray *appIDs(void);
NSArray *names(void);
NSArray *datePatterns(void);
NSColor *rgb(int n);
NSAttributedString *styled(NSString *s, CGFloat size, NSColor *color);
NSString *dateText(void);
id readAX(AXUIElementRef element, NSString *name);
