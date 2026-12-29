#import "News.h"
#import "Feed.h"

@interface NewsSourcePicker : NSView <NSTextFieldDelegate>
@property(strong) NSPopUpButton *sourceMenu;
@property(strong) NSTextField *address;
@end

@implementation NewsSourcePicker
- (instancetype)initWithURLString:(NSString *)saved {
    if ((self = [super initWithFrame:NSMakeRect(0,0,380,64)])) {
        _sourceMenu = [[NSPopUpButton alloc] initWithFrame:NSMakeRect(-2,34,384,28) pullsDown:NO];
        for (NSArray *preset in newsPresets()) {
            [_sourceMenu addItemWithTitle:preset[0]];
            _sourceMenu.lastItem.representedObject = preset[1];
        }
        [_sourceMenu addItemWithTitle:L(@"自定义网址…")];
        _sourceMenu.target = self;
        _sourceMenu.action = @selector(selectSource:);
        [self addSubview:_sourceMenu];
        _address = [[NSTextField alloc] initWithFrame:NSMakeRect(0,0,380,24)];
        _address.placeholderString = @"https://…";
        _address.stringValue = saved ?: newsPresets().firstObject[1];
        _address.delegate = self;
        [self addSubview:_address];
        [self matchAddress];
    }
    return self;
}
- (void)matchAddress {
    NSString *text = _address.stringValue;
    for (NSMenuItem *item in _sourceMenu.itemArray) {
        NSString *url = item.representedObject;
        if (!url || [url isEqual:text] || [[url stringByAppendingString:@"/"] isEqual:text]) {
            [_sourceMenu selectItem:item];
            return;
        }
    }
}
- (void)controlTextDidChange:(NSNotification *)notification {
    [self matchAddress];
}
- (void)selectSource:(id)sender {
    NSString *url = _sourceMenu.selectedItem.representedObject;
    if (url) _address.stringValue = url;
    else [_address selectText:nil];
}
@end

@implementation News {
    NSMenuItem *status, *source, *articles;
    NSURLSession *session;
    NSURLSessionDownloadTask *task;
    NSTimer *refresh;
    NSArray *rows;
    NSUInteger index, failures;
    BOOL stopped;
}
- (NSMenuItem *)item:(NSMenu *)menu title:(NSString *)title action:(SEL)selector {
    NSMenuItem *item = [menu addItemWithTitle:title action:selector keyEquivalent:@""];
    if (selector) item.target = self;
    return item;
}
- (void)setup:(NSMenu *)menu {
    NSURLSessionConfiguration *config = NSURLSessionConfiguration.ephemeralSessionConfiguration;
    config.HTTPShouldSetCookies = NO;
    config.timeoutIntervalForResource = 25;
    session = [NSURLSession sessionWithConfiguration:config];
    _ticker = [[Ticker alloc] initWithFrame:NSZeroRect];
    __weak News *weak = self;
    _ticker.advance = ^{ [weak next]; };
    _ticker.openStory = ^(NSDictionary *row){ [weak openRow:row]; };
    status = [self item:menu title:@"" action:NULL];
    source = [self item:menu title:@"" action:@selector(edit:)];
    [self item:menu title:L(@"立即刷新") action:@selector(fetch:)];
    articles = [self item:menu title:L(@"查看全部资讯") action:NULL];
    [self item:menu title:L(@"清除已读记录") action:@selector(clear:)];
    [self item:menu title:L(@"删除资讯源") action:@selector(remove:)];
}
- (void)clear:(id)sender {
    [PREF removeObjectForKey:@"NewsRead"];
    [self reload];
}
- (void)remove:(id)sender {
    if (![PREF stringForKey:@"NewsURL"]) return;
    NSAlert *alert = [NSAlert new];
    alert.messageText = L(@"删除资讯源及本地记录？");
    [alert addButtonWithTitle:L(@"取消")];
    [alert addButtonWithTitle:L(@"删除")];
    if ([alert runModal] != NSAlertSecondButtonReturn) return;
    for (NSString *key in @[@"NewsURL",@"NewsCache",@"NewsDate",@"NewsRead",@"News"])
        [PREF removeObjectForKey:key];
    [self configure:stopped];
}
- (void)openRow:(NSDictionary *)row {
    NSURL *url = newsURL(row[@"url"], nil);
    if (!url || ![NSWorkspace.sharedWorkspace openURL:url]) return;
    NSMutableArray *read = [[PREF arrayForKey:@"NewsRead"] mutableCopy] ?: [NSMutableArray array];
    [read removeObject:row[@"url"]];
    [read insertObject:row[@"url"] atIndex:0];
    if (read.count > 500) [read removeLastObject];
    [PREF setObject:read forKey:@"NewsRead"];
    [self reload];
}
- (void)visit:(NSMenuItem *)item {
    [self openRow:item.representedObject];
}
- (void)next {
    if (!rows.count) return;
    index = (index + 1) % rows.count;
    if ([_ticker.story isEqual:rows[index]]) [_ticker restart];
    else _ticker.story = rows[index];
}
- (void)reload {
    NSArray *cache = [PREF arrayForKey:@"NewsCache"] ?: @[];
    NSArray *read = [PREF arrayForKey:@"NewsRead"];
    NSMenu *list = [NSMenu new];
    NSMutableArray *available = [NSMutableArray array];
    for (NSDictionary *row in cache) {
        BOOL viewed = [read containsObject:row[@"url"]];
        NSMenuItem *it = [self item:list title:row[@"title"] action:@selector(visit:)];
        it.representedObject = row;
        it.state = viewed;
        if ((!viewed || !ON(@"NewsHide")) && available.count < NUM(@"NewsCount"))
            [available addObject:row];
    }
    articles.submenu = list;
    rows = available;
    NSUInteger old = _ticker.story ? [rows indexOfObject:_ticker.story] : NSNotFound;
    index = old == NSNotFound ? 0 : old;
    _ticker.story = !stopped && ON(@"News") && rows.count ? rows[index] : nil;
    [_ticker restart];
    NSURL *url = newsURL([PREF stringForKey:@"NewsURL"], nil);
    NSString *label = url.host;
    for (NSArray *preset in newsPresets())
        if ([preset[1] isEqual:url.absoluteString]) label = preset[0];
    source.title = url ? [NSString stringWithFormat:L(@"编辑资讯源 · %@…"),label] : L(@"添加资讯源…");
    NSDate *date = [PREF objectForKey:@"NewsDate"];
    status.title = date ? [NSString stringWithFormat:L(@"%@ 条可轮播 · 更新于 %@"),@(rows.count),
        [NSDateFormatter localizedStringFromDate:date dateStyle:NSDateFormatterShortStyle timeStyle:NSDateFormatterShortStyle]]
        : L(@"尚未获取资讯");
    if (_changed) _changed();
}
- (void)schedule:(double)delay {
    [refresh invalidate];
    if (stopped || !ON(@"News") || ![PREF stringForKey:@"NewsURL"]) return;
    refresh = [NSTimer scheduledTimerWithTimeInterval:MAX(0.1,delay) target:self
        selector:@selector(fetch:) userInfo:nil repeats:NO];
    refresh.tolerance = MIN(20, MAX(0,delay/10));
}
- (void)configure:(BOOL)suspended {
    stopped = suspended;
    [task cancel];
    task = nil;
    [self reload];
    NSDate *last = [PREF objectForKey:@"NewsDate"];
    [self schedule:last ? NUM(@"NewsMinutes")*60 + last.timeIntervalSinceNow : 0];
}
- (void)edit:(id)sender {
    NSAlert *alert = [NSAlert new];
    alert.messageText = L(@"设置资讯源");
    alert.informativeText = L(@"从下拉菜单选择资讯源，或直接输入 HTTPS 网址。");
    NewsSourcePicker *picker = [[NewsSourcePicker alloc] initWithURLString:[PREF stringForKey:@"NewsURL"]];
    alert.accessoryView = picker;
    alert.window.initialFirstResponder = picker.sourceMenu;
    [alert addButtonWithTitle:L(@"测试并预览")];
    [alert addButtonWithTitle:L(@"取消")];
    [NSApp activateIgnoringOtherApps:YES];
    while ([alert runModal] == NSAlertFirstButtonReturn) {
        NSURL *url = newsURL(picker.address.stringValue,nil);
        if (url) {
            [self request:url preview:YES];
            return;
        }
        alert.informativeText = L(@"请输入有效的 HTTPS 网址");
        alert.window.initialFirstResponder = picker.address;
    }
}
- (void)fetch:(id)sender {
    NSURL *url = newsURL([PREF stringForKey:@"NewsURL"],nil);
    if (url) [self request:url preview:NO];
    else if (![sender isKindOfClass:NSTimer.class]) [self edit:nil];
}
- (void)request:(NSURL *)url preview:(BOOL)preview {
    [refresh invalidate];
    [task cancel];
    status.title = L(@"正在获取资讯…");
    __block __weak NSURLSessionDownloadTask *current;
    task = [session downloadTaskWithRequest:newsRequest(url) completionHandler:^(NSURL *file, NSURLResponse *response, NSError *error) {
        NSInteger code = [(NSHTTPURLResponse *)response statusCode];
        NSArray *items = nil;
        if (!error && file && code == 200 && newsURL(response.URL.absoluteString,nil)) {
            NSData *data = [NSData dataWithContentsOfURL:file options:NSDataReadingMappedIfSafe error:nil];
            items = parseFeed(data,response.URL);
        }
        dispatch_async(dispatch_get_main_queue(), ^{
            if (!current || current != self->task) return;
            self->task = nil;
            [self finish:items url:url preview:preview error:error.localizedDescription];
        });
    }];
    current = task;
    [task resume];
}
- (void)finish:(NSArray *)items url:(NSURL *)url preview:(BOOL)preview error:(NSString *)error {
    if (!items.count) {
        status.title = error ?: L(@"未找到资讯，请检查网址或页面格式");
        if (preview) {
            NSAlert *alert = [NSAlert new];
            alert.messageText = status.title;
            [alert runModal];
        }
        failures = MIN(5,failures+1);
        [self schedule:MIN(3600,60*(1 << failures))];
        return;
    }
    if (preview) {
        NSAlert *alert = [NSAlert new];
        alert.messageText = [NSString stringWithFormat:L(@"已识别 %@ 条资讯"),@(items.count)];
        alert.informativeText = [[[items subarrayWithRange:NSMakeRange(0,MIN(5,items.count))]
            valueForKey:@"title"] componentsJoinedByString:@"\n\n"];
        [alert addButtonWithTitle:L(@"保存并启用")];
        [alert addButtonWithTitle:L(@"取消")];
        if ([alert runModal] != NSAlertFirstButtonReturn) {
            [self configure:stopped];
            return;
        }
        if (![url.absoluteString isEqual:[PREF stringForKey:@"NewsURL"]])
            [PREF removeObjectForKey:@"NewsRead"];
        [PREF setObject:url.absoluteString forKey:@"NewsURL"];
        [PREF setBool:YES forKey:@"News"];
    }
    failures = 0;
    [PREF setObject:items forKey:@"NewsCache"];
    [PREF setObject:NSDate.date forKey:@"NewsDate"];
    [self reload];
    [self schedule:NUM(@"NewsMinutes")*60];
}
@end
