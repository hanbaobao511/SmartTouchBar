#import "TaskMonitor.h"
// The monitor reads status metadata and accessible control names, never prompts or replies.
static NSDictionary *taskRows(int index) {
    NSString *path = [(index ? @"~/.workbuddy/workbuddy.db"
                             : @"~/.codex/thread_history_1.sqlite") stringByExpandingTildeInPath];
    const char *sql =
        index
            ? "SELECT id,status,last_activity_at FROM sessions WHERE deleted_at IS NULL ORDER BY "
              "updated_at DESC LIMIT 100"
            : "SELECT turn_id,status,completed_at FROM thread_turns ORDER BY rowid DESC LIMIT 100";
    sqlite3 *db = NULL;
    sqlite3_stmt *q = NULL;
    NSMutableDictionary *rows = nil;
    if (!sqlite3_open_v2(path.fileSystemRepresentation, &db, SQLITE_OPEN_READONLY, NULL) &&
        !sqlite3_prepare_v2(db, sql, -1, &q, NULL)) {
        rows = [NSMutableDictionary dictionary];
        int rc;
        while ((rc = sqlite3_step(q)) == SQLITE_ROW) {
            const char *key = (const char *)sqlite3_column_text(q, 0),
                       *status = (const char *)sqlite3_column_text(q, 1);
            if (key && status)
                rows[@(key)] = @[ @(status), @(sqlite3_column_int64(q, 2)) ];
        }
        if (rc != SQLITE_DONE)
            rows = nil;
    }
    sqlite3_finalize(q);
    if (db)
        sqlite3_close(db);
    return rows;
}
static void controls(AXUIElementRef el, int depth, Hints *h) {
    if (depth > 70 || ++h->nodes > 3600 || CACurrentMediaTime() > h->deadline)
        return;
    NSString *role = readAX(el, @"AXRole");
    if ([role isEqual:@"AXWebArea"])
        h->web = YES;
    if ([role isEqual:@"AXStaticText"] || [role isEqual:@"AXTextArea"] ||
        [role isEqual:@"AXTextField"])
        return;
    if (h->doubao) {
        if ([role isEqual:@"AXSheet"] || [role isEqual:@"AXDialog"])
            h->dialog = YES;
        if ([role isEqual:@"AXGroup"]) {
            NSArray *classes = readAX(el, @"AXDOMClassList");
            for (NSString *c in classes) {
                if ([c hasPrefix:@"message-list-"])
                    h->list = YES;
                if (h->list && [c containsString:@"--chat-input-editor-font-size"]) {
                    h->bubbles++;
                    h->read = 0;
                    h->suggestions = 0;
                    h->finished = 0;
                    h->answerNodes = 0;
                }
                if ([c hasPrefix:@"suggest-message-"])
                    h->suggestions++;
                if ([c hasPrefix:@"permission-request-"] || [c hasPrefix:@"confirm-dialog-"] ||
                    [c hasPrefix:@"approval-card-"])
                    h->dialog = YES;
            }
            if (h->list && h->bubbles)
                h->answerNodes++;
        }
    }
    if ([role isEqual:@"AXButton"] || [role isEqual:@"AXMenuButton"] ||
        (h->doubao && [role isEqual:@"AXCheckBox"])) {
        for (NSString *key in @[ @"AXTitle", @"AXDescription", @"AXHelp" ]) {
            NSString *t = readAX(el, key);
            if (![t isKindOfClass:NSString.class] || !t.length || t.length > 48)
                continue;
            if ([@[
                    @"允许一次", @"始终允许", @"允许本次操作", @"仅允许一次", @"同意并继续",
                    @"批准一次", @"Allow once", @"Approve once", @"确认执行", @"批准并继续"
                ] containsObject:t])
                h->waiting++;
            if ([@[ @"批准", @"允许", @"确认", @"同意", @"Approve", @"Allow", @"Accept" ]
                    containsObject:t])
                h->approve++;
            if ([@[ @"拒绝", @"不允许", @"拒绝执行", @"Deny", @"Reject", @"Decline" ]
                    containsObject:t])
                h->deny++;
            if ([@[
                    @"停止生成", @"停止回答", @"停止输出", @"停止思考", @"停止任务", @"停止执行",
                    @"停止运行", @"停止", @"Stop generating", @"Stop"
                ] containsObject:t])
                h->running++;
            if ([t hasPrefix:@"共用时"] || [t isEqual:@"任务已完成"] || [t isEqual:@"重新生成"] ||
                [t isEqual:@"重新回答"])
                h->finished++;
            if ([t isEqual:@"朗读"])
                h->read++;
            if (h->doubao) {
                if ([@[
                        @"仅本次允许", @"本次允许", @"允许并继续", @"申请授权", @"授权并继续",
                        @"同意执行", @"确认并继续", @"确认并执行", @"确认操作", @"允许执行",
                        @"始终允许此操作", @"继续执行", @"允许本次", @"允许此次操作", @"同意一次",
                        @"确认授权", @"允许访问", @"批准执行"
                    ] containsObject:t])
                    h->waiting++;
                if ([@[ @"确定", @"确认", @"同意", @"允许", @"授权", @"继续", @"执行", @"确认提交" ]
                        containsObject:t])
                    h->accept++;
                if ([@[ @"取消", @"拒绝", @"不允许", @"拒绝并停止", @"暂不允许", @"不同意" ]
                        containsObject:t])
                    h->cancel++;
                if ([@[
                        @"停止回复", @"停止思考并回答", @"停止响应", @"取消生成", @"停止作答",
                        @"中断任务"
                    ] containsObject:t])
                    h->running++;
                if ([@[ @"重新尝试", @"重试", @"继续生成" ] containsObject:t])
                    h->interrupted = YES;
            }
        }
        return;
    }
    for (id child in readAX(el, @"AXChildren")) {
        if (h->nodes > 3600 || CACurrentMediaTime() > h->deadline)
            break;
        controls((__bridge AXUIElementRef)child, depth + 1, h);
    }
}
@implementation TaskMonitor
- (int)statusAtIndex:(int)i {
    return (waiting[i] || prior[i] ? 2 : 0) | (done[i] ? 1 : 0);
}
- (void)clear:(int)index {
    for (int i = 0; i < 3; i++)
        if (index == i || index < 0)
            done[i] = NO;
}
- (void)compare:(NSDictionary *)rows index:(int)i {
    if (!rows)
        return;
    BOOL pending = NO;
    for (NSString *key in rows) {
        NSArray *row = rows[key], *prev = old[i][key];
        NSString *phase = row[0];
        if ([@[
                @"waiting_for_approval", @"awaiting_approval", @"pending_approval",
                @"waiting_for_confirmation", @"waiting_for_permission", @"waitingForApproval",
                @"requires_action"
            ] containsObject:phase])
            pending = YES;
        if (!old[i] || ![phase isEqual:@"completed"])
            continue;
        double ended = [row[1] doubleValue] / (i ? 1000. : 1.);
        BOOL transition =
            prev && [@[ @"working", @"running", @"inProgress", @"waiting_for_approval" ]
                        containsObject:prev[0]];
        if (transition || ((!prev || ![prev[1] isEqual:row[1]]) && ended >= began[i] - 1 &&
                           ended >= NSDate.date.timeIntervalSince1970 - 12))
            done[i] = YES;
    }
    old[i] = rows;
    prior[i] = pending;
}
- (void)observe:(Hints)h index:(int)i {
    if (!h.nodes)
        return;
    BOOL request = h.waiting || (h.approve && h.deny) ||
                   (i == 2 && h.cancel && h.accept && (h.dialog || h.list || h.web));
    if (request) {
        waiting[i] = YES;
        quiet[i] = 0;
    } else if ((h.web || h.nodes > 15) && ++quiet[i] >= 2)
        waiting[i] = NO;
    if (i != 2)
        return;
    if (!h.web && !h.list)
        return;
    // Doubao removes the last reply toolbar on submit and restores it on finish.
    // Only inspect affordances after the final user bubble, not historical replies.
    BOOL end = h.read > 0 || h.suggestions > 0 || h.finished > 0;
    double now = CACurrentMediaTime();
    if (now - dbLast > 90 || h.interrupted || h.bubbles < dbCount) {
        dbReady = NO;
        dbArmed = NO;
        dbPendingSamples = 0;
    }
    dbLast = now;
    if (h.running || (request && !end))
        dbArmed = YES;
    if (!end && h.list && h.bubbles > 0) {
        if (dbReady && (h.bubbles > dbCount || (dbHadEnd && h.bubbles == dbCount)))
            dbPendingSamples = 1;
        else
            dbPendingSamples++;
        if ((dbReady && h.bubbles > dbCount) || (dbPendingSamples >= 2 && h.answerNodes > dbLength))
            dbArmed = YES;
    }
    if (end && !request && !h.running) {
        if (dbArmed && !h.interrupted && !done[i]) {
            done[i] = YES;
        }
        dbArmed = NO;
        dbPendingSamples = 0;
    }
    dbReady = YES;
    dbHadEnd = end;
    dbCount = h.bubbles;
    dbLength = h.answerNodes;
}
- (NSArray *)scan:(NSArray *)enabled {
    NSMutableArray *out = [NSMutableArray array];
    for (int i = 0; i < 3; i++) {
        NSRunningApplication *app =
            [enabled[i] boolValue]
                ? [NSRunningApplication runningApplicationsWithBundleIdentifier:appIDs()[i]]
                      .firstObject
                : nil;
        if (!app || pid[i] != app.processIdentifier) {
            pid[i] = app.processIdentifier;
            began[i] = NSDate.date.timeIntervalSince1970;
            windows[i] = nil;
            if (i < 2)
                old[i] = nil;
            else {
                dbReady = NO;
                dbArmed = NO;
                dbPendingSamples = 0;
                dbCount = 0;
            }
            prior[i] = quiet[i] = 0;
            waiting[i] = done[i] = NO;
        }
        if (app) {
            if (i < 2)
                [self compare:taskRows(i) index:i];
            if (AXIsProcessTrusted()) {
                AXUIElementRef ax = AXUIElementCreateApplication(pid[i]);
                AXUIElementSetMessagingTimeout(ax, 0.10);
                id w = readAX(ax, @"AXFocusedWindow");
                NSArray *all = (i == 2 || !w) ? readAX(ax, @"AXWindows") : nil;
                if (!w)
                    w = all.firstObject;
                CFRelease(ax);
                // A separate system permission sheet must not replace the conversation window.
                BOOL modalRequest = NO;
                if (i == 2)
                    for (id candidate in all) {
                        AXUIElementRef pane = (__bridge AXUIElementRef)candidate;
                        NSString *sub = readAX(pane, @"AXSubrole");
                        if (![sub isEqual:@"AXDialog"] && ![sub isEqual:@"AXSystemDialog"] &&
                            ![readAX(pane, @"AXRole") isEqual:@"AXSheet"] &&
                            ![readAX(pane, @"AXModal") boolValue])
                            continue;
                        Hints dialog = {
                            .doubao = YES, .dialog = YES, .deadline = CACurrentMediaTime() + 0.18};
                        controls(pane, 0, &dialog);
                        if (dialog.waiting || (dialog.approve && dialog.deny) ||
                            (dialog.accept && dialog.cancel))
                            modalRequest = YES;
                        if ([candidate isEqual:w])
                            w = nil;
                    }
                if (modalRequest) {
                    waiting[i] = YES;
                    quiet[i] = 0;
                }
                if (w && ![windows[i] isEqual:w]) {
                    if (i == 2 && windows[i]) {
                        dbReady = NO;
                        dbArmed = NO;
                        dbCount = 0;
                        dbPendingSamples = 0;
                        waiting[2] = NO;
                    }
                    windows[i] = w;
                }
                if (windows[i]) {
                    Hints h = {.doubao = i == 2,
                               .deadline = CACurrentMediaTime() + (i == 2 ? 0.9 : 0.32)};
                    controls((__bridge AXUIElementRef)windows[i], 0, &h);
                    if (modalRequest)
                        h.waiting++;
                    if (h.nodes < 3600 && CACurrentMediaTime() < h.deadline) {

                        [self observe:h index:i];
                    }
                }
            }
        }
        [out addObject:@([self statusAtIndex:i])];
    }
    return out;
}
@end
