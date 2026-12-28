# 隐私说明 / Privacy

首启仅显示时钟。应用在本机运行，不包含统计、上传或自动更新服务。录屏与辅助功能是权限范围较大的系统能力，请按需开启。

- 音乐模块枚举窗口，使用 ScreenCaptureKit 读取 QQ 音乐主窗口。普通页申请播放栏区域，详情页在内存中从窗口画面裁出当前行。只保留处理后的歌词行和轮廓，不写入截图，不上传内容。歌名、歌手来自播放控件或最近播放记录。应用检查音频输出活动，不录制音频。
- AI 模块只读查询 Codex 和 WorkBuddy 的任务标识、状态与时间，通过辅助功能检查窗口、控件及界面样式标识，不查询对话正文。程序不会点击 AI 审批按钮或切换桌面歌词。任务提醒不写入历史文件。
- 偏好设置保存在本机。开启登录启动后会创建用户级 LaunchAgent。卸载前请先关闭开机启动，再退出应用、移入废纸篓并在系统设置中撤销权限。

## English

SmartTouchBar runs locally. It has no analytics, upload or update service. The clock needs no special permissions. Lyrics, AI monitoring, sounds and login startup are off on first launch.

| Feature | Data used |
| --- | --- |
| Clock | System date, time, locale and time zone. |
| Lyrics | ScreenCaptureKit requests the playback strip or a QQ Music window for in-memory cropping of the active detail line. Only processed lyric strips and outlines are retained. Track and artist can come from QQ Music controls or the latest local history entry. Core Audio checks playback activity. The app does not record audio. |
| Task alerts | Read-only SQLite queries use identifiers, status and timing fields from Codex and WorkBuddy. Accessibility examines controls, window elements and UI class names for task and approval signals. It does not query conversation bodies. |
| Preferences | Local user defaults. Opting into login startup creates a per-user LaunchAgent. |

The OS grants broad access for Screen Recording and Accessibility. Enable only the modules you want. Accessibility checks playback and minimized state. AI controls are inspected without clicking approval buttons. Window matching and UI labels can change. No screenshots or alert history are written by SmartTouchBar.

Disable Open at Login before uninstalling, quit the app and move it to the Trash. Revoke permissions in System Settings → Privacy & Security. Preferences use the domain `io.github.hanbaobao511.SmartTouchBar`.
