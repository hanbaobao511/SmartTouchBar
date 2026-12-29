#import "Feed.h"

NSArray<NSArray<NSString *> *> *newsPresets(void) {
    return @[
        @[ L(@"凤凰网资讯"), @"https://news.ifeng.com" ],
        @[ L(@"人工智能资讯"), @"https://tech.ifeng.com/ai/" ],
        @[ L(@"网易新闻"), @"https://news.163.com" ],
        @[ L(@"百度新闻"), @"https://news.baidu.com" ],
        @[ L(@"百度热搜"), @"https://top.baidu.com/board?tab=realtime" ],
        @[ L(@"腾讯新闻"), @"https://news.qq.com/" ]
    ];
}

NSMutableURLRequest *newsRequest(NSURL *url) {
    NSMutableURLRequest *request = [NSMutableURLRequest requestWithURL:url];
    [request setValue:@"SmartTouchBar/0.03 (Macintosh; macOS)" forHTTPHeaderField:@"User-Agent"];
    return request;
}

NSURL *newsURL(NSString *text, NSURL *base) {
    NSString *s = [text stringByTrimmingCharactersInSet:NSCharacterSet.whitespaceAndNewlineCharacterSet];
    if (!s.length || [s hasPrefix:@"#"]) return nil;
    NSURL *url = [NSURL URLWithString:s relativeToURL:base].absoluteURL;
    if (![url.scheme.lowercaseString isEqual:@"https"] || !url.host.length || url.user || url.password)
        return nil;
    return url;
}

// Tencent embeds its headline list as schema.org JSON-LD in the page head.
static NSArray *tencentHeadlines(NSXMLDocument *doc) {
    NSMutableArray *rows = [NSMutableArray array];
    NSMutableSet *seen = [NSMutableSet set];
    for (NSXMLElement *script in [doc nodesForXPath:@"//script[@type='application/ld+json']" error:nil]) {
        NSData *data = [script.stringValue dataUsingEncoding:NSUTF8StringEncoding];
        if (!data.length) continue;
        id page = [NSJSONSerialization JSONObjectWithData:data options:0 error:nil];
        if (![page isKindOfClass:NSDictionary.class] ||
            ![page[@"mainEntity"] isKindOfClass:NSDictionary.class]) continue;
        id list = page[@"mainEntity"][@"itemListElement"];
        if (![list isKindOfClass:NSArray.class]) continue;
        for (id entry in list) {
            if (![entry isKindOfClass:NSDictionary.class]) continue;
            id item = [entry[@"item"] isKindOfClass:NSDictionary.class] ? entry[@"item"] : entry;
            NSString *title = entry[@"name"] ?: item[@"name"];
            NSString *href = entry[@"url"] ?: item[@"url"];
            if (![title isKindOfClass:NSString.class] || ![href isKindOfClass:NSString.class]) continue;
            title = [title stringByTrimmingCharactersInSet:NSCharacterSet.whitespaceAndNewlineCharacterSet];
            NSURL *url = newsURL(href,nil);
            if (!title.length || title.length > 512 || ![url.host.lowercaseString isEqual:@"news.qq.com"] ||
                ![url.path hasPrefix:@"/rain/a/"] || [seen containsObject:url.absoluteString]) continue;
            [seen addObject:url.absoluteString];
            [rows addObject:@{@"title":title, @"url":url.absoluteString}];
            if (rows.count == 50) return rows;
        }
    }
    return rows;
}

static NSArray *hotSearch(NSString *html) {
    NSRange start = [html rangeOfString:@"<!--s-data:"];
    if (start.location == NSNotFound) return @[];
    NSUInteger pos = NSMaxRange(start);
    NSRange end = [html rangeOfString:@"-->" options:0 range:NSMakeRange(pos,html.length-pos)];
    if (end.location == NSNotFound) return @[];
    NSString *json = [html substringWithRange:NSMakeRange(pos,end.location-pos)];
    id node = [NSJSONSerialization JSONObjectWithData:[json dataUsingEncoding:NSUTF8StringEncoding]
                                              options:0 error:nil];
    for (NSString *key in @[@"data", @"cards"]) {
        if (![node isKindOfClass:NSDictionary.class]) return @[];
        node = node[key];
    }
    if (![node isKindOfClass:NSArray.class]) return @[];
    NSMutableArray *rows = [NSMutableArray array];
    NSMutableSet *seen = [NSMutableSet set];
    for (id card in node) {
        if (![card isKindOfClass:NSDictionary.class] ||
            ![card[@"content"] isKindOfClass:NSArray.class]) continue;
        for (id entry in card[@"content"]) {
            if (![entry isKindOfClass:NSDictionary.class] ||
                ![entry[@"word"] isKindOfClass:NSString.class] ||
                ![entry[@"url"] isKindOfClass:NSString.class]) continue;
            NSString *title = [entry[@"word"] stringByTrimmingCharactersInSet:
                NSCharacterSet.whitespaceAndNewlineCharacterSet];
            NSURL *url = newsURL(entry[@"url"],nil);
            if (!title.length || title.length > 512 || [seen containsObject:title] ||
                ![url.host.lowercaseString isEqual:@"www.baidu.com"]) continue;
            [seen addObject:title];
            [rows addObject:@{@"title":title, @"url":url.absoluteString}];
            if (rows.count == 50) return rows;
        }
    }
    return rows;
}

NSArray<NSDictionary *> *parseFeed(NSData *data, NSURL *base) {
    if (!data.length || data.length > 4000000) return @[];
    NSString *html = [[NSString alloc] initWithData:data encoding:NSUTF8StringEncoding];
    if (!html.length) return @[];
    NSString *host = base.host.lowercaseString;
    if ([host isEqual:@"top.baidu.com"] && [base.path isEqual:@"/board"] &&
        [base.query isEqual:@"tab=realtime"]) return hotSearch(html);
    NSXMLDocument *doc = [[NSXMLDocument alloc] initWithXMLString:html
        options:NSXMLDocumentTidyHTML | NSXMLNodeLoadExternalEntitiesNever error:nil];
    NSArray *paths = @[@"//h2[contains(@class,'news-stream-newsStream-news-item-title')]//a[@href]",
                             @"//h2//a[@href] | //h3//a[@href] | //a[@href][h2 or h3]",
                             @"//article//a[@href] | //li//a[@href]"];
    BOOL root = !base.path.length || [base.path isEqual:@"/"];
    if (root && [host isEqual:@"news.qq.com"]) return tencentHeadlines(doc);
    if (root && [host isEqual:@"news.163.com"])
        paths = @[@"//*[contains(@class,'top_news_')]//a[contains(@href,'/article/')]",
                  @"//a[contains(@href,'/article/')]"];
    if (root && [host isEqual:@"news.baidu.com"])
        paths = @[@"//*[contains(@class,'hotnews') or contains(@class,'focuslistnews')]//a[@href]"];
    for (NSString *path in paths) {
        NSMutableArray *rows = [NSMutableArray array];
        NSMutableSet *seen = [NSMutableSet set];
        for (NSXMLElement *a in [doc nodesForXPath:path error:nil]) {
            NSString *href = [a attributeForName:@"href"].stringValue;
            if ([host isEqual:@"news.baidu.com"] && [href hasPrefix:@"http://baijiahao.baidu.com/"])
                href = [@"https:" stringByAppendingString:[href substringFromIndex:5]];
            NSURL *url = newsURL(href, base);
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
