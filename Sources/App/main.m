#import "Music/Player.h"
#import "TouchBar/LyricButton.h"
#import "News/News.h"
#import "TouchBar/Board.h"
#import "Music/QQMusic.h"
#import "AI/TaskMonitor.h"
@interface Strip : NSObject <NSApplicationDelegate> {
    NSMenuItem *song, *login, *restore;
    NSMenu *music;
    NSMutableArray *checks;
    Board *board;
    News *news;
    BOOL presented, systemMode, exiting, scanning;
    TaskMonitor *watch;
    dispatch_queue_t queue;
    NSArray *signals;
    BOOL smart, sleeping, active;
    NSUInteger polls, signature;
    NSData *previousShape;
    CGRect stableCrop;
    NSUInteger stableHeight;
    CFTimeInterval lastFade;
    CFTimeInterval missingSince;
    NSString *track;
    MusicPlayer selected;
    NSRunningApplication *player;
    NSStatusItem *status;
    NSMenuItem *state, *toggle;
    NSTouchBar *bar;
    LyricButton *line;
    BOOL busy, shown, paused, detailPage;
    SCWindow *source;
    LyricFrame *lastSample;
    double started, retryAt, scanAt, lastMotion;
    NSUInteger epoch;
}
@end
static NSInteger lyricPoints(void) {
    NSInteger size = NUM(@"LyricHeight") ?: NUM(@"ClockSize");
    return size >= 14 && size <= 28 ? size : 18;
}
@implementation Strip
- (void)hide {
    shown = NO;
    [line displayPicture:nil sentence:0];
    [self display];
}
- (void)show {
    shown = YES;
    [self display];
}
- (void)reset {
    epoch++;
    source = nil;
    busy = NO;
    scanAt = retryAt = lastMotion = 0;
    lastSample = nil;
    missingSince = 0;
    previousShape = nil;
    [self hide];
}

- (void)refresh:(NSTimer *)timer {
    if (sleeping)
        return;
    if (paused || systemMode) {
        if (active) {
            active = NO;
            [self reset];
        }
        track = nil;
        song.title = L(@"等待歌曲信息");
        state.title = L(@"○ 歌词同步已暂停");
        [self display];
        return;
    }
    MusicPlayer preference = NUM(@"MusicPlayer");
    NSRunningApplication *qq = preference == PlayerCloud ? nil :
        [NSRunningApplication runningApplicationsWithBundleIdentifier:QQ].firstObject;
    NSRunningApplication *cloud = preference == PlayerQQ ? nil : cloudMusicApp();
    BOOL trusted = AXIsProcessTrusted();
    id qqAX = nil;
    NSInteger mode = -1;
    if (qq && trusted) {
        qqAX = CFBridgingRelease(AXUIElementCreateApplication(qq.processIdentifier));
        AXUIElementSetMessagingTimeout((__bridge AXUIElementRef)qqAX, 0.2);
        mode = playerState(qqAX);
    }
    int qqState = !qq ? -1 : (mode >= 0 ? (int)mode : audioRunning(qq.processIdentifier));
    NSInteger cloudMode = cloud && trusted ? cloudPlaybackState(cloud.processIdentifier) : -1;
    int cloudState = !cloud ? -1 : (cloudMode >= 0 ? (int)cloudMode : audioRunning(cloud.processIdentifier));
    MusicPlayer next = choosePlayer(preference, selected, qqState, cloudState);
    NSRunningApplication *app = next == PlayerCloud ? cloud : qq;
    if (selected != next || player.processIdentifier != app.processIdentifier) {
        selected = next;
        player = app;
        track = nil;
        signature = 0;
        detailPage = NO;
        [self reset];
    }
    NSString *title = nil;
    if (player && (!track.length || polls % 3 == 0)) {
        if (selected == PlayerQQ) {
            title = qqAX ? playerTitle(qqAX) : nil;
            if (!title.length) title = recentTrack();
        } else if (trusted) {
            title = cloudTrack(player.processIdentifier);
        }
    }
    if (title.length && ![track isEqual:title]) {
        track = title;
        signature = 0;
        [self reset];
    }
    NSString *name = selected == PlayerCloud ? L(@"网易云音乐") : L(@"QQ 音乐");
    song.title = player ? [NSString stringWithFormat:@"%@ · %@", name, track ?: L(@"等待歌曲信息")]
                        : L(@"播放器未运行");
    BOOL playing = (selected == PlayerCloud ? cloudState : qqState) == 1;
    BOOL run = player && (!smart || playing);
    if (active != run) {
        active = run;
        [self reset];
    }
    if (!run) {
        state.title =
            paused ? L(@"○ 歌词同步已暂停") : (!player ? L(@"○ 等待播放器") : L(@"○ 等待播放"));
    } else if (!shown && !missingSince)
        state.title = (selected == PlayerCloud ? L(@"○ 请打开网易云音乐播放详情页") : L(@"○ 等待歌词"));
    polls++;
    [self display];
}
- (void)pause:(id)sender {
    paused = !paused;
    if (!paused && !CGPreflightScreenCaptureAccess())
        CGRequestScreenCaptureAccess();
    [self checks];
    [PREF setBool:paused forKey:@"Paused"];
    toggle.title = paused ? L(@"恢复歌词同步") : L(@"暂停歌词同步");
    [self refresh:nil];
}
- (void)login:(NSMenuItem *)item {
    if (!item && !ON(@"Login")) {
        login.state = NO;
        return;
    }
    NSString *dir = [@"~/Library/LaunchAgents" stringByExpandingTildeInPath];
    NSString *file =
        [dir stringByAppendingPathComponent:@"io.github.hanbaobao511.SmartTouchBar.plist"];
    NSFileManager *fm = NSFileManager.defaultManager;
    BOOL enable = item ? item.state != NSControlStateValueOn : [PREF boolForKey:@"Login"];
    NSError *err = nil;
    if (enable) {
        [fm createDirectoryAtPath:dir withIntermediateDirectories:YES attributes:nil error:&err];
        NSDictionary *agent = @{
            @"Label" : @"io.github.hanbaobao511.SmartTouchBar",
            @"ProgramArguments" : @[ @"/usr/bin/open", @"-g", NSBundle.mainBundle.bundlePath ],
            @"RunAtLoad" : @YES,
            @"LimitLoadToSessionType" : @"Aqua"
        };
        if (!err)
            [agent writeToURL:[NSURL fileURLWithPath:file] error:&err];
    } else if ([fm fileExistsAtPath:file])
        [fm removeItemAtPath:file error:&err];
    if (err) {
        [NSApp presentError:err];
        return;
    }
    login.state = enable;
    [PREF setBool:enable forKey:@"Login"];
}
- (NSMenuItem *)add:(NSMenu *)m title:(NSString *)t action:(SEL)a {
    NSMenuItem *it = [m addItemWithTitle:t action:a keyEquivalent:@""];
    if (a)
        it.target = self;
    return it;
}
- (NSMenu *)section:(NSMenu *)m title:(NSString *)t key:(NSString *)key {
    NSMenuItem *it = [self add:m title:t action:NULL];
    NSMenu *sub = [[NSMenu alloc] initWithTitle:t];
    it.submenu = sub;
    if (key) {
        it.representedObject = key;
        [checks addObject:it];
    }
    return sub;
}
- (void)flag:(NSMenu *)m title:(NSString *)t key:(NSString *)key {
    NSMenuItem *it = [self add:m title:t action:@selector(change:)];
    it.representedObject = key;
    [checks addObject:it];
}
- (void)choices:(NSMenu *)m
          title:(NSString *)t
            key:(NSString *)key
         labels:(NSArray *)labels
         values:(NSArray *)values {
    NSMenu *sub = [self section:m title:t key:nil];
    for (NSInteger i = 0; i < labels.count; i++) {
        id name = labels[i];
        NSMenuItem *it = [self add:sub
                             title:[name isKindOfClass:NSNumber.class]
                                       ? [NSString stringWithFormat:L(@"%@ 点"), name]
                                       : name
                            action:@selector(change:)];
        it.representedObject = @[ key, values ? values[i] : @(i) ];
        [checks addObject:it];
    }
}
- (void)checks {
    for (NSMenuItem *item in checks) {
        id value = item.representedObject;
        if ([value isKindOfClass:NSArray.class])
            item.state = NUM(value[0]) == [value[1] integerValue];
        else
            item.state = [value isEqual:@"Music"] ? !paused : ON(value);
    }
}
- (void)change:(NSMenuItem *)item {
    id value = item.representedObject;
    NSString *key;
    if ([value isKindOfClass:NSArray.class]) {
        key = value[0];
        [PREF setInteger:[value[1] integerValue] forKey:key];
    } else {
        key = value;
        [PREF setBool:!ON(key) forKey:key];
    }
    if ([key isEqual:@"News"] && ON(@"News") && ![PREF stringForKey:@"NewsURL"]) {
        [PREF setBool:NO forKey:@"News"];
        [news edit:nil];
    } else if ([key hasPrefix:@"News"] || [key isEqual:@"ClockSize"]) {
        [news configure:systemMode || sleeping];
    }
    if ([key isEqual:@"AI"] && ON(@"AI") && !AXIsProcessTrusted())
        AXIsProcessTrustedWithOptions(
            (__bridge CFDictionaryRef) @{(__bridge NSString *)kAXTrustedCheckOptionPrompt : @YES});
    if ([key isEqual:@"Smart"])
        smart = ON(@"Smart");
    if ([key isEqual:@"LyricHeight"] || ([key isEqual:@"ClockSize"] && !NUM(@"LyricHeight")))
        signature = 0;
    if ([key isEqual:@"Info"] && !ON(@"Info") && signature == 1)
        [self hide];
    [self checks];
    [self refresh:nil];
    [self display];
    [self monitor:nil];
}
- (void)restore:(id)sender {
    systemMode = !systemMode;
    [news configure:systemMode || sleeping];
    [PREF setBool:systemMode forKey:@"Native"];
    restore.title = systemMode ? L(@"恢复 SmartTouchBar") : L(@"恢复系统触控栏");
    [self refresh:nil];
    [self display];
}
- (void)about:(id)sender {
    NSAlert *a = [NSAlert new];
    a.messageText =
        [NSString stringWithFormat:@"SmartTouchBar  v%@",
                                   [NSBundle.mainBundle
                                       objectForInfoDictionaryKey:@"CFBundleShortVersionString"]];
    a.informativeText =
        [NSString stringWithFormat:L(@"作者：John\n\n日期与时间 · 歌词同步 · 实时资讯 · "
                                     @"AI任务监控\n\n屏幕录制　%@\n辅助功能　%@\n\nAI "
                                     @"提醒依赖应用提供的任务状态与可访问的界面控件。"),
                                   CGPreflightScreenCaptureAccess() ? L(@"已授权") : L(@"未授权"),
                                   AXIsProcessTrusted() ? L(@"已授权") : L(@"未授权")];
    [a addButtonWithTitle:L(@"完成")];
    [a addButtonWithTitle:L(@"录屏设置")];
    [a addButtonWithTitle:L(@"辅助功能设置")];
    [NSApp activateIgnoringOtherApps:YES];
    NSInteger result = [a runModal];
    if (result == NSAlertSecondButtonReturn || result == NSAlertThirdButtonReturn) {
        NSString *page = result == NSAlertSecondButtonReturn ? @"ScreenCapture" : @"Accessibility";
        [[NSWorkspace sharedWorkspace]
            openURL:[NSURL URLWithString:
                               [@"x-apple.systempreferences:com.apple.preference.security?Privacy_"
                                   stringByAppendingString:page]]];
    }
}
- (void)setupMenu {
    checks = [NSMutableArray array];
    status = [NSStatusBar.systemStatusBar statusItemWithLength:NSVariableStatusItemLength];
    NSImage *symbol = [NSImage imageWithSystemSymbolName:@"rectangle.split.3x1"
                                accessibilityDescription:@"SmartTouchBar"];
    if (symbol)
        status.button.image = symbol;
    else
        status.button.title = @"STB";
    status.button.toolTip = @"SmartTouchBar";
    NSMenu *m = [[NSMenu alloc] initWithTitle:@"SmartTouchBar"];
    status.menu = m;
    NSMenu *clock = [self section:m title:L(@"日期与时间") key:@"Clock"];
    [self flag:clock title:L(@"启用日期与时间") key:@"Clock"];
    [clock addItem:NSMenuItem.separatorItem];
    [self flag:clock title:L(@"显示日期") key:@"Date"];
    [self flag:clock title:L(@"显示星期") key:@"Week"];
    [self flag:clock title:L(@"显示时间") key:@"Time"];
    [self flag:clock title:L(@"显示秒数") key:@"Seconds"];
    [clock addItem:NSMenuItem.separatorItem];
    NSDateFormatter *fmt = [NSDateFormatter new];
    fmt.locale = [NSLocale localeWithLocaleIdentifier:@"zh_CN"];
    NSMutableArray *samples = [NSMutableArray array];
    for (NSString *p in datePatterns()) {
        fmt.dateFormat = p;
        [samples addObject:[fmt stringFromDate:NSDate.date]];
    }
    [self choices:clock title:L(@"日期格式") key:@"Pattern" labels:samples values:nil];
    [self choices:clock
            title:L(@"时间格式")
              key:@"Twelve"
           labels:@[ L(@"24 小时制"), L(@"12 小时制") ]
           values:nil];
    NSArray *points = @[ @14, @16, @18, @20, @22, @24 ];
    [self choices:clock title:L(@"字体大小") key:@"ClockSize" labels:points values:points];
    [self choices:clock
            title:L(@"字体颜色")
              key:@"ClockColor"
           labels:@[ L(@"白色"), L(@"浅灰"), L(@"天蓝"), L(@"薄荷绿"), L(@"暖黄") ]
           values:nil];
    music = [self section:m title:L(@"歌词同步") key:@"Music"];
    state = [self add:music title:L(@"○ 等待播放") action:NULL];
    song = [self add:music title:L(@"等待歌曲信息") action:NULL];
    [music addItem:NSMenuItem.separatorItem];
    toggle = [self add:music
                 title:paused ? L(@"恢复歌词同步") : L(@"暂停歌词同步")
                action:@selector(pause:)];
    [music addItem:NSMenuItem.separatorItem];
    [self choices:music title:L(@"音乐播放器") key:@"MusicPlayer"
           labels:@[L(@"自动"), L(@"QQ 音乐"), L(@"网易云音乐")] values:nil];
    points = @[ @14, @16, @18, @20, @22, @24, @26, @28 ];
    [self choices:music title:L(@"歌词大小") key:@"LyricHeight"
           labels:[@[L(@"跟随时钟字号")] arrayByAddingObjectsFromArray:points]
           values:[@[@0] arrayByAddingObjectsFromArray:points]];
    [self choices:music
            title:L(@"歌词颜色")
              key:@"Tint"
           labels:@[ L(@"跟随播放器"), L(@"白色"), L(@"薄荷绿"), L(@"天蓝"), L(@"暖黄") ]
           values:@[ @0, @4, @1, @2, @3 ]];
    [music addItem:NSMenuItem.separatorItem];
    [self flag:music title:L(@"智能同步") key:@"Smart"];
    [self flag:music title:L(@"逐字高亮") key:@"Highlight"];
    [self flag:music title:L(@"歌词淡入淡出") key:@"Fade"];
    [self flag:music title:L(@"无歌词时显示歌曲信息") key:@"Info"];
    NSMenu *feed = [self section:m title:L(@"实时资讯") key:@"News"];
    [self flag:feed title:L(@"启用实时资讯") key:@"News"];
    [news setup:feed];
    [feed addItem:NSMenuItem.separatorItem];
    [self choices:feed title:L(@"刷新频率") key:@"NewsMinutes"
        labels:@[L(@"5 分钟"),L(@"10 分钟"),L(@"15 分钟"),L(@"30 分钟"),L(@"60 分钟")]
        values:@[@5,@10,@15,@30,@60]];
    [self choices:feed title:L(@"最短停留时间") key:@"NewsSeconds"
        labels:@[L(@"3 秒"),L(@"5 秒"),L(@"8 秒"),L(@"10 秒"),L(@"15 秒"),L(@"30 秒")]
        values:@[@3,@5,@8,@10,@15,@30]];
    [self choices:feed title:L(@"显示数量") key:@"NewsCount"
        labels:@[@"5",@"10",@"20",@"30",@"50"] values:@[@5,@10,@20,@30,@50]];
    [self choices:feed title:L(@"与歌词同屏时的宽度") key:@"NewsWidth"
        labels:@[L(@"自动"),@"25%",@"30%",@"40%",@"50%"] values:@[@0,@25,@30,@40,@50]];
    [self choices:feed title:L(@"字体大小") key:@"NewsSize"
        labels:@[L(@"跟随时钟字号"),@14,@16,@18,@20,@22] values:@[@0,@14,@16,@18,@20,@22]];
    [self choices:feed title:L(@"字体颜色") key:@"NewsColor"
        labels:@[L(@"白色"),L(@"浅灰"),L(@"天蓝"),L(@"薄荷绿"),L(@"暖黄")] values:nil];
    [self flag:feed title:L(@"隐藏已读资讯") key:@"NewsHide"];
    NSMenu *ai = [self section:m title:L(@"AI任务监控") key:@"AI"];
    [self flag:ai title:L(@"启用AI任务监控") key:@"AI"];
    [ai addItem:NSMenuItem.separatorItem];
    for (NSString *name in names())
        [self flag:ai title:L(name) key:name];
    [ai addItem:NSMenuItem.separatorItem];
    [self flag:ai title:L(@"等待确认提醒") key:@"Wait"];
    [self flag:ai title:L(@"任务完成提醒") key:@"Done"];
    [self flag:ai title:L(@"提醒声音") key:@"Sound"];
    [ai addItem:NSMenuItem.separatorItem];
    [self choices:ai
            title:L(@"显示方式")
              key:@"Style"
           labels:@[ L(@"图标 + 名称 + 状态"), L(@"图标 + 状态"), L(@"仅显示图标") ]
           values:nil];
    [self add:ai title:L(@"清除已完成提醒") action:@selector(clearDone:)];
    [m addItem:NSMenuItem.separatorItem];
    login = [self add:m title:L(@"开机自动启动") action:@selector(login:)];
    [self login:nil];
    restore = [self add:m
                  title:systemMode ? L(@"恢复 SmartTouchBar") : L(@"恢复系统触控栏")
                 action:@selector(restore:)];
    [m addItem:NSMenuItem.separatorItem];
    [self add:m title:L(@"关于 SmartTouchBar") action:@selector(about:)];
    [self add:m title:L(@"退出 SmartTouchBar") action:@selector(terminate:)].target = NSApp;
    [self checks];
}
- (void)display {
    if (!board)
        return;
    NSString *text = dateText();
    int palette[] = {0xffffff, 0xc2c6cc, 0x70bcff, 0x50e7b0, 0xffce68};
    NSAttributedString *label = styled(text, NUM(@"ClockSize"), rgb(palette[NUM(@"ClockColor")]));
    if (![label isEqualToAttributedString:board.clockText.attributedStringValue])
        board.clockText.attributedStringValue = label;
    NSMutableArray *modes = [NSMutableArray array];
    BOOL any = NO;
    for (int i = 0; i < 3; i++) {
        int bits = ON(@"AI") && ON(names()[i]) ? [signals[i] intValue] : 0;
        int mode = (bits & 2) && ON(@"Wait") ? 2 : ((bits & 1) && ON(@"Done") ? 1 : 0);
        any |= mode > 0;
        [modes addObject:@(mode)];
    }
    board.modes = modes;
    board.lyricsVisible = shown;
    if (systemMode || sleeping || exiting || (!shown && !text.length && !any && !board.ticker.story)) {
        if (presented)
            [NSTouchBar dismissSystemModalTouchBar:bar];
        presented = NO;
        return;
    }
    [board arrange];
    if (!presented &&
        [NSTouchBar
            respondsToSelector:@selector(presentSystemModalTouchBar:systemTrayItemIdentifier:)] &&
        [NSTouchBar respondsToSelector:@selector(dismissSystemModalTouchBar:)]) {
        [NSTouchBar presentSystemModalTouchBar:bar systemTrayItemIdentifier:nil];
        presented = YES;
    }
}
- (void)monitor:(id)sender {
    if (scanning || sleeping || systemMode || !ON(@"AI"))
        return;
    scanning = YES;
    NSArray *flags = @[ @(ON(@"Codex")), @(ON(@"WorkBuddy")), @(ON(@"豆包")) ];
    dispatch_async(queue, ^{
        NSArray *result = [self->watch scan:flags];
        dispatch_async(dispatch_get_main_queue(), ^{
            self->scanning = NO;
            NSArray *old = self->board.modes;
            self->signals = result;
            [self display];
            if (ON(@"Sound") && !self->systemMode && !self->sleeping)
                for (int i = 0; i < 3; i++)
                    if ([self->board.modes[i] intValue] && ![old[i] isEqual:self->board.modes[i]]) {
                        [[NSSound soundNamed:@"Pop"] play];
                        break;
                    }
        });
    });
}
- (void)clearDone:(id)sender {
    int i = [sender isKindOfClass:NSButton.class] ? (int)[sender tag] : -1;
    dispatch_async(queue, ^{
        [self->watch clear:i];
    });
    NSMutableArray *a = [signals mutableCopy];
    for (int j = 0; j < 3; j++)
        if (i < 0 || j == i)
            a[j] = @([a[j] intValue] & 2);
    signals = a;
    [self display];
}
- (void)visit:(NSButton *)b {
    NSRunningApplication *app =
        [NSRunningApplication runningApplicationsWithBundleIdentifier:appIDs()[b.tag]].firstObject;
    if ([app activateWithOptions:0] && [board.modes[b.tag] intValue] == 1)
        [self clearDone:b];
}
- (void)rest:(NSNotification *)n {
    sleeping = YES;
    [news configure:YES];
    active = NO;
    [self reset];
}
- (void)wake:(NSNotification *)n {
    sleeping = NO;
    [news configure:systemMode];
    polls = 0;
    [self reset];
    [self refresh:nil];
}
- (void)drawImage:(NSImage *)pic key:(NSUInteger)key {
    if (!active || !pic)
        return;
    if (key != 1)
        missingSince = 0;
    if (ON(@"Fade") && shown && signature != key && CACurrentMediaTime() - lastFade > 0.35 &&
        !NSWorkspace.sharedWorkspace.accessibilityDisplayShouldReduceMotion) {
        lastFade = CACurrentMediaTime();
        CATransition *a = [CATransition animation];
        a.type = kCATransitionFade;
        a.duration = 0.18;
        [line.layer addAnimation:a forKey:@"sentence"];
    }
    signature = key;
    [line displayPicture:pic sentence:key];
    [self show];
    if (selected == PlayerCloud && key != 1) {
        state.title = detailPage ? L(@"● 网易云音乐 · 播放详情页") : L(@"● 网易云音乐 · 桌面歌词");
        return;
    }
    state.title = key == 1 ? L(@"○ 暂无歌词 · 显示歌曲信息")
                         : (detailPage ? L(@"● 歌词同步中 · 播放详情页") : L(@"● 歌词同步中 · 播放栏"));
}
- (void)missingAt:(CFTimeInterval)now {
    if (!active || sleeping)
        return;
    if (!missingSince)
        missingSince = now;
    if (!showTrackAfterGap(missingSince, now)) {
        if (!shown)
            state.title = (selected == PlayerCloud ? L(@"○ 请打开网易云音乐播放详情页") : L(@"○ 等待歌词"));
        return;
    }
    if (!ON(@"Info") || !track.length) {
        [self hide];
        state.title = (selected == PlayerCloud ? L(@"○ 请打开网易云音乐播放详情页") : L(@"○ 等待歌词"));
        return;
    }
    if (shown && signature == 1)
        return;
    CGFloat fontSize = lyricPoints();
    CGFloat h = MIN(30, ceil(fontSize * 1.3));
    NSDictionary *attrs = @{
        NSFontAttributeName : [NSFont systemFontOfSize:MIN(fontSize,24) weight:NSFontWeightMedium],
        NSForegroundColorAttributeName : NSColor.whiteColor
    };
    NSAttributedString *s = [[NSAttributedString alloc] initWithString:track attributes:attrs];
    NSImage *pic = [NSImage imageWithSize:NSMakeSize(ceil(s.size.width) + 4, h)
                                  flipped:NO
                           drawingHandler:^BOOL(NSRect r) {
                               [s drawAtPoint:NSMakePoint(2, round((h - s.size.height) / 2))];
                               return YES;
                           }];
    [self drawImage:pic key:1];
}
- (void)applicationWillTerminate:(NSNotification *)n {
    exiting = YES;
    [news configure:YES];
    [self hide];
}
- (void)applicationDidFinishLaunching:(NSNotification *)n {
    [PREF registerDefaults:@{
        @"NewsCount" : @20, @"NewsMinutes" : @10, @"NewsSeconds" : @8,
        @"Smart" : @YES,
        @"Login" : @NO,
        @"LyricHeight" : @22,
        @"Clock" : @YES,
        @"ClockSize" : @20,
        @"Date" : @YES,
        @"Week" : @YES,
        @"Time" : @YES,
        @"Highlight" : @YES,
        @"Fade" : @YES,
        @"Info" : @YES,
        @"Paused" : @YES,
        @"AI" : @NO,
        @"Codex" : @YES,
        @"WorkBuddy" : @YES,
        @"豆包" : @YES,
        @"Wait" : @YES,
        @"Done" : @YES
    }];
    smart = ON(@"Smart");
    paused = ON(@"Paused");
    systemMode = ON(@"Native");
    signals = @[ @0, @0, @0 ];
    watch = [TaskMonitor new];
    queue = dispatch_queue_create("SmartTouchBar.monitor", DISPATCH_QUEUE_SERIAL);
    news = [News new];
    [self setupMenu];
    bar = [NSTouchBar new];
    NSCustomTouchBarItem *item = [[NSCustomTouchBarItem alloc]
        initWithIdentifier:@"io.github.hanbaobao511.SmartTouchBar.line"];
    line = [[LyricButton alloc] initWithFrame:NSZeroRect];
    line.title = @"";
    line.target = self;
    line.action = @selector(pause:);
    line.bordered = NO;
    line.wantsLayer = YES;
    line.alignment = NSTextAlignmentCenter;
    line.imagePosition = NSImageOnly;
    [line setContentHuggingPriority:1 forOrientation:NSLayoutConstraintOrientationHorizontal];
    board = [[Board alloc] initWithFrame:NSMakeRect(0, 0, 621, 30)];
    board.ticker = news.ticker;
    [board addSubview:board.ticker];
    board.lyric = line;
    [board addSubview:line];
    for (NSButton *btn in board.badges) {
        btn.target = self;
        btn.action = @selector(visit:);
    }
    [board setContentHuggingPriority:1 forOrientation:NSLayoutConstraintOrientationHorizontal];
    item.view = board;
    bar.templateItems = [NSSet setWithObject:item];
    bar.defaultItemIdentifiers = @[ item.identifier ];
    __weak Strip *owner = self;
    news.changed = ^{
        [owner checks];
        [owner display];
    };
    [news configure:systemMode];
    NSNotificationCenter *nc = NSWorkspace.sharedWorkspace.notificationCenter;
    for (NSString *event in
         @[ NSWorkspaceWillSleepNotification, NSWorkspaceScreensDidSleepNotification ])
        [nc addObserver:self selector:@selector(rest:) name:event object:nil];
    for (NSString *event in
         @[ NSWorkspaceDidWakeNotification, NSWorkspaceScreensDidWakeNotification ])
        [nc addObserver:self selector:@selector(wake:) name:event object:nil];
    [nc addObserver:self
           selector:@selector(refresh:)
               name:NSWorkspaceDidTerminateApplicationNotification
             object:nil];
    [NSTimer scheduledTimerWithTimeInterval:0.8
                                     target:self
                                   selector:@selector(refresh:)
                                   userInfo:nil
                                    repeats:YES];
    [NSTimer scheduledTimerWithTimeInterval:1.0
                                     target:self
                                   selector:@selector(monitor:)
                                   userInfo:nil
                                    repeats:YES];
    [self refresh:nil];
    [self monitor:nil];
    [NSTimer scheduledTimerWithTimeInterval:0.14
                                     target:self
                                   selector:@selector(update:)
                                   userInfo:nil
                                    repeats:YES];
}
- (void)update:(id)sender {
    if (!active || sleeping || systemMode)
        return;
    double now = CACurrentMediaTime();
    if (busy) {
        if (now-started < 1.25)
            return;
        ++epoch;
        busy = NO;
        source = nil;
        [self missingAt:now];
    }
    if (now < retryAt)
        return;
    NSUInteger request = ++epoch;
    started = now;
    if (now >= scanAt) {
        scanAt = now + 1;
        if (!CGPreflightScreenCaptureAccess()) {
            [self hide];
            source = nil;
            state.title = L(@"○ 需要录屏权限 · 见关于 SmartTouchBar");
            return;
        }
        BOOL isCloud = selected == PlayerCloud;
        pid_t pid = player.processIdentifier;
        if (!player || player.terminated || (!isCloud && playerUnavailable(player))) {
            source = nil;
            [self missingAt:now];
            return;
        }
        busy = YES;
        [SCShareableContent getShareableContentExcludingDesktopWindows:NO onScreenWindowsOnly:NO
            completionHandler:^(SCShareableContent *content, NSError *error) {
                SCWindow *primary = nil, *floating = nil;
                for (SCWindow *w in content.windows) {
                    if (w.owningApplication.processID != pid) continue;
                    if (isCloud && w.isOnScreen && cloudLyricWindow(w.frame.size, w.windowLayer, w.title)) {
                        floating = w;
                        continue;
                    }
                    if (w.windowLayer != 0) continue;
                    if (isCloud) {
                        if (!w.isOnScreen || CGRectIsEmpty(cloudDetailRegion(w.frame.size))) continue;
                    } else if (CGRectIsEmpty(lyricRegion(w.frame.size, NO))) continue;
                    if (!primary || w.frame.size.width*w.frame.size.height >
                            primary.frame.size.width*primary.frame.size.height)
                        primary = w;
                }
                // QQ Music's detail view has a second co-located player window.
                if (floating) primary = floating;
                BOOL detail = isCloud && !floating;
                for (SCWindow *w in content.windows) {
                    if (!isCloud && primary && w.windowID != primary.windowID && w.windowLayer == 0 &&
                        w.owningApplication.processID == pid &&
                        CGRectEqualToRect(w.frame, primary.frame)) {
                        detail = YES;
                        break;
                    }
                }
                dispatch_async(dispatch_get_main_queue(), ^{
                    if (request != self->epoch)
                        return;
                    self->busy = NO;
                    if (self->source.windowID != primary.windowID || detail != self->detailPage ||
                        !CGSizeEqualToSize(self->source.frame.size, primary.frame.size)) {
                        self->previousShape = nil;
                        self->lastSample = nil;
                        self->lastMotion = 0;
                    }
                    self->source = primary;
                    self->detailPage = detail;
                    if (!primary)
                        [self missingAt:CACurrentMediaTime()];
                });
            }];
        return;
    }
    if (!source) {
        if (missingSince)
            [self missingAt:now];
        return;
    }
    busy = YES;
    BOOL isCloud = selected == PlayerCloud;
    BOOL detail = detailPage;
    CGSize size = source.frame.size;
    CGRect region = isCloud ? (detail ? cloudDetailRegion(size) : (CGRect){CGPointZero,size})
                            : lyricRegion(size, detail);
    SCContentFilter *filter = [[SCContentFilter alloc] initWithDesktopIndependentWindow:source];
    SCStreamConfiguration *cfg = [SCStreamConfiguration new];
    cfg.showsCursor = NO;
    cfg.ignoreShadowsSingleWindow = YES;
    if (isCloud) cfg.backgroundColor = NSColor.clearColor.CGColor;
    // The detail window's sourceRect is displaced on some displays. Crop its
    // native frame in memory; only retain the active lyric strip.
    BOOL fullFrame = detail && !isCloud;
    if (!fullFrame && (!isCloud || detail)) cfg.sourceRect = region;
    cfg.width = 2*(fullFrame ? size.width : region.size.width);
    cfg.height = 2*(fullFrame ? size.height : region.size.height);
    [SCScreenshotManager captureImageWithFilter:filter configuration:cfg
        completionHandler:^(CGImageRef image, NSError *error) {
            LyricFrame *frame = nil;
            if (image && !error) {
                if (isCloud) {
                    frame = detail ? cloudDetailLine(image) : cloudLyricLine(image);
                } else if (detail) {
                    CGRect crop = CGRectApplyAffineTransform(region,CGAffineTransformMakeScale(2,2));
                    CGImageRef row = CGImageCreateWithImageInRect(image,crop);
                    if (row) {
                        frame = extractLine(row, YES);
                        CGImageRelease(row);
                    }
                } else {
                    frame = extractLine(image, NO);
                }
            }
            dispatch_async(dispatch_get_main_queue(), ^{
                if (request != self->epoch)
                    return;
                self->busy = NO;
                double t = CACurrentMediaTime();
                if (error)
                    self->retryAt = t + 0.65;
                [self consume:frame at:t];
            });
        }];
}

- (void)consume:(LyricFrame *)frame at:(double)now {
    if (!frame) {
        [self missingAt:now];
        return;
    }
    if (selected == PlayerCloud) {
        [self render:frame];
        return;
    }
    // A static track label, blank interval or cached off-Space frame should
    // not masquerade as live lyrics. Require actual karaoke movement.
    if (advancingLine(lastSample, frame))
        lastMotion = now;
    lastSample = frame;
    if (!lastMotion || showTrackAfterGap(lastMotion, now)) {
        if (lastMotion && !missingSince)
            missingSince = lastMotion;
        [self missingAt:now];
        return;
    }
    [self render:frame];
}

- (void)render:(LyricFrame *)f {
    NSImage *pic = f.picture;
    NSData *mask = f.outline;
    CGRect bounds = f.bounds;

    BOOL different = self->previousShape.length != mask.length;
    if (!different) {
        const unsigned char *a = self->previousShape.bytes, *b = mask.bytes;
        NSUInteger diff = 0, total = 0;
        for (NSUInteger i = 0; i < mask.length; i++) {
            diff += abs(a[i] - b[i]);
            total += a[i] + b[i];
        }
        different = diff > total * 0.19;
    }
    self->previousShape = mask;
    NSUInteger key = self->signature;
    if (key <= 1)
        key = 2;
    else if (different)
        key++;
    // Hold the same source rectangle for all karaoke frames of a sentence.
    NSUInteger height = lyricPoints();
    if (different || self->signature <= 1 || height != self->stableHeight) {
        // Scale the glyphs, not the blank margins of the two source windows.
        CGFloat band = ceil(MAX(bounds.size.height + 4, bounds.size.height * 1.22));
        CGFloat width = MIN(pic.size.width, ceil(bounds.size.width + 24));
        self->stableCrop =
            CGRectMake(MAX(0, MIN(pic.size.width - width,
                                  round(CGRectGetMidX(bounds) - width / 2))),
                       MAX(0, MIN(pic.size.height - band,
                                  round(CGRectGetMidY(bounds) - band / 2))),
                       width, MIN(band, pic.size.height));
        self->stableHeight = height;
    }
    CGRect r = self->stableCrop;
    CGImageRef frame = CGImageCreateWithImageInRect(
        [pic CGImageForProposedRect:NULL context:nil hints:nil], r);
    if (!frame)
        return;
    CGFloat displayHeight = MIN(29, round(height * 1.18));
    NSImage *stable = [[NSImage alloc]
        initWithCGImage:frame
                   size:NSMakeSize(displayHeight * r.size.width / r.size.height, displayHeight)];
    CGImageRelease(frame);
    [self drawImage:stable key:key];
}
@end
int main() {
    @autoreleasepool {
        NSApplication *app = NSApplication.sharedApplication;
        Strip *s = [Strip new];
        app.delegate = s;
        [app run];
    }
    return 0;
}
