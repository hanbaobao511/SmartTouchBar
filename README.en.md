# SmartTouchBar

[简体中文](README.md) · [Download](https://github.com/hanbaobao511/smarttouchbar/releases/latest) · [Build](#build-from-source) · [Privacy](PRIVACY.md) · [Contribute](CONTRIBUTING.md)

A menu bar app for MacBook Pro with Touch Bar. Keep a clock on the left, follow QQ Music lyrics in the middle, and see AI task alerts on the right.

![Native Touch Bar view with sample data](Docs/images/bar7.png)

[All seven layouts and menu screenshots](README.md#七种显示组合)

> **v0.0.1 is an experimental release.** The app uses private macOS Touch Bar APIs. A macOS or third-party app update can break an integration. The screenshot shows the native view with sample data.

## Live News (v0.0.2 development build)

Choose Live News → Add Source, preview a public HTTPS list such as [Ifeng AI](https://tech.ifeng.com/ai/), then save and enable. One static UTF-8 HTML source is supported. Dynamic pages may fail. The default rotation shows 20 headlines for at least eight seconds each and refreshes every ten minutes. Tap a headline to open it in your browser. Auto width gives news the space left by the clock, lyrics and alerts. Alerts collapse to icons before headlines are hidden. Remove the source to clear cached headlines and read history.

## Get started

1. Use a MacBook Pro with a physical Touch Bar. The download targets **Apple silicon**, macOS 14 or later. Development hardware was an M1 MacBook Pro running macOS 26.6.2. Older macOS versions have not been tested.
2. Download the ZIP from [Releases](https://github.com/hanbaobao511/smarttouchbar/releases), extract it and move SmartTouchBar to Applications. The ZIP is ad hoc signed and **not notarized**. If macOS blocks it, review the source and build locally. Keep system security protections enabled.
3. Quit other global Touch Bar managers before launching. Click the three-panel icon in the menu bar. Only the clock is enabled initially. Use **Restore system Touch Bar** to switch back at any time.

## Choose your modules

| Module | What it does | Setup |
| --- | --- | --- |
| Date & Time | Pin a clock to the left. Choose date, weekday, seconds, size and color. | No special permissions. |
| Music Lyrics | SmartTouchBar reads karaoke pixels from the QQ Music playback strip or the current line in song details. | Allow Screen Recording. Keep the player window open. Other apps can cover it. Minimized, hidden or off-Space windows may stop updating. No menu or desktop lyrics required. Choose **Match clock size** to align the lyrics with the clock. |
| AI Task Monitor | Amber means approval may be needed. Green indicates completion. Tap an alert to switch to the app. | Enable monitoring and select Codex, WorkBuddy or Doubao. Accessibility lets the app inspect controls and dialogs. |

Smart sync restores the clock and alerts alone when music stops. Tap a lyric to pause sync. **About SmartTouchBar** links to macOS permission settings. Quit and reopen after granting access if prompted.

Task alerts are experimental. Codex and WorkBuddy use local status records. Doubao relies on accessible UI changes. Alerts can be missed or duplicated, particularly for short tasks, hidden windows, non-Chinese controls and app updates. Always confirm approvals in the original app. SmartTouchBar cannot approve a task.

## Build from source

The commands below build `main`. Version v0.0.1 follows v0.01 and starts three-part versioning. To reproduce v0.0.1, run `git checkout v0.0.1` before packaging.

Install Apple's Command Line Tools and use a recent macOS SDK (14 or later). No package manager is needed.

```sh
git clone https://github.com/hanbaobao511/smarttouchbar.git
cd smarttouchbar
Scripts/package.sh
open build/SmartTouchBar.app
```

The package script tests state transitions, builds and ad hoc signs for the host architecture, then writes a ZIP and SHA-256 manifest under `dist/`. To verify a download, put the ZIP and manifest in the same folder, then run `shasum -a 256 -c SHA256SUMS.txt` there. A rebuild may require fresh permission grants.

## Project

[Architecture and tests](Docs/development.md) · [Release history](CHANGELOG.md) · [Report a bug](https://github.com/hanbaobao511/smarttouchbar/issues/new/choose) · [Security](SECURITY.md)

Created by John. [MIT license](LICENSE). Independent project, unaffiliated with Apple, OpenAI, Tencent or ByteDance.
