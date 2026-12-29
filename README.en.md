# SmartTouchBar

[简体中文](README.md) · [Download](https://github.com/hanbaobao511/SmartTouchBar/releases/latest) · [Build](#build-from-source) · [Privacy](PRIVACY.md) · [Contribute](CONTRIBUTING.md)

A menu bar app for MacBook Pro with Touch Bar. Keep a clock on the left, follow QQ Music or NetEase Cloud Music lyrics, tap headlines to open articles and jump back to AI tasks.

![Native Touch Bar view with sample data](Docs/images/v002/view15.png)

[All 15 layouts](README.md#功能截图) · [Menu screenshots](README.md#菜单与设置)

> **[SmartTouchBar v0.03](https://github.com/hanbaobao511/SmartTouchBar/releases/tag/v0.03)** · Apple silicon and Intel · macOS 14+ · MIT. The app uses private macOS Touch Bar APIs. A macOS or third-party app update can break an integration. The screenshot shows the native view with sample data.

## New in v0.03

Build 7 adds six preset news sources, automatic player selection and experimental NetEase lyrics. The universal app is built for arm64 and x86_64 on macOS 14+ with a physical Touch Bar. Intel startup has been tested using Rosetta only.

### Lyrics setup

Grant SmartTouchBar Screen Recording and Accessibility access. Play a song, then choose **Music Lyrics → Enable lyrics**. Neither player needs desktop lyrics.

- **QQ Music** — Keep the main window open. The playback strip and song details support karaoke highlighting, even behind other windows.
- **NetEase Cloud Music** — Click the album cover at the bottom left and keep the scrolling lyrics visible. Sync follows the active line and shows the upper original line for bilingual tracks. Tested with 3.1.8. Fully covered, minimized or off-Space windows may stop updating.

Choose **Music Lyrics → Music Player** to select a player manually. **Automatic** follows the playing app and keeps the current source if both are playing. Tap the lyric to pause sync without stopping playback.

## Adaptive layout

The clock, lyrics and news support sizes down to 14 points. Short lyrics stay centered. Long lines scroll left at the selected size while karaoke highlighting continues.

![Clock, lyrics and headlines](Docs/images/v002/view7.png)

With smart sync on, pausing music gives the headline more room.

![Clock and headlines while playback is paused](Docs/images/v002/view5.png)

### Live News

Choose Live News → Add Source or Edit Source. In v0.03, select Ifeng News, AI News, NetEase News, Baidu News, Baidu Trending or Tencent News, or enter a custom HTTPS URL. Preview the headlines before saving. One source is active at a time. Baidu Trending links open search results. Dynamic pages may fail. The default rotation shows 20 headlines for at least eight seconds each and refreshes every ten minutes. Tap a headline to open it in your browser. Long headlines scroll left before the next item slides up. Open **All Headlines** to revisit a story. Read headlines dim and can be hidden. Auto width gives news the space left by the clock, lyrics and alerts. Alerts collapse to icons before headlines are hidden. Remove the source to clear cached headlines and read history.

| Setting | Default | Choices |
| --- | --- | --- |
| Refresh interval | 10 minutes | 5, 10, 15, 30 or 60 minutes |
| Minimum display time | 8 seconds | 3, 5, 8, 10, 15 or 30 seconds |
| Headline limit | 20 | 5, 10, 20, 30 or 50 |
| Width with lyrics | Automatic | Automatic, 25%, 30%, 40% or 50%, subject to available space |

Previewing or refreshing a source contacts the selected site directly. Failed refreshes keep the previous headlines. Automatic requests pause during sleep and while the system Touch Bar is restored.

## Get started

1. Use a MacBook Pro with a physical Touch Bar. The download targets **Apple silicon and Intel**, macOS 14 or later. Development hardware was an M1 MacBook Pro running macOS 26.6.2. Older macOS versions have not been tested.
2. [Download the DMG](https://github.com/hanbaobao511/SmartTouchBar/releases/download/v0.03/SmartTouchBar-v0.03-universal.dmg), quit the previous version and open the disk image. Drag SmartTouchBar to Applications, eject the image and launch from Applications. The ZIP contains the same app. Both use an ad hoc signature and are **not notarized**. If blocked, review the source and build locally. Keep system security protections enabled.
3. Quit other global Touch Bar managers before launching. Click the three-panel icon in the menu bar. Only the clock is enabled initially. Use **Restore system Touch Bar** to switch back at any time.

![Drag SmartTouchBar into Applications](Docs/images/install-dmg.png)

To verify the DMG, save its [checksum file](https://github.com/hanbaobao511/SmartTouchBar/releases/download/v0.03/SmartTouchBar-v0.03-universal.dmg.sha256) alongside it and run `shasum -a 256 -c SmartTouchBar-v0.03-universal.dmg.sha256` in that folder.

## Choose your modules

| Module | What it does | Setup |
| --- | --- | --- |
| Date & Time | Pin a clock to the left. Choose date, weekday, seconds, size and color. | No special permissions. |
| Music Lyrics | Short lines stay centered and long lines scroll left. | [Set up QQ Music or NetEase Cloud Music](#lyrics-setup). |
| Live News | Headlines rotate upward. Tap to open the current article. | Preview a public HTTPS list and enable it. No screen access needed. |
| AI Task Monitor | Amber means approval may be needed. Green indicates completion. Tap an alert to switch to the app. | Enable monitoring and select Codex, WorkBuddy or Doubao. Accessibility lets the app inspect controls and dialogs. |

When playback stops, the lyric area becomes available to the other modules. Tap a lyric to pause sync. **About SmartTouchBar** links to macOS permission settings. After an upgrade, you may need to remove the old permission entries, add the app from Applications again and relaunch.

Task alerts are experimental. Codex and WorkBuddy use local status records. Doubao relies on accessible UI changes. Alerts can be missed or duplicated, particularly for short tasks, hidden windows, non-Chinese controls and app updates. Always confirm approvals in the original app. SmartTouchBar cannot approve a task.

## Build from source

The commands below build the v0.03 release from its tag.

Install Apple's Command Line Tools and use a recent macOS SDK (14 or later). No package manager is needed.

```sh
git clone https://github.com/hanbaobao511/SmartTouchBar.git
cd SmartTouchBar
git checkout v0.03
Scripts/package.sh
open build/SmartTouchBar.app
```

The package script tests state transitions, builds and ad hoc signs for both architectures, then writes a ZIP and SHA-256 manifest under `dist/`. To verify a download, put both release ZIPs and the manifest in the same folder, then run `shasum -a 256 -c SHA256SUMS.txt` there. A rebuild may require fresh permission grants.

The optional DMG scripts were added to `main` after the v0.03 tag. On that branch, run `Scripts/package.sh`, install `dmgbuild==2.0.0` in a Python virtual environment and run `Scripts/dmg.sh`.

## Project

[Architecture and tests](Docs/development.md) · [Release history](CHANGELOG.md) · [Report a bug](https://github.com/hanbaobao511/SmartTouchBar/issues/new/choose) · [Security](SECURITY.md)

Created by John. [MIT license](LICENSE). Independent project, unaffiliated with Apple, OpenAI, Tencent or ByteDance.
