<p align="center"><img src="Docs/images/icon.png" width="96" alt="SmartTouchBar 应用图标"></p>
<h1 align="center">SmartTouchBar</h1>

![SmartTouchBar 在 MacBook Pro 上的整机效果图，展示时钟、歌词、AI 提醒和系统控制栏](Docs/images/macbook-pro.png)

<p align="center"><strong>看时间、跟歌词、读资讯，轻点 AI 提醒回到任务。</strong></p>
<p align="center">
  <a href="https://github.com/hanbaobao511/smarttouchbar/releases/latest">下载应用</a>　·　
  <a href="#七种显示组合">功能截图</a>　·　
  <a href="#安装与授权">安装与授权</a>　·　
  <a href="CONTRIBUTING.md">参与维护</a>　·　
  <a href="README.en.md">English</a>
</p>

![v0.0.2 原生视图示例，从左到右为日期与时间、歌词同步、实时资讯和 AI 待确认提醒](Docs/images/live-news.png)

**v0.0.2** · Apple 芯片 MacBook Pro 配备实体 Touch Bar · macOS 14 及以上 · 简体中文 / English · MIT

[下载应用](https://github.com/hanbaobao511/smarttouchbar/releases/download/v0.0.2/SmartTouchBar-v0.0.2-arm64.zip) · [完整源码](https://github.com/hanbaobao511/smarttouchbar/releases/download/v0.0.2/SmartTouchBar-v0.0.2-source.zip) · [校验清单](https://github.com/hanbaobao511/smarttouchbar/releases/download/v0.0.2/SHA256SUMS.txt)

## v0.0.2 新功能

- **轻点资讯看原文。** 在「实时资讯 → 添加资讯源」中粘贴列表网址，预览标题后启用。资讯自动向上轮播，轻点当前标题即可在默认浏览器中打开文章。
- **长歌词保持字号向左滚动。** 短句居中，逐字高亮时保留滚动进度。时钟、歌词和资讯的最小字号均为 14 点。
- **四个模块自动分配空间。** 日期与时间靠左，AI 提醒靠右。歌词暂停后，资讯可以占用腾出的空间。轻点提醒可返回对应应用。

上方为 v0.0.2 原生视图使用示例数据的渲染效果。下方保留早期版本的组合截图，实际布局随可用宽度变化。

## 七种显示组合

![时钟、歌词和 AI 提醒](Docs/images/bar7.png)

时钟、歌词和 AI 提醒可以独立开关，下面是其余六种组合。时钟固定靠左，提醒固定靠右，歌词在剩余空间居中。

**时钟 + 歌词**　后台听歌时，日期和时间不会随歌词长短移动。

![时钟和歌词](Docs/images/bar3.png)

**时钟 + AI 提醒**　暂停播放后，智能同步会收起歌词，保留两侧信息。

![时钟和三个 AI 提醒](Docs/images/bar5.png)

**歌词 + AI 提醒**　关掉时钟，把更多空间留给歌词。

![歌词和 AI 提醒](Docs/images/bar6.png)

**仅时钟**　首次启动只开启这一项，无需授权。

![仅显示日期、星期和时间](Docs/images/bar1.png)

**仅歌词**　整条触控栏用于显示当前这一句。

![仅显示逐字高亮歌词](Docs/images/bar2.png)

**仅 AI 提醒**　有多条提醒时，待确认排在已完成之前。

![Codex 待确认，WorkBuddy 和豆包已完成](Docs/images/bar4.png)

## 菜单与设置

点击 macOS 菜单栏的三格图标。主菜单的勾选标记表示哪些模块已开启。截图为旧版菜单，v0.0.2 新增「实时资讯」，并缩短了歌词和 AI 菜单名称。

| 主菜单 | 日期与时间 | 歌词同步 | AI任务监控 |
| :---: | :---: | :---: | :---: |
| ![主菜单](Docs/images/menu0.png) | ![日期与时间子菜单](Docs/images/menu1.png) | ![歌词同步子菜单](Docs/images/menu2.png) | ![AI 任务状态子菜单](Docs/images/menu3.png) |

### 日期与时间

- 日期、星期、时间和秒数可以分别开关。支持 5 种日期格式以及 12 / 24 小时制。
- 字号可选 14、16、18、20、22、24 点。字体颜色可选白色、浅灰、天蓝、薄荷绿和暖黄。
- 想给歌词多留点空间，可以只保留时间，或把日期改为月 / 日。

### 歌词同步

**短句居中，长句保持字号向左滚动，逐字高亮时不会重新起滚。** 可以跟随 QQ 音乐原色，也可以选白色、薄荷绿、天蓝或暖黄。在「歌词同步 → 歌词大小」中可选「跟随时钟字号」，也可手动选择 14 到 28 点共八档，逐字高亮和淡入淡出可分别开关。

![旧版三条提醒与歌词同屏示例](Docs/images/bar11.png)

**连续超过 5 秒没有歌词**，开启「无歌词时显示歌曲信息」且能读取曲目信息时，中间会显示歌名和歌手。短暂换句不会触发切换。

![间奏时中间显示示例歌名晚风来信和歌手晴屿](Docs/images/bar10.png)

- **智能同步**跟随播放状态。暂停音乐时收起歌词，继续播放时恢复。QQ 音乐退出后停止采集，电脑唤醒后重新检测。
- **双来源同步**根据 QQ 音乐窗口自动选择普通页面左下角的播放栏，或播放详情页的当前行。保留原生高亮进度，无需菜单栏歌词和桌面歌词。菜单显示当前来源。上方截图展示的是早期版本。
- **使用建议**：保留 QQ 音乐主窗口，其他应用可以遮挡它。全屏时优先使用普通播放页。跨桌面、最小化、隐藏或更换播放器版本可能导致画面停更。超过 5 秒未检测到有效高亮变化时，可回退到歌曲信息。无逐字高亮或长时间延音也可能触发回退。
- **轻点触控栏上的歌词**可暂停同步，音乐继续播放。选择「歌词同步 → 恢复歌词同步」重新显示。

### 实时资讯

选择「实时资讯 → 添加资讯源…」，输入公开的 HTTPS 列表页，例如 [凤凰网人工智能](https://tech.ifeng.com/ai/)。点「测试并预览」，检查前五条标题后选择「保存并启用」。默认关闭，一次可配置一个来源。仅解析静态 UTF-8 HTML，动态加载、登录页面或网站改版可能导致标题缺失或误选。

- 每 10 分钟刷新，默认轮播前 20 条。每条至少停留 8 秒，长标题横向滚完后再向上切换。可调整刷新频率、停留时间、数量、宽度、字号和颜色。资讯字号可跟随时钟，也可单独选择 14 到 22 点。
- 轻点标题用默认浏览器打开原文。已读标题变暗，也可隐藏或清除已读记录。自动宽度下，时钟靠左，资讯占满歌词和提醒以外的空间。空间紧张时先精简 AI 提醒，仍放不下时暂时隐藏资讯。
- 刷新失败时保留上次的标题。休眠或切回系统触控栏时暂停自动请求。删除资讯源会清除缓存和已读记录。

### AI任务监控

可分别开启 Codex、WorkBuddy 和豆包，独立控制等待确认、任务完成和提醒声音。轻点提醒打开原应用，选择「清除已完成提醒」可集中清理完成项。

**图标 + 名称 + 状态**　适合刚开始使用时辨认应用，效果见[顶部截图](#smarttouchbar)。

**图标 + 状态**　同时监控三个应用时，保留状态文字。

![图标和状态文字](Docs/images/bar8.png)

**仅显示图标**　琥珀色边框表示待确认，绿色边框表示已完成。显示空间不足时，应用也会自动采用更紧凑的样式。

![仅图标，边框颜色表示不同状态](Docs/images/bar9.png)

> AI 提醒仍在实验阶段。Codex 和 WorkBuddy 依赖本机任务记录，豆包依赖辅助功能控件变化。快速任务、隐藏窗口、切换会话和应用更新可能导致漏报或误报。请回到原应用核实，SmartTouchBar 不会代你批准操作。

## 安装与授权

1. 在配备 Touch Bar 的 Apple 芯片 MacBook Pro 上[下载 v0.0.2 应用](https://github.com/hanbaobao511/smarttouchbar/releases/download/v0.0.2/SmartTouchBar-v0.0.2-arm64.zip)，解压并移至「应用程序」。开发环境为 M1、macOS 26.6.2，最低部署版本为 macOS 14，旧系统尚未实测。
2. 退出其他接管触控栏的工具，再打开 SmartTouchBar。升级时先退出旧版，再用新版替换「应用程序」中的同名应用。
3. 从「关于 SmartTouchBar」查看权限状态并进入系统设置。临时签名变化后，若仍显示未授权，请在对应权限列表中移除旧记录，重新添加「应用程序」里的 SmartTouchBar 并开启，再退出并重新打开应用。

| 想使用的功能 | 需要做什么 |
| --- | --- |
| 日期与时间 | 启动即可使用，无需录屏或辅助功能。 |
| QQ 音乐歌词 | 允许录屏，打开 QQ 音乐主窗口播放歌曲，再选择「恢复歌词同步」。辅助功能用于读取播放状态和最小化状态。 |
| 实时资讯 | 默认关闭。预览和刷新时直接访问所选网站，无需录屏或辅助功能。 |
| AI 任务提醒 | 启用监控并勾选应用。允许辅助功能以识别界面控件和确认弹窗。 |

设置保存在本机。主菜单可开启「开机自动启动」，也可通过「恢复系统触控栏」和「恢复 SmartTouchBar」来回切换。应用不上传歌词截图或任务记录。[查看隐私说明](PRIVACY.md)

**兼容性与签名**　全局触控栏依赖 macOS 非公开接口，系统升级可能影响显示。预编译包采用临时签名，未经 Apple 公证。如果系统阻止打开，建议保持系统安全保护开启，审阅源码后在本机编译。

## 从源码构建

以下命令构建当前分支。要复现 v0.0.2，请在打包前运行 `git checkout v0.0.2`。

需安装 Apple Command Line Tools，使用 macOS 14 或更新的 SDK。

```sh
git clone https://github.com/hanbaobao511/smarttouchbar.git
cd smarttouchbar
Scripts/package.sh
open build/SmartTouchBar.app
```

构建脚本会先运行测试，再按本机架构编译应用。压缩包与校验清单位于 `dist/`。将下载的两个 ZIP 与校验清单放在同一目录，运行 `shasum -a 256 -c SHA256SUMS.txt` 可验证文件。重新编译可能需要再次授权。

[开发说明](Docs/development.md) · [更新日志](CHANGELOG.md) · [反馈问题](https://github.com/hanbaobao511/smarttouchbar/issues/new/choose) · [安全报告](SECURITY.md)

作者 John · [MIT 许可证](LICENSE)。本项目独立开发，与 Apple、OpenAI、腾讯、字节跳动无隶属关系。
