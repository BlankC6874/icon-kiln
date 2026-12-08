# Icon Kiln 变更日志

## 2026-12-08 · 自动检查 PR 的变更日志

### 工作内容

- [工作流](.github/workflows/changelog.yml)在 PR 更新时运行[格式检查](scripts/check-changelog.mjs)，核对顶部新条目的日期、章节顺序和正文、工作内容中的仓库路径，以及 PR 描述指向该条目的链接。错误定位到 changelog 行号。

### 验证

- 在 macOS 上运行 `node --test scripts/check-changelog.test.mjs`，四组样例通过，覆盖正常条目、错误日期、非顶部新增、空章节、无效文件和指向旧版本的 PR 链接。
- 在 [PR #2 的负例运行](https://github.com/BlankC6874/icon-kiln/actions/runs/48007637465)移除 PR 描述里的条目链接后，GitHub 将合并状态标为 BLOCKED，并在 changelog 第 3 行给出缺少的锚点。

## 2026-12-08 · 发布 PNG 缩放基线并采用里程碑分支

### 工作内容

- [制作页与启动说明](README.md)涵盖上传、预览、下载和删除。自 M1 起，每阶段从最新 main 开新分支，完成后创建 PR，经[合并验收](AGENTS.md#pr-合并验收)后合入 main。

### 验证

- 2026-12-08 的 [M0 浏览器验收](README.md#复现浏览器验收)验证了 128 × 128 下载文件的透明通道、非法文件提示、跨会话隔离及删除后的链接失效。

## 2026-12-08 · 明确贡献者如何记录和验收改动

### 工作内容

- 在[贡献者工作方式](AGENTS.md#贡献者工作方式)中约定文件归属、兼容性检查和文档更新时机，并按改动范围区分验收方式。
- 新增 [changelog 条目要求](AGENTS.md#changelog-条目验收)和 [PR 合并条件](AGENTS.md#pr-合并验收)。作者记录可复跑的结果，审阅者对照最终差异核对交付范围和证据。

### 验证

- 在本机核对两份 Markdown 之间的相对链接和目标章节，并运行 `git diff --check` 检查开发规范的差异。此次只修改开发文档，未运行浏览器测试。
