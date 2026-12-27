# SmartTouchBar

[English](README.md) · [下载应用](https://github.com/hanbaobao511/smarttouchbar/releases/latest) · [隐私说明](PRIVACY.md) · [参与开发](CONTRIBUTING.md)

为配备 Touch Bar 的 MacBook Pro 设计。日期与时间固定在左侧，QQ 音乐歌词在中间自适应显示，AI 任务提醒靠右排列。

![中英文布局示意，使用示例文字](Docs/preview.svg)

**v0.01 是首个公开实验版。** 全局触控栏依赖 macOS 非公开接口，系统和第三方应用升级可能影响功能。上图为布局示意。

## 安装与首次使用

1. 需要带实体 Touch Bar 的 MacBook Pro。预编译包面向 Apple 芯片，最低部署版本为 macOS 14。开发环境为 M1 MacBook Pro、macOS 26.6.2，旧版系统尚未实测。
2. 在 [Releases](https://github.com/hanbaobao511/smarttouchbar/releases) 下载 ZIP，解压后移到「应用程序」。应用采用本地临时签名，未经 Apple 公证。如果系统阻止打开，建议审阅源码并在本机编译，保持系统安全保护开启。
3. 先退出其他接管触控栏的工具。打开 SmartTouchBar，点击菜单栏的三格图标。首次启动只显示时钟，可以随时选择「恢复系统触控栏」。

| 模块 | 设置与使用 |
| --- | --- |
| 日期与时间 | 可选星期、秒数、日期格式、字号与颜色，无需额外权限。 |
| 音乐歌词同步 | 开启同步并允许录屏，在 QQ 音乐中打开横向桌面歌词或菜单栏歌词。辅助功能用于读取播放控件和全屏时自动开关桌面歌词。轻点歌词可暂停同步。 |
| AI任务状态监控 | 按需勾选 Codex、WorkBuddy、豆包。黄色表示可能需要确认，绿色表示任务已完成。点击提醒可切换至应用。辅助功能用于识别控件和确认弹窗。 |

歌词按可用宽度缩放，同一句在逐字高亮时保持稳定。连续超过 5 秒未检测到歌词时，可显示歌名和歌手。开启智能同步后，音乐暂停时会隐藏歌词，保留时钟与提醒。

「关于 SmartTouchBar」可查看权限状态。按系统提示重新打开应用。首次公开版使用独立应用标识，旧测试版的设置和权限不会自动迁移，请先关闭旧版的开机启动。

**提醒准确性**　Codex 和 WorkBuddy 依赖本机任务状态记录。豆包通过辅助功能控件变化判断。快速任务、隐藏窗口、切换会话或应用更新可能引起漏报或误报，待确认提醒还需更多真实场景验证。请在原应用核对任务，SmartTouchBar 不会自动批准操作。

## 从源码构建

需安装 Apple Command Line Tools，使用 macOS 14 或更新的 SDK。

```sh
git clone https://github.com/hanbaobao511/smarttouchbar.git
cd smarttouchbar
git checkout v0.01
Scripts/package.sh
open build/SmartTouchBar.app
```

构建脚本会先运行测试，再按本机架构编译应用。压缩包与校验清单位于 `dist/`。将下载的 ZIP 与校验清单放在同一目录，运行 `shasum -a 256 -c SHA256SUMS.txt` 可验证文件。重新编译可能需要再次授权。

[开发说明](Docs/development.md) · [更新日志](CHANGELOG.md) · [反馈问题](https://github.com/hanbaobao511/smarttouchbar/issues/new/choose) · [安全报告](SECURITY.md)

作者 John · [MIT 许可证](LICENSE)。本项目独立开发，与 Apple、OpenAI、腾讯、字节跳动无隶属关系。
