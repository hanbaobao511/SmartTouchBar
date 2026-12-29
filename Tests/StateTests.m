#import "Music/Player.h"
#import "News/Feed.h"
#import "AI/TaskMonitor.h"
#import "Music/QQMusic.h"
#import <assert.h>

// Generated strokes only. No QQ Music content, screen access or settings changes.
static LyricFrame *synthetic(BOOL detail, int progress) {
    size_t w=340,h=detail ? 112 : 68;
    CGColorSpaceRef cs=CGColorSpaceCreateDeviceRGB();
    CGContextRef c=CGBitmapContextCreate(NULL,w,h,8,4*w,cs,
        kCGImageAlphaPremultipliedLast | kCGBitmapByteOrder32Big);
    CGColorSpaceRelease(cs);
    CGContextSetRGBFillColor(c, .95, .94, .92, 1);
    CGContextFillRect(c,CGRectMake(0,0,w,h));
    for (int i=0;i<10;i++) {
        if (i>=progress)
            CGContextSetRGBFillColor(c,.15,.15,.15,1);
        else if (detail)
            CGContextSetRGBFillColor(c,.97,.45,.2,1);
        else
            CGContextSetRGBFillColor(c,.18,.76,.49,1);
        CGContextFillRect(c,CGRectMake(18+i*25,h/2-12,12,24));
    }
    CGImageRef image=CGBitmapContextCreateImage(c);
    LyricFrame *f=extractLine(image,detail);
    CGImageRelease(image);
    CGContextRelease(c);
    return f;
}

static void checkCloudLyrics(void) {
    CGRect region = cloudDetailRegion(CGSizeMake(1057,752));
    assert(CGRectContainsPoint(region, CGPointMake(600,370)));
    assert(CGRectIsEmpty(cloudDetailRegion(CGSizeMake(400,200))));
    assert(!cloudLyricWindow(CGSizeMake(685,30),1000,@""));
    assert(cloudLyricWindow(CGSizeMake(650,90),3,@"桌面歌词"));
    assert(!cloudLyricWindow(CGSizeMake(1080,680),0,@"网易云音乐"));
    assert(!cloudLyricWindow(CGSizeMake(650,90),3,@"通知"));
    CGColorSpaceRef space = CGColorSpaceCreateDeviceRGB();
    CGContextRef c = CGBitmapContextCreate(NULL,800,200,8,3200,space,
        kCGImageAlphaPremultipliedLast | kCGBitmapByteOrder32Big);
    CGColorSpaceRelease(space);
    CGContextSetRGBFillColor(c,1,1,1,1);
    for (int i=0;i<6;i++)
        CGContextFillRect(c,CGRectMake(140+40*i,35,18,32));
    CGImageRef image = CGBitmapContextCreateImage(c);
    LyricFrame *frame = cloudLyricLine(image);
    assert(frame && frame.bounds.size.height==32 && frame.bounds.size.width==218);
    CGImageRelease(image);
    CGContextFillRect(c,CGRectMake(0,0,800,200));
    image = CGBitmapContextCreateImage(c);
    assert(!cloudLyricLine(image));
    CGImageRelease(image);
    CGContextRelease(c);
    space = CGColorSpaceCreateDeviceRGB();
    c = CGBitmapContextCreate(NULL,800,306,8,3200,space,
        kCGImageAlphaPremultipliedLast | kCGBitmapByteOrder32Big);
    CGColorSpaceRelease(space);
    CGContextSetRGBFillColor(c,.17,.17,.17,1);
    CGContextFillRect(c,CGRectMake(0,0,800,306));
    for (int i=0;i<10;i++) {
        CGContextSetRGBFillColor(c,.48,.48,.48,1);
        CGContextFillRect(c,CGRectMake(24+i*40,42,20,30));
        CGContextSetRGBFillColor(c,1,1,1,1);
        CGContextFillRect(c,CGRectMake(24+i*40,132,20,42));
    }
    image = CGBitmapContextCreateImage(c);
    frame = cloudDetailLine(image);
    assert(frame && frame.bounds.size.height == 42 && frame.bounds.size.width == 380);
    CGImageRelease(image);
    // Two highlighted lines: keep the original above its translation.
    CGContextSetRGBFillColor(c,.17,.17,.17,1);
    CGContextFillRect(c,CGRectMake(0,70,800,200));
    CGContextSetRGBFillColor(c,1,1,1,1);
    for (int i=0;i<8;i++) {
        CGContextFillRect(c,CGRectMake(24+i*40,163,20,40));
        CGContextFillRect(c,CGRectMake(24+i*32,103,16,40));
    }
    image = CGBitmapContextCreateImage(c);
    frame = cloudDetailLine(image);
    assert(frame && frame.bounds.size.height==40 && frame.bounds.size.width==300);
    CGImageRelease(image);
    CGContextFillRect(c,CGRectMake(0,0,800,306));
    image = CGBitmapContextCreateImage(c);
    assert(!cloudDetailLine(image));
    CGImageRelease(image);
    CGContextRelease(c);
}

// Synthetic status fields only. This test never opens a live database or AX window.
static void testNewsPresets(void) {
    NSArray *presets = newsPresets();
    assert(presets.count == 6);
    for (NSArray *preset in presets) assert(newsURL(preset[1], nil));
    NSArray *pages = @[
        @"<h2><a href='/c/1'>凤凰资讯标题</a></h2>",
        @"<h2><a href='/c/2'>人工智能标题</a></h2>",
        @"<div class='top_news_ul'><a href='/article/3'>网易新闻标题</a></div>",
        @"<div class='hotnews'><a href='http://baijiahao.baidu.com/s?id=1'>百度新闻标题</a></div>",
        (@"<!--s-data:{\"data\":{\"cards\":[{\"content\":[{\"word\":\"热搜\","
         "\"url\":\"https://www.baidu.com/s?wd=test\"}]}]}}-->"),
        (@"<script type='application/ld+json'>{\"mainEntity\":{\"itemListElement\":["
         "{\"name\":\"腾讯新闻标题\",\"url\":\"https://news.qq.com/rain/a/test\"},"
         "{\"name\":\"重复链接\",\"url\":\"https://news.qq.com/rain/a/test\"},"
         "{\"name\":\"错误链接\",\"url\":\"javascript:void(0)\"}]}}</script>")
    ];
    for (NSUInteger i = 0; i < pages.count; i++) {
        NSURL *base = newsURL(presets[i][1], nil);
        NSArray *rows = parseFeed([pages[i] dataUsingEncoding:NSUTF8StringEncoding], base);
        assert(rows.count == 1 && [rows[0][@"url"] hasPrefix:@"https://"]);
    }
}

int main(void) {
    @autoreleasepool {
        testNewsPresets();
        checkCloudLyrics();
        assert(choosePlayer(PlayerAutomatic, PlayerQQ, 0, 1) == PlayerCloud);
        assert(choosePlayer(PlayerAutomatic, PlayerCloud, 1, 1) == PlayerCloud);
        assert(choosePlayer(PlayerAutomatic, PlayerCloud, 1, -1) == PlayerQQ);
        assert(choosePlayer(PlayerAutomatic, PlayerQQ, -1, 0) == PlayerCloud);
        assert(choosePlayer(PlayerQQ, PlayerCloud, -1, 1) == PlayerQQ);
        assert(choosePlayer(PlayerCloud, PlayerQQ, 1, -1) == PlayerCloud);
        NSURL *base = newsURL(@"https://tech.ifeng.com/ai/",nil);
        assert(base && !newsURL(@"file:///tmp/a",base) && !newsURL(@"javascript:void(0)",base));
        assert(!newsURL(@"https://user:pass@example.org/",nil) && !newsURL(@"#top",base));
        NSString *html = @"<html><body><h2><a href='/other'>其他栏目</a></h2>"
            "<h2 class='news-stream-newsStream-news-item-title'><a href='//tech.ifeng.com/c/1'>"
            "科技   新动态</a><a href='/c/1'>重复的链接</a>"
            "<a href='javascript:void(0)'>无效的链接</a></h2></body></html>";
        NSArray *feed = parseFeed([html dataUsingEncoding:NSUTF8StringEncoding],base);
        assert(feed.count == 1 && [feed[0][@"title"] isEqual:@"科技 新动态"]);
        assert([feed[0][@"url"] isEqual:@"https://tech.ifeng.com/c/1"]);
        NSString *list = @"<ul><li><a href='story' title='完整资讯标题'>短</a></li></ul>";
        feed = parseFeed([list dataUsingEncoding:NSUTF8StringEncoding],base);
        assert([feed.firstObject[@"url"] isEqual:@"https://tech.ifeng.com/ai/story"]);
        assert([feed.firstObject[@"title"] isEqual:@"完整资讯标题"]);
        assert(!parseFeed([NSData data],base).count);
        puts("News parsing, Unicode, URL resolution, filtering and deduplication passed.");
        TaskMonitor *monitor = [TaskMonitor new];
        for (int i = 0; i < 2; i++) {
            [monitor compare:@{@"old" : @[ @"completed", @1 ]} index:i];
            assert([monitor statusAtIndex:i] == 0);
            [monitor compare:@{@"new" : @[ i ? @"working" : @"inProgress", @0 ]} index:i];
            [monitor compare:@{@"new" : @[ @"completed", @2 ]} index:i];
            assert([monitor statusAtIndex:i] == 1);
            [monitor clear:i];
            [monitor compare:@{@"new" : @[ @"completed", @2 ]} index:i];
            assert([monitor statusAtIndex:i] == 0);
        }
        Hints idle = {.nodes = 20, .web = YES, .list = YES, .bubbles = 1, .read = 1};
        [monitor observe:idle index:2];
        assert([monitor statusAtIndex:2] == 0);
        Hints streaming = {.nodes = 22, .web = YES, .list = YES, .bubbles = 2};
        [monitor observe:streaming index:2];
        idle.bubbles = 2;
        [monitor observe:idle index:2];
        assert([monitor statusAtIndex:2] == 1);
        [monitor clear:2];
        [monitor observe:idle index:2];
        assert([monitor statusAtIndex:2] == 0);
        Hints request = {
            .nodes = 25, .web = YES, .accept = 1, .cancel = 1, .dialog = YES, .bubbles = 2};
        [monitor observe:request index:2];
        assert([monitor statusAtIndex:2] == 2);
        [monitor observe:idle index:2];
        [monitor observe:idle index:2];
        assert([monitor statusAtIndex:2] == 1);
        assert(!showTrackAfterGap(0, 42));
        assert(!showTrackAfterGap(10, 15));
        assert(showTrackAfterGap(10, 15.01));
        CGSize window = CGSizeMake(1046,670);
        CGRect bar = lyricRegion(window,NO), page = lyricRegion(window,YES);
        assert(CGRectGetMaxY(bar)<window.height && bar.origin.x==300);
        assert(CGRectGetMidY(page)==352 && page.origin.x<110);
        assert(CGRectIsEmpty(lyricRegion(CGSizeMake(300,100),NO)));
        LyricFrame *a = [LyricFrame new], *b = [LyricFrame new];
        a.edge = b.edge = 88;
        a.sung = b.sung = 470;
        assert(!advancingLine(nil,b));
        assert(!advancingLine(a,b));
        b.sung=890;
        b.edge=140;
        assert(advancingLine(a,b));
        for (int detail=0; detail<2; detail++) {
            LyricFrame *start=synthetic(detail,2);
            LyricFrame *end=synthetic(detail,8);
            assert(start && end && end.sung>start.sung && end.edge>start.edge);
            assert(CGRectEqualToRect(start.bounds,end.bounds));
            assert(advancingLine(start,end) && !advancingLine(end,end));
        }
        assert(!extractLine(NULL,NO));
        puts("Task transitions, playback regions, motion and timing passed.");
    }
    return 0;
}
