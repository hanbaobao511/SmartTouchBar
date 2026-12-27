# Developer notes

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
