<p align="center"><img src="Docs/images/icon.png" width="96" alt="SmartTouchBar 应用图标"></p>
<h1 align="center">SmartTouchBar</h1>

<p align="center"><a href="Docs/images/macbook-pro.webp"><img src="Docs/images/macbook-pro.webp" width="640" alt="SmartTouchBar 效果图，MacBook Pro 触控栏同时展示日期与时间、逐字高亮歌词、实时资讯和 Codex 待确认提醒"></a></p>

<p align="center"><strong>看时间、跟歌词、读资讯，轻点 AI 提醒回到任务。</strong></p>
<p align="center">
  <a href="https://github.com/hanbaobao511/SmartTouchBar/releases/latest">下载应用</a>　·　
  <a href="#功能截图">功能截图</a>　·　
  <a href="#安装与授权">安装与授权</a>　·　
  <a href="CONTRIBUTING.md">参与维护</a>　·　
  <a href="README.en.md">English</a>
</p>

![四个模块同屏，左侧日期与时间，中间歌词和资讯，右侧 Codex 待确认](Docs/images/v002/view15.png)

**v0.03 · Build 7** · 配备实体 Touch Bar 的 MacBook Pro（Apple 芯片或 Intel） · macOS 14 及以上 · 简体中文 / English · MIT

[下载 DMG](https://github.com/hanbaobao511/SmartTouchBar/releases/download/v0.03/SmartTouchBar-v0.03-universal.dmg) · [DMG 校验文件](https://github.com/hanbaobao511/SmartTouchBar/releases/download/v0.03/SmartTouchBar-v0.03-universal.dmg.sha256) · [下载 ZIP](https://github.com/hanbaobao511/SmartTouchBar/releases/download/v0.03/SmartTouchBar-v0.03-universal.zip) · [完整源码](https://github.com/hanbaobao511/SmartTouchBar/releases/download/v0.03/SmartTouchBar-v0.03-source.zip) · [ZIP 校验清单](https://github.com/hanbaobao511/SmartTouchBar/releases/download/v0.03/SHA256SUMS.txt)

## v0.03 新功能

- **[实时资讯](#实时资讯)**　六个预设来源可下拉选择，也可输入自定义 HTTPS 地址。升级会保留已有资讯源。
- **[歌词同步](#歌词同步)**　可自动切换 QQ 音乐和网易云音乐。网易云音乐详情页按行同步，双语歌词默认显示原文。
- **通用安装包**　DMG 和 ZIP 均包含 Apple 芯片和 Intel 两种架构。Intel 代码已通过 Rosetta 启动和测试，尚未在 Intel 真机上验证。

## 第一次使用

首次打开只显示时钟。点击 macOS 菜单栏的三格图标，按需启用其他模块。下表列出每个模块的入口和触控操作。

| 模块 | 如何开启 | 在 Touch Bar 上 |
| --- | --- | --- |
| [日期与时间](#日期与时间) | 默认开启，可单独隐藏日期、星期或时间 | 固定在左侧，支持显示秒数 |
| [歌词同步](#歌词同步) | 播放歌曲，在「歌词同步」中选择「恢复歌词同步」 | 轻点歌词暂停同步，音乐继续播放 |
| [实时资讯](#实时资讯) | 选择「添加资讯源…」，预览标题后保存 | 轻点标题，用默认浏览器打开原文 |
| [AI任务监控](#ai任务监控) | 启用监控并选择 Codex、WorkBuddy 或豆包 | 轻点提醒回到对应应用，查看待确认或已完成的任务 |

想临时使用系统控件，选择「恢复系统触控栏」。再次选择「恢复 SmartTouchBar」即可切回。

## 功能截图

以下画面由 v0.0.2 的原生触控栏视图渲染，歌词、资讯和任务均为示例数据。四个模块共有 **15 种非空组合**，最上方是四项同屏的效果。

**听歌时 · 时钟 + 歌词 + 资讯**

![时钟、歌词和资讯](Docs/images/v002/view7.png)

**暂停播放后 · 时钟 + 资讯**　智能同步收起歌词，资讯自动获得更多空间。

![时钟与资讯](Docs/images/v002/view5.png)

**任务需要确认时 · 时钟 + 资讯 + AI 提醒**　提醒固定在右侧，轻点即可切回应用。

![时钟、资讯和 AI 提醒](Docs/images/v002/view13.png)

<details>
<summary>展开其余 11 种组合</summary>

**时钟 + 歌词 + AI 提醒**

![时钟 + 歌词 + AI 提醒](Docs/images/v002/view11.png)

**歌词 + 资讯 + AI 提醒**

![歌词 + 资讯 + AI 提醒](Docs/images/v002/view14.png)

**时钟 + 歌词**

![时钟 + 歌词](Docs/images/v002/view3.png)

**歌词 + 资讯**

![歌词 + 资讯](Docs/images/v002/view6.png)

**时钟 + AI 提醒**

![时钟 + AI 提醒](Docs/images/v002/view9.png)

**歌词 + AI 提醒**

![歌词 + AI 提醒](Docs/images/v002/view10.png)

**资讯 + AI 提醒**

![资讯 + AI 提醒](Docs/images/v002/view12.png)

**时钟**

![时钟](Docs/images/v002/view1.png)

**歌词**

![歌词](Docs/images/v002/view2.png)

**资讯**

![资讯](Docs/images/v002/view4.png)

**AI 提醒**

![AI 提醒](Docs/images/v002/view8.png)

</details>

## 菜单与设置

主菜单的勾选标记表示模块已开启。下图为 v0.0.2 的 macOS 菜单，示例中尚未添加资讯源。点击图片可查看大图。

| 主菜单 | 日期与时间 | 歌词同步 |
| :---: | :---: | :---: |
| ![主菜单](Docs/images/v002/menu0.png) | ![日期与时间设置](Docs/images/v002/menu1.png) | ![歌词同步设置](Docs/images/v002/menu2.png) |

| 实时资讯 | AI任务监控 |
| :---: | :---: |
| <img src="Docs/images/v002/menu3.png" width="210" alt="实时资讯菜单"> | <img src="Docs/images/v002/menu4.png" width="192" alt="AI任务监控菜单"> |

### 日期与时间

- 日期、星期、时间和秒数可以分别开关。支持 5 种日期格式以及 12 / 24 小时制。
- 字号可选 14、16、18、20、22、24 点。字体颜色可选白色、浅灰、天蓝、薄荷绿和暖黄。
- 想给歌词多留点空间，可以只保留时间，或把日期改为月 / 日。

### 歌词同步

首次使用请在「系统设置 → 隐私与安全性」中为 SmartTouchBar 开启屏幕录制和辅助功能。播放歌曲后，选择「歌词同步 → 恢复歌词同步」。两款播放器均无需开启桌面歌词。

| 播放器 | 使用方法 |
| --- | --- |
| **QQ 音乐** | 保持主窗口打开，普通页读取左下角播放栏，详情页读取当前行。支持原生逐字高亮，窗口可被其他应用遮挡。 |
| **网易云音乐**（v0.03 实验功能） | 点击左下角专辑封面进入播放详情页，保持右侧滚动歌词可见。按行同步，双语歌词默认显示上方原文。已在 3.1.8 测试。 |

- **切换播放器**　在「歌词同步 → 音乐播放器」选择「自动」或指定应用。自动模式优先选择正在播放的应用，两边同时播放时保持当前来源。
- **暂停与恢复**　轻点 Touch Bar 歌词只暂停同步，音乐继续播放。开启「智能同步」后，暂停音乐会收起歌词，继续播放时自动恢复。
- **显示效果**　短句居中，长句保持字号向左滚动。字号可跟随时钟或单独设为 14–28 点。开启「无歌词时显示歌曲信息」后，缺少有效歌词超过 5 秒且能读取曲目信息时，显示歌名和歌手。

![间奏时显示示例歌名和歌手](Docs/images/v002/view18.png)

**歌词不更新？** 先查看「歌词同步」菜单中的播放器和采集状态。将播放器移回当前桌面，取消隐藏或最小化。网易云音乐详情页被完全遮挡时也可能停更。

### 实时资讯

1. 选择「实时资讯 → 添加资讯源…」或「编辑资讯源」。在 v0.03 的下拉菜单中选择凤凰网资讯、人工智能资讯、网易新闻、百度新闻、百度热搜或腾讯新闻，网址会自动填入。也可选择「自定义网址…」或直接输入其他公开的 HTTPS 列表网址。
2. 点击「测试并预览」，核对前五条标题，再选择「保存并启用」。一次支持一个来源，之后可在同一菜单编辑网址。
3. 标题自动向上轮播。长标题先向左滚动，显示完整后再换条。轻点标题打开原文，百度热搜打开对应搜索结果。错过的标题可在「查看全部资讯」中找到。

| 设置 | 默认值 | 可选范围 |
| --- | --- | --- |
| 刷新频率 | 10 分钟 | 5、10、15、30、60 分钟，也可立即刷新 |
| 最短停留时间 | 8 秒 | 3、5、8、10、15、30 秒 |
| 显示数量 | 20 条 | 5、10、20、30、50 条 |
| 与歌词同屏时的宽度 | 自动 | 自动、25%、30%、40%、50%，受实际可用空间限制 |
| 字体大小 | 跟随时钟字号 | 也可单独选择 14、16、18、20、22 点 |

- **已读管理**　打开过的标题会变暗。可勾选「隐藏已读资讯」，也可清除已读记录。删除资讯源会同时清除本地缓存和已读记录。
- **自动布局**　资讯使用时钟、歌词和提醒之外的空间。空间紧张时会先精简 AI 提醒，仍放不下时暂时隐藏资讯。
- **更新与隐私**　预览和刷新会直接访问所选网站。刷新失败时保留上次的标题，休眠或切回系统触控栏时暂停自动请求。
- **没有识别到标题？** 请检查网址是否指向公开的静态 UTF-8 HTML 列表页。需要登录或由 JavaScript 动态加载的页面可能无法识别。网站改版后可重新预览，确认标题是否正确。

### AI任务监控

可分别开启 Codex、WorkBuddy 和豆包，独立控制等待确认、任务完成和提醒声音。轻点提醒打开原应用，选择「清除已完成提醒」可集中清理完成项。

**图标 + 名称 + 状态**　适合刚开始使用时辨认应用，待确认排在已完成之前。

![三款应用的图标、名称和任务状态](Docs/images/v002/view8.png)

**图标 + 状态**　同时监控三个应用时，保留状态文字。

![图标和状态文字](Docs/images/v002/view16.png)

**仅显示图标**　琥珀色边框表示待确认，绿色边框表示已完成。显示空间不足时，应用也会自动采用更紧凑的样式。

![仅图标，边框颜色表示不同状态](Docs/images/v002/view17.png)

> AI 提醒仍在实验阶段。Codex 和 WorkBuddy 依赖本机任务记录，豆包依赖辅助功能控件变化。快速任务、隐藏窗口、切换会话和应用更新可能导致漏报或误报。请回到原应用核实，SmartTouchBar 不会代你批准操作。

## 安装与授权

适用于配备实体 Touch Bar、运行 macOS 14 或更新版本的 MacBook Pro。DMG 和 ZIP 包含同一款应用，任选一种即可。

<p align="center"><img src="Docs/images/install-dmg.png" width="560" alt="在 Finder 中把 SmartTouchBar 拖到右侧 Applications 文件夹"></p>

1. [下载 DMG](https://github.com/hanbaobao511/SmartTouchBar/releases/download/v0.03/SmartTouchBar-v0.03-universal.dmg)，双击挂载。升级前请先退出旧版。
2. 将 SmartTouchBar 拖到右侧的 Applications 文件夹，复制完成后推出镜像，从「应用程序」启动。使用 ZIP 时，解压后将应用移到同一位置。
3. 从「关于 SmartTouchBar」查看权限状态并进入系统设置。临时签名变化后，若仍显示未授权，请在对应权限列表中移除旧记录，重新添加「应用程序」里的 SmartTouchBar 并开启，再退出并重新打开应用。

| 想使用的功能 | 需要做什么 |
| --- | --- |
| 日期与时间 | 启动即可使用，无需录屏或辅助功能。 |
| 歌词同步 | 屏幕录制用于读取歌词画面，辅助功能用于检测播放状态。详见[播放器设置](#歌词同步)。 |
| 实时资讯 | 默认关闭。预览和刷新时直接访问所选网站，无需录屏或辅助功能。 |
| AI 任务提醒 | 启用监控并勾选应用。允许辅助功能以识别界面控件和确认弹窗。 |

设置保存在本机。主菜单可开启「开机自动启动」，也可通过「恢复系统触控栏」和「恢复 SmartTouchBar」来回切换。应用不上传歌词截图或任务记录。[查看隐私说明](PRIVACY.md)

**兼容性与签名**　全局触控栏依赖 macOS 非公开接口，系统升级可能影响显示。预编译包采用临时签名，未经 Apple 公证。如果系统阻止打开，建议保持系统安全保护开启，审阅源码后在本机编译。

**校验 DMG**　将镜像和 [DMG 校验文件](https://github.com/hanbaobao511/SmartTouchBar/releases/download/v0.03/SmartTouchBar-v0.03-universal.dmg.sha256) 放在同一目录，在该目录运行 `shasum -a 256 -c SmartTouchBar-v0.03-universal.dmg.sha256`。

## 从源码构建

以下命令从 v0.03 正式版标签构建通用应用。

需安装 Apple Command Line Tools，使用 macOS 14 或更新的 SDK。

```sh
git clone https://github.com/hanbaobao511/SmartTouchBar.git
cd SmartTouchBar
git checkout v0.03
Scripts/package.sh
open build/SmartTouchBar.app
```

构建脚本会先运行测试，再编译包含 arm64 和 x86_64 的通用应用。压缩包与校验清单位于 `dist/`。将下载的两个 ZIP 与校验清单放在同一目录，运行 `shasum -a 256 -c SHA256SUMS.txt` 可验证文件。重新编译可能需要再次授权。

可选的 DMG 打包脚本位于 `main` 分支，发布标签 v0.03 之后添加。使用该分支运行 `Scripts/package.sh` 后，在 Python 虚拟环境中安装 `dmgbuild==2.0.0` 并运行 `Scripts/dmg.sh`，输出位于 `dist/`。

[开发说明](Docs/development.md) · [更新日志](CHANGELOG.md) · [反馈问题](https://github.com/hanbaobao511/SmartTouchBar/issues/new/choose) · [安全报告](SECURITY.md)

作者 John · [MIT 许可证](LICENSE)。本项目独立开发，与 Apple、OpenAI、腾讯、字节跳动无隶属关系。
