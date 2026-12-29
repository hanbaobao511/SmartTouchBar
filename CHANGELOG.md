# 更新日志 / Changelog

## v0.03 · Build 7

- 实时资讯支持六个预设来源，下拉选择后自动填入网址，也可直接手动输入。
- 新增音乐播放器选择、自动切换和实验性网易云音乐详情页歌词支持。
- 通用包同时包含 arm64 和 x86_64，最低系统版本保持 macOS 14。
- 已实测网易云音乐 3.1.8 详情页，Intel 真机仍待验证。

## v0.0.2

- 新增「实时资讯」，支持列表页预览、定时刷新、自动轮播和轻点打开原文。
- 主菜单调整为「日期与时间」「歌词同步」「实时资讯」「AI任务监控」。
- 日期与时间靠左，资讯自动利用空余宽度，空间不足时精简 AI 提醒。
- 短歌词居中，长歌词保持字号向左滚动。时钟、歌词和资讯均支持 14 点。
- 新增资讯解析和自适应布局测试，覆盖 5,760 组布局。

## v0.0.1

从本版开始使用三段式版本号。v0.0.1 接续 v0.01，应用构建号从 1 增至 2。

- 自动选择 QQ 音乐播放栏或详情页的当前歌词，保留原生逐字高亮。取消菜单栏歌词采集和桌面歌词控制。
- 新增「跟随时钟字号」。画面冻结或无有效高亮超过 5 秒时，可回退到歌曲信息。
- 隐藏、最小化或切换空间可能导致歌词停止更新，详情页在全屏场景下尤其容易受影响。

The player strip and song details now supply karaoke lyrics. Lyrics can match the clock size. Stale frames can fall back to track metadata after five seconds.

## v0.01

首个公开版本。集成可自定义时钟、QQ 音乐歌词同步和实验性 AI 任务提醒。首启仅显示时钟。公开版使用独立应用标识，测试版设置不会自动导入。

[功能截图与安装指南](README.md)

First public release by John. The public version sequence starts at v0.01. Private prototype versions used a different bundle identifier.

- Custom clock with day, date and optional seconds.
- QQ Music karaoke capture, stable line sizing and track information after a five-second gap.
- Experimental Codex, WorkBuddy and Doubao alerts with approval priority.
- English and Simplified Chinese menus. Lyrics, task monitoring and login startup are opt-in.
- Build and packaging scripts, synthetic regression tests and macOS CI.
