#import "Shared.h"
NSArray *appIDs(void) {
    return @[ @"com.openai.codex", @"com.tencent.workbuddy.mac", @"com.bot.pc.doubao" ];
}
NSArray *names(void) { return @[ @"Codex", @"WorkBuddy", @"豆包" ]; }
NSArray *datePatterns(void) {
    return @[ @"yyyy-MM-dd", @"yyyy/MM/dd", @"yyyy年M月d日", @"M月d日", @"MM/dd" ];
}
NSColor *rgb(int n) {
    return [NSColor colorWithSRGBRed:((n >> 16) & 255) / 255.
                               green:((n >> 8) & 255) / 255.
                                blue:(n & 255) / 255.
                               alpha:1];
}
NSAttributedString *styled(NSString *s, CGFloat size, NSColor *color) {
    return [[NSAttributedString alloc]
        initWithString:s
            attributes:@{
                NSFontAttributeName : [NSFont monospacedDigitSystemFontOfSize:size
                                                                       weight:NSFontWeightMedium],
                NSForegroundColorAttributeName : color
            }];
}
NSString *dateText(void) {
    if (!ON(@"Clock"))
        return @"";
    NSMutableArray *fields = [NSMutableArray array];
    if (ON(@"Date"))
        [fields addObject:datePatterns()[NUM(@"Pattern")]];
    if (ON(@"Week"))
        [fields addObject:@"EEE"];
    if (ON(@"Time"))
        [fields addObject:[(ON(@"Twelve") ? @"a h:mm" : @"HH:mm")
                              stringByAppendingString:ON(@"Seconds") ? @":ss" : @""]];
    if (!fields.count)
        return @"";
    static NSDateFormatter *fmt;
    if (!fmt) {
        fmt = [NSDateFormatter new];
        fmt.locale = [NSLocale localeWithLocaleIdentifier:NSLocale.currentLocale.localeIdentifier];
        fmt.calendar =
            [[NSCalendar alloc] initWithCalendarIdentifier:NSCalendarIdentifierGregorian];
    }
    NSString *pattern = [fields componentsJoinedByString:@"  "];
    if (![fmt.dateFormat isEqual:pattern])
        fmt.dateFormat = pattern;
    fmt.timeZone = NSTimeZone.localTimeZone;
    return [fmt stringFromDate:NSDate.date];
}
id readAX(AXUIElementRef element, NSString *name) {
    CFTypeRef value = NULL;
    AXUIElementCopyAttributeValue(element, (__bridge CFStringRef)name, &value);
    return CFBridgingRelease(value);
}
