# Icon Kiln

把 PNG 按比例缩放成方形图标。打开网页、选择 PNG 和输出尺寸，点击「上传并缩放」。棋盘格表示透明区域。预览确认后可以下载 PNG，或立即删除服务端成品。

## 在线访问与部署

在 [GitHub Deployments](https://github.com/BlankC6874/icon-kiln/deployments/production) 中打开最近一次成功发布的 **View deployment**。首次发布完成后，这个入口指向 Render 上同源提供网页和 API 的固定 HTTPS 网址。免费实例空闲后会休眠，首次打开可能需要等待唤醒，进程回收也会清空临时成品。

维护者首次配置：

1. 使用 [Render 免费实例配置](https://render.com/deploy?repo=https://github.com/BlankC6874/icon-kiln)，从 main 应用仓库的 [Blueprint](render.yaml)，确认只有一个 Free Web Service。运行预算为每月 0 美元，使用免费配额。已绑定付费方式的工作区应先核对流量和构建分钟超额计费设置。[Render 免费额度](https://render.com/docs/free)
2. 在仓库 Actions **Variables** 设置 `RENDER_URL` 为服务的实际 HTTPS 地址。在 **Environments → production → Environment secrets** 保存 `RENDER_DEPLOY_HOOK_URL`，值来自该服务的 Settings → Deploy Hook。production 的分支规则只允许 main。
3. 在 Actions 的 **Render deployment** 工作流选择 main 并运行。以后合并到 main 后会自动执行。[发布工作流](.github/workflows/render.yml)先在 Linux 上构建容器并完成网页验收，再按提交 SHA 触发 Render 部署。服务的 `/api/health` 返回匹配的 revision 且公网浏览器上传、下载、解码与删除成功后，GitHub 才记录成功。
4. 回滚时在 Render 的 Events 选择上次成功版本并执行 Rollback，核对 `/api/health` 的 revision。若要使 main 和回滚后的版本持续一致，通过 PR 撤回引入问题的变更，并检查新的 GitHub deployment。

容器默认监听 `0.0.0.0:10000`。生产配置仍使用 M0 的内存会话和并发上限。PR 容器验收将内存限制为 512 MiB、CPU 限制为 0.5 核，日志记录单张满幅影像及两张并发样本各自的 CPU 时间和容器累计内存峰值。可用 `ICON_KILN_TEST_URL=https://你的服务地址 npx playwright test` 对自己的实例复跑网页验收。测试会上传合成 PNG 并删除成品。

## 从干净检出启动

在仓库根目录使用 Node.js 22.18 或更高版本和 npm。

```sh
npm ci
npm run build
npm start
```

打开 [本地制作页](http://127.0.0.1:3000)。Node 同时提供构建后的 React 页面和同源 API。使用者只需浏览器。开发时也可运行 `npm run dev`，它先构建页面，再监听服务端源码变化。修改前端后重新运行 `npm run build` 并刷新页面。

## M0 行为

- 可选边长为 64、128、256、512、1024 像素。Sharp 在服务端等比缩放、居中，用透明像素补足方形。预览和附件下载读取同一个 PNG 缓冲区。
- 上传上限为 8 MiB 和 1600 万像素。服务端检查 PNG 文件签名并解码，最多同时接收或处理两张图。最多保留 32 个处理中的请求和有效结果，容量已满时返回 429。
- M0 在单个进程内存中处理文件。原始输入仅在请求中使用，成品默认保留 3600 秒。读取、下载、删除均检查随机资源标识和浏览器的 HttpOnly 所有者 Cookie。刷新当前标签页可继续访问，删除、到期或重启服务后原链接失效。
- `HOST`、`PORT`、`FILE_TTL_SECONDS` 可覆盖默认监听地址、端口和保留时间。有效期限可设为 1 至 86400 秒，上传前从服务配置展示。

## 复现浏览器验收

安装项目依赖后执行以下命令。测试自行构建页面并在本地 4173 端口启动独立的服务，结束时关闭。

```sh
npx playwright install chromium
npm test
```

Linux 环境若缺少浏览器系统库，可使用 `npx playwright install --with-deps chromium`。已安装 Google Chrome 的 macOS 或 Linux 机器也可直接执行 `PLAYWRIGHT_CHANNEL=chrome npm test`。

测试生成一张 256 × 128 的原创 RGBA 色块图，经网页上传，选择 128 像素并点击下载。保存的文件位于 `test-results/` 下对应测试的 `icon-128.png`。测试使用 pngjs 独立解码并断言：

| 检查 | 预期 |
| --- | --- |
| 下载和预览 | PNG 字节完全一致，128 × 128，含 Alpha |
| Alpha 采样（左上角为原点） | (64, 8) 透明留白 0，(8, 64) 原图透明区 0，(64, 64) 半透明区 128，(100, 64) 不透明区 255 |
| 非法输入 | 伪装 PNG 返回 415，截断 PNG 返回 422，页面显示原因和重选提示 |
| 会话隔离 | 第二个浏览器上下文可以读取自己的成品，读取、下载、删除第一个上下文的成品均返回 404 |
| 立即删除 | 页面回到上传入口，带原有效 Cookie 访问旧预览及下载链接均返回 404 |

2026-12-08 在 macOS 27.2.1、Node.js 26.14.0 和本机 Chrome 158 验收通过，浏览器视口为 390 × 844。M0 网页的 Linux 运行环境和 Safari 待验。

## M1 分层图标实验

[Apple 工具链实验与兼容矩阵](experiments/apple-icon/README.md)记录了三组样本的 ZIP 生成、Icon Composer 回读、Xcode 编译、26/27 渲染世代对照，以及仍待验证的系统和外观。
