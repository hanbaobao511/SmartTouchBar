# 参与维护 / Contributing

欢迎提交兼容性测试、翻译、缺陷报告和代码。请先查找已有 Issue，基于 main 分支开发，运行 `Scripts/package.sh`，在 PR 中说明改动、测试范围和限制。新增适配器请说明本机信号来源与关闭方式。测试请使用模拟数据，避免上传私人对话、数据库、密钥、个人路径及未脱敏的截图。贡献内容需能按本项目的 MIT 许可证发布。

新增界面文字请同步更新中英文资源。修改状态判断时请补充回归测试，并尽可能完成[真机检查](Docs/development.md)。

## English

Bug reports, translations, hardware compatibility results and code changes are welcome. English and Chinese are both welcome.

1. Search existing issues before opening a new one. For a new provider, explain which local signals are available and how users can disable it.
2. Fork the repository. Create a branch from `main` and keep changes focused.
3. Run `Scripts/package.sh`. Add a regression test for changes in state detection. If possible, run the [hardware checks](Docs/development.md).
4. Open a pull request with the expected behavior, what you tested and any limitations. New text belongs in both localization tables.

Use synthetic test inputs. Never attach real conversations, music artwork, database copies, access tokens, private paths or unredacted screenshots. Submit only work you can license under the repository's MIT license.
