# Contributing / 参与贡献

Issues and pull requests are welcome. Because these scripts touch personal application data, please be careful when testing.

欢迎提issue和PR。这些脚本会改动个人应用数据，测试时请格外小心。

- Test on a copy of `~/Library/Application Support/Claude`, with Claude Desktop fully quit. / 在`~/Library/Application Support/Claude`的副本上测试，并彻底退出Claude桌面端。
- Every script must keep making a backup first and printing its rollback command. / 每个脚本都必须保持“先备份、结束时打印回滚命令”。
- Run `shellcheck scripts/*.sh` before opening a pull request. / 提PR前运行`shellcheck scripts/*.sh`。
- If the Claude Desktop folder layout changed, say which app version you saw it on. / 如果发现Claude桌面端目录结构变了，请注明你看到的应用版本。
- Update both `README.md` and `README.zh-CN.md`, and add a line to `CHANGELOG.md`. / 中英两版README一起改，并在`CHANGELOG.md`加一行。
