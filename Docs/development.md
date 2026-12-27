# 开发指南

主入口和菜单在 `Sources/App/main.m`，时钟与辅助功能工具在 `Sources/Shared.m`。触控栏布局、音乐同步和任务提醒分别位于 `Sources/TouchBar`、`Sources/Music`、`Sources/AI`。监控在串行后台队列执行，界面只在主线程更新。首次采样建立基准，打开应用不算任务完成。

运行 `Scripts/test.sh` 测试状态变化，运行 `Scripts/build.sh` 编译，运行 `Scripts/package.sh` 完成测试、编译和打包。输出位于 build 和 dist。

## 真机检查

- 退出其他触控栏工具。确认首次启动无需授权即可显示时钟，可以切回系统触控栏。
- 切换日期格式和秒数，检查长歌词与三条提醒同时显示时有无重叠。
- 验证 QQ 音乐播放、暂停、全屏、超过五秒无歌词、休眠与唤醒。逐字高亮时同一句的字号应稳定。
- 对每个 AI 应用分别验证确认、完成和清除，重新打开历史会话不应触发完成提醒。使用非敏感任务。
- 删除测试应用前关闭开机自动启动。托管 CI 仅执行无需实体触控栏的检查。

## 发布流程

更新 VERSION、CFBundleVersion 和更新日志，通过评审后合并。手动工作流从 main 创建发布草稿，发布前核对提交、附件与签名。不要提交密钥或个人凭据。

## Developer notes

| Location | Responsibility |
| --- | --- |
| Sources/App/main.m | App delegate, menus, permission prompts, login and synchronization timers |
| Sources/Shared.m | Clock formatting, preference keys and accessibility helpers |
| Sources/TouchBar/Board.m | Left clock, right alerts and proportional lyric layout |
| Sources/Music/QQMusic.m | Playback signals, metadata, pixel trimming and gap timing |
| Sources/AI/TaskMonitor.m | Provider polling, UI observation and task transitions |
| Resources | App metadata and English / Simplified Chinese strings |
| Tests/StateTests.m | Synthetic transitions and the five-second threshold |

Run `Scripts/test.sh` for state tests or `Scripts/build.sh` to build without launching. All generated files go to build or dist. The status monitor runs on a serial background queue. View updates run on the main thread. First samples establish a baseline. The UI prioritizes waiting over completed. Do not treat application launch as task completion.

## Hardware checks

- Quit other Touch Bar managers. Launch a fresh build. Confirm the clock works without granting permissions and the native strip can be restored.
- Switch date formats and seconds. Check that a long line fits between the clock and three simulated alerts.
- Enable lyrics with QQ Music. Verify play, pause, full screen, the five-second gap, sleep and wake. Check that the same line stays stable during highlighting.
- Check each AI provider with a non-sensitive task. Reopening an old conversation should not notify. Verify approval, completion and clearing separately.
- Turn off login startup before deleting a test build. Do not run hardware-dependent checks on hosted CI.

## Release process

Update VERSION, increment CFBundleVersion and describe the changes in CHANGELOG.md. Merge through a reviewed PR. The manual workflow creates a draft from main. Check its commit, assets and signing status before publishing. Never add signing keys or personal credentials to the tree.
