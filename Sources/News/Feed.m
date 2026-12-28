#import "Feed.h"

NSURL *newsURL(NSString *text, NSURL *base) {
    NSString *s = [text stringByTrimmingCharactersInSet:NSCharacterSet.whitespaceAndNewlineCharacterSet];
    if (!s.length || [s hasPrefix:@"#"]) return nil;
    NSURL *url = [NSURL URLWithString:s relativeToURL:base].absoluteURL;
    if (![url.scheme.lowercaseString isEqual:@"https"] || !url.host.length || url.user || url.password)
        return nil;
    return url;
}

NSArray<NSDictionary *> *parseFeed(NSData *data, NSURL *base) {
    if (!data.length || data.length > 4000000) return @[];
    NSString *html = [[NSString alloc] initWithData:data encoding:NSUTF8StringEncoding];
    if (!html.length) return @[];
    NSXMLDocument *doc = [[NSXMLDocument alloc] initWithXMLString:html
        options:NSXMLDocumentTidyHTML | NSXMLNodeLoadExternalEntitiesNever error:nil];
    for (NSString *path in @[@"//h2[contains(@class,'news-stream-newsStream-news-item-title')]//a[@href]",
                             @"//h2//a[@href] | //h3//a[@href] | //a[@href][h2 or h3]",
                             @"//article//a[@href] | //li//a[@href]"]) {
        NSMutableArray *rows = [NSMutableArray array];
        NSMutableSet *seen = [NSMutableSet set];
        for (NSXMLElement *a in [doc nodesForXPath:path error:nil]) {
            NSURL *url = newsURL([a attributeForName:@"href"].stringValue, base);
            if (!url || [url isEqual:base] || [seen containsObject:url.absoluteString]) continue;
            NSString *title = [a attributeForName:@"title"].stringValue;
            if (!title.length) title = a.stringValue;
            if (title.length > 512) continue;
            title = [title stringByReplacingOccurrencesOfString:@"\\s+" withString:@" "
                options:NSRegularExpressionSearch range:NSMakeRange(0, title.length)];
            title = [title stringByTrimmingCharactersInSet:NSCharacterSet.whitespaceAndNewlineCharacterSet];
            if (title.length < 4) continue;
            [seen addObject:url.absoluteString];
            [rows addObject:@{@"title":title, @"url":url.absoluteString}];
            if (rows.count == 50) break;
        }
        if (rows.count) return rows;
    }
    return @[];
}
