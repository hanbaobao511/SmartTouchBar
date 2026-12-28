<p align="center"><img src="Docs/images/icon.png" width="96" alt="SmartTouchBar 应用图标"></p>
<h1 align="center">SmartTouchBar</h1>

![SmartTouchBar 在 MacBook Pro 上的整机效果图，展示时钟、歌词、AI 提醒和系统控制栏](Docs/images/macbook-pro.png)

<p align="center"><strong>左边看时间，中间跟着唱，右边看 AI 任务状态。</strong></p>
<p align="center">
  <a href="https://github.com/hanbaobao511/smarttouchbar/releases/latest">下载应用</a>　·　
  <a href="#七种显示组合">功能截图</a>　·　
  <a href="#安装与授权">安装与授权</a>　·　
  <a href="CONTRIBUTING.md">参与维护</a>　·　
  <a href="README.en.md">English</a>
</p>

![三项同时开启，左侧显示日期、星期和时间，中间逐字高亮，右侧 Codex 待确认、豆包已完成](Docs/images/bar7.png)

在配备实体 Touch Bar 的 MacBook Pro 上，切到全屏编辑器也能看到 QQ 音乐歌词。右侧出现琥珀色的「待确认」或绿色的「已完成」时，轻点提醒就能回到对应应用。

> **v0.01 实验版** · Apple 芯片 · macOS 14 及以上 · 简体中文 / English · MIT<br>
> 下图截自 v0.01 的原生触控栏视图和 macOS 菜单。歌词、歌曲和任务状态使用示例数据。点击图片可放大查看。

## 七种显示组合

顶部是三项全开的效果。三个模块可以独立开关，下面是其余六种组合。时钟固定靠左，提醒固定靠右，歌词在剩余空间居中。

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

点击 macOS 菜单栏的三格图标。主菜单的勾选标记表示哪些模块已开启。下图展示三项均启用后的菜单。

| 主菜单 | 日期与时间 | 音乐歌词同步 | AI任务状态监控 |
| :---: | :---: | :---: | :---: |
| ![主菜单](Docs/images/menu0.png) | ![日期与时间子菜单](Docs/images/menu1.png) | ![音乐歌词同步子菜单](Docs/images/menu2.png) | ![AI 任务状态子菜单](Docs/images/menu3.png) |

### 日期与时间

- 日期、星期、时间和秒数可以分别开关。支持 5 种日期格式以及 12 / 24 小时制。
- 字号可选 16、18、20、22、24 点。字体颜色可选白色、浅灰、天蓝、薄荷绿和暖黄。
- 想给歌词多留点空间，可以只保留时间，或把日期改为月 / 日。

### 音乐歌词同步

**长句自动缩小，逐字高亮时字号保持稳定。** 可以跟随 QQ 音乐原色，也可以选白色、薄荷绿、天蓝或暖黄。在「音乐歌词同步 → 歌词大小」中可选「跟随时钟字号」，也可手动选择 18 到 28 点共六档，逐字高亮和淡入淡出可分别开关。

![三条提醒同时出现时，长歌词缩小以适应中间区域](Docs/images/bar11.png)

**连续超过 5 秒没有歌词**，开启「无歌词时显示歌曲信息」且能读取曲目信息时，中间会显示歌名和歌手。短暂换句不会触发切换。

![间奏时中间显示示例歌名晚风来信和歌手晴屿](Docs/images/bar10.png)

- **智能同步**跟随播放状态。暂停音乐时收起歌词，继续播放时恢复。QQ 音乐退出后停止采集，电脑唤醒后重新检测。
- **双来源同步（main 分支）**根据 QQ 音乐窗口自动选择普通页面左下角的播放栏，或播放详情页的当前行。保留原生高亮进度，无需菜单栏歌词和桌面歌词。菜单显示当前来源。上方截图展示的是早期版本。
- **使用建议**：保留 QQ 音乐主窗口，其他应用可以遮挡它。全屏时优先使用普通播放页。跨桌面、最小化、隐藏或更换播放器版本可能导致画面停更。超过 5 秒未检测到有效高亮变化时，可回退到歌曲信息。无逐字高亮或长时间延音也可能触发回退。
- **轻点触控栏上的歌词**可暂停同步，音乐继续播放。选择「音乐歌词同步 → 恢复歌词同步」重新显示。

### AI任务状态监控

可分别开启 Codex、WorkBuddy 和豆包，独立控制等待确认、任务完成和提醒声音。轻点提醒打开原应用，选择「清除已完成提醒」可集中清理完成项。

**图标 + 名称 + 状态**　适合刚开始使用时辨认应用，效果见[顶部截图](#smarttouchbar)。

**图标 + 状态**　同时监控三个应用时，保留状态文字。

![图标和状态文字](Docs/images/bar8.png)

**仅显示图标**　琥珀色边框表示待确认，绿色边框表示已完成。显示空间不足时，应用也会自动采用更紧凑的样式。

![仅图标，边框颜色表示不同状态](Docs/images/bar9.png)

> AI 提醒仍在实验阶段。Codex 和 WorkBuddy 依赖本机任务记录，豆包依赖辅助功能控件变化。快速任务、隐藏窗口、切换会话和应用更新可能导致漏报或误报。请回到原应用核实，SmartTouchBar 不会代你批准操作。

## 安装与授权

1. 在配备 Touch Bar 的 Apple 芯片 MacBook Pro 上[下载 v0.01 应用](https://github.com/hanbaobao511/smarttouchbar/releases/download/v0.01/SmartTouchBar-v0.01-arm64.zip)，解压并移至「应用程序」。开发环境为 M1、macOS 26.6.2，最低部署版本为 macOS 14，旧系统尚未实测。
2. 退出其他接管触控栏的工具，再打开 SmartTouchBar。旧测试版用户请先关闭旧版开机启动。公开版使用独立应用标识，设置和授权需要重新配置。
3. 从「关于 SmartTouchBar」查看权限状态并进入系统设置。按需授权，系统提示时退出并重新打开应用。

| 想使用的功能 | 需要做什么 |
| --- | --- |
| 日期与时间 | 启动即可使用，无需录屏或辅助功能。 |
| QQ 音乐歌词 | 允许录屏，打开 QQ 音乐主窗口播放歌曲，再选择「恢复歌词同步」。辅助功能用于读取播放状态和最小化状态。 |
| AI 任务提醒 | 启用监控并勾选应用。允许辅助功能以识别界面控件和确认弹窗。 |

设置保存在本机。主菜单可开启「开机自动启动」，也可通过「恢复系统触控栏」和「恢复 SmartTouchBar」来回切换。应用不上传歌词截图或任务记录。[查看隐私说明](PRIVACY.md)

**兼容性与签名**　全局触控栏依赖 macOS 非公开接口，系统升级可能影响显示。预编译包采用临时签名，未经 Apple 公证。如果系统阻止打开，建议保持系统安全保护开启，审阅源码后在本机编译。

## 从源码构建

双来源同步与跟随时钟字号已合入 `main`，尚未包含在 v0.01 下载包中。以下命令构建当前开发版。要复现首次发布版，请在打包前运行 `git checkout v0.01`。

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
