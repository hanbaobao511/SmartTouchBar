#import "TouchBar/Board.h"
#import "Music/QQMusic.h"
#import "AI/TaskMonitor.h"
@interface Strip : NSObject <NSApplicationDelegate, NSMenuDelegate> {
    NSMenuItem *song, *login, *restore;
    NSMenu *music;
    NSMutableArray *checks;
    Board *board;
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
    NSStatusItem *status;
    NSMenuItem *state, *toggle, *floatingItem;
    BOOL manualOff;
    NSTouchBar *bar;
    NSButton *line;
    BOOL opened, desktop;
    BOOL busy, shown, paused;
    SCWindow *source;
    int tick;
    NSUInteger epoch;
}
@end
@implementation Strip
// Returns the current QQ Music command, never a cached guess.
- (id)lyricCommand {
    if (!AXIsProcessTrusted())
        return nil;
    NSRunningApplication *qq =
        [NSRunningApplication runningApplicationsWithBundleIdentifier:@"com.tencent.QQMusicMac"]
            .firstObject;
    if (!qq)
        return nil;
    AXUIElementRef app = AXUIElementCreateApplication(qq.processIdentifier);
    AXUIElementSetMessagingTimeout(app, 0.25);
    id root = readAX(app, @"AXMenuBar");
    id cmd = root ? findLyricItem((__bridge AXUIElementRef)root, 0) : nil;
    CFRelease(app);
    return cmd;
}
- (void)menuNeedsUpdate:(NSMenu *)menu {
    if (menu != music)
        return;
    if (!paused && !CGPreflightScreenCaptureAccess()) {
        state.title = L(@"○ 需要录屏权限 · 见关于 SmartTouchBar");
    }
    if (!AXIsProcessTrusted()) {
        floatingItem.title = L(@"授权辅助功能以控制桌面歌词…");
        return;
    }
    id cmd = [self lyricCommand];
    floatingItem.title = cmd ? L(readAX((__bridge AXUIElementRef)cmd, @"AXTitle"))
                             : L(@"打开 QQ 音乐以控制桌面歌词");
}
- (BOOL)pressCommand:(id)cmd {
    return cmd && AXUIElementPerformAction((__bridge AXUIElementRef)cmd, kAXPressAction) ==
                      kAXErrorSuccess;
}
- (void)floating:(BOOL)needed {
    if (needed == opened || (needed && manualOff))
        return;
    id cmd = [self lyricCommand];
    if (!cmd)
        return;
    NSString *name = readAX((__bridge AXUIElementRef)cmd, @"AXTitle");
    if ([name isEqual:(needed ? @"打开桌面歌词" : @"关闭桌面歌词")] && [self pressCommand:cmd])
        opened = needed;
}
- (void)assist:(id)sender {
    if (!AXIsProcessTrusted()) {
        AXIsProcessTrustedWithOptions(
            (__bridge CFDictionaryRef) @{(__bridge NSString *)kAXTrustedCheckOptionPrompt : @YES});
        [[NSWorkspace sharedWorkspace]
            openURL:[NSURL URLWithString:@"x-apple.systempreferences:com.apple.preference.security?"
                                         @"Privacy_Accessibility"]];
        return;
    }
    id cmd = [self lyricCommand];
    if (!cmd) {
        NSURL *url = [NSWorkspace.sharedWorkspace
            URLForApplicationWithBundleIdentifier:@"com.tencent.QQMusicMac"];
        if (url)
            [NSWorkspace.sharedWorkspace openURL:url];
        return;
    }
    BOOL turningOn = [readAX((__bridge AXUIElementRef)cmd, @"AXTitle") isEqual:@"打开桌面歌词"];
    if (![self pressCommand:cmd]) {
        NSBeep();
        return;
    }
    opened = NO;
    manualOff = !turningOn;
    [self reset];
    dispatch_after(dispatch_time(DISPATCH_TIME_NOW, 450 * NSEC_PER_MSEC), dispatch_get_main_queue(),
                   ^{
                       [self menuNeedsUpdate:self->music];
                       if (![self->floatingItem.title
                               isEqual:(turningOn ? L(@"关闭桌面歌词") : L(@"打开桌面歌词"))]) {
                           self->state.title = L(@"切换未确认，请检查 QQ 音乐");
                           NSBeep();
                       }
                   });
}
- (void)hide {
    shown = NO;
    line.image = nil;
    [self display];
}
- (void)show {
    shown = YES;
    [self display];
}
- (void)reset {
    epoch++;
    source = nil;
    tick = 0;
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
        if (opened)
            [self floating:NO];
        track = nil;
        song.title = L(@"等待歌曲信息");
        state.title = L(@"○ 歌词同步已暂停");
        [self display];
        return;
    }
    NSRunningApplication *qq =
        [NSRunningApplication runningApplicationsWithBundleIdentifier:QQ].firstObject;
    BOOL trusted = AXIsProcessTrusted();
    NSInteger mode = -1;
    NSString *title = nil;
    if (qq && trusted) {
        id app = CFBridgingRelease(AXUIElementCreateApplication(qq.processIdentifier));
        AXUIElementSetMessagingTimeout((__bridge AXUIElementRef)app, 0.2);
        mode = playerState(app);
        if (!track.length || polls % 3 == 0)
            title = playerTitle(app);
    }
    if (!qq) {
        track = nil;
        opened = NO;
        manualOff = NO;
    } else if (!title.length && (!track.length || polls % 3 == 0))
        title = recentTrack();
    if (title.length && ![track isEqual:title]) {
        track = title;
        signature = 0;
        [self reset];
    }
    song.title = track.length ? track : (qq ? L(@"等待歌曲信息") : L(@"QQ 音乐未运行"));
    BOOL playing = qq && (mode >= 0 ? mode == 1 : audioRunning(qq.processIdentifier));
    BOOL run = !systemMode && qq && !paused && (!smart || playing);
    if (active != run) {
        active = run;
        [self reset];
    }
    if (!run) {
        if (opened)
            [self floating:NO];
        state.title =
            paused ? L(@"○ 歌词同步已暂停") : (!qq ? L(@"○ 等待 QQ 音乐") : L(@"○ 等待播放"));
    } else if (!shown && !missingSince)
        state.title = L(@"○ 等待歌词");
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
    if ([key isEqual:@"AI"] && ON(@"AI") && !AXIsProcessTrusted())
        AXIsProcessTrustedWithOptions(
            (__bridge CFDictionaryRef) @{(__bridge NSString *)kAXTrustedCheckOptionPrompt : @YES});
    if ([key isEqual:@"Smart"]) {
        smart = ON(@"Smart");
        if (!smart)
            [self floating:NO];
    }
    if ([key isEqual:@"LyricHeight"])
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
        [NSString stringWithFormat:L(@"作者：John\n\n日期与时间 · 音乐歌词同步 · "
                                     @"AI任务状态监控\n\n屏幕录制　%@\n辅助功能　%@\n\nAI "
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
    NSArray *points = @[ @16, @18, @20, @22, @24 ];
    [self choices:clock title:L(@"字体大小") key:@"ClockSize" labels:points values:points];
    [self choices:clock
            title:L(@"字体颜色")
              key:@"ClockColor"
           labels:@[ L(@"白色"), L(@"浅灰"), L(@"天蓝"), L(@"薄荷绿"), L(@"暖黄") ]
           values:nil];
    music = [self section:m title:L(@"音乐歌词同步") key:@"Music"];
    music.delegate = self;
    state = [self add:music title:L(@"○ 等待播放") action:NULL];
    song = [self add:music title:L(@"等待歌曲信息") action:NULL];
    [music addItem:NSMenuItem.separatorItem];
    toggle = [self add:music
                 title:paused ? L(@"恢复歌词同步") : L(@"暂停歌词同步")
                action:@selector(pause:)];
    floatingItem = [self add:music title:L(@"打开桌面歌词") action:@selector(assist:)];
    [music addItem:NSMenuItem.separatorItem];
    points = @[ @18, @20, @22, @24, @26, @28 ];
    [self choices:music title:L(@"歌词大小") key:@"LyricHeight" labels:points values:points];
    [self choices:music
            title:L(@"歌词颜色")
              key:@"Tint"
           labels:@[ L(@"跟随 QQ 音乐"), L(@"白色"), L(@"薄荷绿"), L(@"天蓝"), L(@"暖黄") ]
           values:@[ @0, @4, @1, @2, @3 ]];
    [music addItem:NSMenuItem.separatorItem];
    [self flag:music title:L(@"智能同步") key:@"Smart"];
    [self flag:music title:L(@"逐字高亮") key:@"Highlight"];
    [self flag:music title:L(@"歌词淡入淡出") key:@"Fade"];
    [self flag:music title:L(@"无歌词时显示歌曲信息") key:@"Info"];
    NSMenu *ai = [self section:m title:L(@"AI任务状态监控") key:@"AI"];
    [self flag:ai title:L(@"启用AI任务状态监控") key:@"AI"];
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
    if (systemMode || sleeping || exiting || (!shown && !text.length && !any)) {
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
    active = NO;
    [self reset];
}
- (void)wake:(NSNotification *)n {
    sleeping = NO;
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
    line.image = pic;
    [self show];
    state.title = L(@"● 歌词同步中");
}
- (void)missingAt:(CFTimeInterval)now {
    if (!active || sleeping)
        return;
    if (!missingSince)
        missingSince = now;
    if (!showTrackAfterGap(missingSince, now)) {
        if (!shown)
            state.title = L(@"○ 等待歌词");
        return;
    }
    if (!ON(@"Info") || !track.length) {
        [self hide];
        state.title = L(@"○ 等待歌词");
        return;
    }
    if (shown && signature == 1)
        return;
    CGFloat h = [PREF integerForKey:@"LyricHeight"];
    NSDictionary *attrs = @{
        NSFontAttributeName : [NSFont systemFontOfSize:h * 0.72 weight:NSFontWeightMedium],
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
    [self floating:NO];
    [self hide];
}
- (void)applicationDidFinishLaunching:(NSNotification *)n {
    [PREF registerDefaults:@{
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
    [self setupMenu];
    bar = [NSTouchBar new];
    NSCustomTouchBarItem *item = [[NSCustomTouchBarItem alloc]
        initWithIdentifier:@"io.github.hanbaobao511.SmartTouchBar.line"];
    line = [NSButton buttonWithTitle:@"" target:self action:@selector(pause:)];
    line.bordered = NO;
    line.wantsLayer = YES;
    line.alignment = NSTextAlignmentCenter;
    line.imagePosition = NSImageOnly;
    line.imageScaling = NSImageScaleProportionallyDown;
    [line setContentHuggingPriority:1 forOrientation:NSLayoutConstraintOrientationHorizontal];
    board = [[Board alloc] initWithFrame:NSMakeRect(0, 0, 621, 30)];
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
    if (!active || busy || sleeping || systemMode)
        return;
    NSUInteger e = epoch;
    if (tick++ % 11 == 0) {
        if (!CGPreflightScreenCaptureAccess()) {
            missingSince = 0;
            [self hide];
            source = nil;
            state.title = L(@"○ 需要录屏权限 · 见关于 SmartTouchBar");
            return;
        }
        busy = YES;
        [SCShareableContent
            getShareableContentExcludingDesktopWindows:YES
                                   onScreenWindowsOnly:NO
                                     completionHandler:^(SCShareableContent *content,
                                                         NSError *error) {
                                         SCWindow *candidate = nil;
                                         __block SCWindow *backup = nil;
                                         for (SCWindow *win in content.windows) {
                                             if ([win.owningApplication.bundleIdentifier
                                                     isEqual:@"com.tencent.QQMusicMac"] &&
                                                 [win.title isEqual:@"RoundCornerWindow"] &&
                                                 win.windowLayer == 25 &&
                                                 win.frame.size.width > 2 * win.frame.size.height &&
                                                 win.frame.size.height >= 75)
                                                 backup = win;
                                             // The system hosts QQ Music's menu extra in Control
                                             // Center.
                                             if (![win.owningApplication.bundleIdentifier
                                                     isEqual:@"com.apple.controlcenter"] ||
                                                 ![win.title isEqual:@"com.tencent.QQMusicMac"])
                                                 continue;
                                             CGSize s = win.frame.size;
                                             if (s.width >= 90 && s.height >= 18 &&
                                                 s.height <= 48 && win.windowLayer == 25 &&
                                                 (!candidate || win.isOnScreen))
                                                 candidate = win;
                                         }
                                         dispatch_async(dispatch_get_main_queue(), ^{
                                             self->busy = NO;
                                             if (e != self->epoch)
                                                 return;
                                             BOOL hidden =
                                                 !candidate || candidate.frame.origin.y < 0;
                                             if (!hidden && self->manualOff)
                                                 self->manualOff = NO;
                                             if (!error && self->smart)
                                                 [self floating:hidden];
                                             if (backup && AXIsProcessTrusted()) {
                                                 id cmd = [self lyricCommand];
                                                 if (cmd &&
                                                     [readAX((__bridge AXUIElementRef)cmd,
                                                             @"AXTitle") isEqual:@"打开桌面歌词"])
                                                     backup = nil;
                                             }
                                             self->desktop = backup != nil;
                                             self->source = backup ?: candidate;
                                             if (error) {
                                                 self->missingSince = 0;
                                                 [self hide];
                                                 self->state.title =
                                                     L(@"无法读取窗口，请检查录屏权限");
                                                 return;
                                             }
                                             if (hidden && !backup) {
                                                 self->source = nil;
                                                 [self missingAt:CACurrentMediaTime()];
                                                 return;
                                             }
                                         });
                                     }];
        return;
    }
    if (!source) {
        if (missingSince)
            [self missingAt:CACurrentMediaTime()];
        return;
    }
    busy = YES;
    BOOL fallback = desktop;
    SCContentFilter *filter = [[SCContentFilter alloc] initWithDesktopIndependentWindow:source];
    SCStreamConfiguration *cfg = [SCStreamConfiguration new];
    cfg.showsCursor = NO;
    cfg.ignoreShadowsSingleWindow = YES;
    cfg.backgroundColor = NSColor.clearColor.CGColor;
    cfg.width = round(2 * source.frame.size.width);
    cfg.height = round(2 * source.frame.size.height);
    [SCScreenshotManager
        captureImageWithFilter:filter
                 configuration:cfg
             completionHandler:^(CGImageRef image, NSError *error) {
                 // Exclude the QQ Music icon and normalize dark/light menu text on OLED.
                 NSImage *pic = nil;
                 NSData *mask = nil;
                 CGRect bounds = CGRectZero;
                 if (image && CGImageGetWidth(image) > 80) {
                     size_t w = CGImageGetWidth(image), h = CGImageGetHeight(image);
                     // QQ Music's floating window reserves the upper 36 points for controls.
                     CGRect rect =
                         fallback ? CGRectMake(2, 76, w - 4, h - 84) : CGRectMake(0, 0, w - 76, h);
                     CGImageRef lyrics = CGImageCreateWithImageInRect(image, rect);
                     pic = trim(lyrics, fallback, &mask, &bounds);
                     CGImageRelease(lyrics);
                 }
                 dispatch_async(dispatch_get_main_queue(), ^{
                     self->busy = NO;
                     if (e != self->epoch)
                         return;
                     // A still line or a long held note is still a lyric.
                     if (!pic) {
                         [self missingAt:CACurrentMediaTime()];
                         return;
                     }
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
                     NSUInteger height = [PREF integerForKey:@"LyricHeight"];
                     if (height < 18 || height > 30)
                         height = 25;
                     if (different || self->signature <= 1 || height != self->stableHeight) {
                         CGFloat band = fallback ? 62 : 36;
                         if (bounds.size.height > band - 2)
                             band = ceil(bounds.size.height + 6);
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
                     NSImage *stable = [[NSImage alloc]
                         initWithCGImage:frame
                                    size:NSMakeSize(height * r.size.width / r.size.height, height)];
                     CGImageRelease(frame);
                     [self drawImage:stable key:key];
                 });
             }];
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
