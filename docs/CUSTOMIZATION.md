# 本仓库相对上游 Fuwari 的改动台账

> 站点整体架构、构建与部署链路见 [`ARCHITECTURE.md`](./ARCHITECTURE.md)。

本仓库是 [Fuwari](https://github.com/saicaca/fuwari) 的二次开发，目标是「参考站的视觉效果 + 我们自己的内容」。
分支约定：

- `main` — 上游纯净副本，只用来对齐上游，不放任何定制。
- `dev` — 我们的定制分支，长期开发在这里。

同步上游：`git fetch upstream && git checkout main && git merge --ff-only upstream/main`，
再 `git checkout dev && git merge main`，冲突逐处解决（不要 `--ours/--theirs` 批量处理）。

## 每处差异（dev 相对 main）

| 类型 | 路径 | 说明 |
| --- | --- | --- |
| 本地配置 | `src/config.ts` | 站点名/副标题/语言/hue 345/横幅/导航/资料卡/许可证 |
| 纯新增 | `src/config.custom.ts` | 上游没有的开关：右栅、统计起点、分类胶囊。升级时不受影响 |
| 纯新增 | `src/components/custom/SiteStats.astro` | 站点统计（文章/分类/标签/总字数/运行时长/最后活动），构建期算好 |
| 纯新增 | `src/components/custom/SideCalendar.astro` | 侧边日历，自定义元素，按月翻页，有文章的日期可点 |
| 纯新增 | `src/components/custom/CategoryPills.astro` | 首页列表上方的分类筛选胶囊，跳归档页筛选 |
| 纯新增 | `src/components/custom/RightSidebar.astro` | 右栅容器：统计 + 目录（有标题时）+ 日历（无目录时） |
| 纯新增 | `src/pages/tags/index.astro`、`src/pages/categories/index.astro` | 上游没有标签/分类索引页，导航需要 |
| 加性改动 | `src/layouts/MainGridLayout.astro` | ① 三栅网格（左 17.5rem / 中自适应 / 右 19rem）② banner 上的 Hero 标题与署名徽章 ③ 图片下沿过渡 ④ 右栅挂载；上游的悬浮 TOC 在右栅开启时关闭 |
| 加性改动 | `src/layouts/Layout.astro` | 放开「文章封面作为 banner」（上游有 TODO 强制回退到站点 banner） |
| 加性改动 | `src/pages/[...page].astro` | 首页插入分类胶囊（仅第一页） |
| 加性改动 | `src/pages/posts/[...slug].astro` | 向布局传 `heroMeta`（发布日期 · 字数 · 阅读时长） |
| 加性改动 | `src/components/widget/SideBar.astro` | 右栅开启时左栅只留资料卡，分类/标签移到导航页，与参考站一致 |
| 加性改动 | `src/constants/constants.ts` | `PAGE_WIDTH` 75 → 100rem，三栏需要更宽 |
| 加性改动 | `astro.config.mjs` | `site` 由 `SITE_URL` 环境变量注入，仓库里不写真实域名/IP |
| 部署 | `deploy-cf.sh` | **主用**：Cloudflare Pages 直传（构建 + wrangler 上传）。token 读 `~/.cf-pages-token` 或环境变量，仓库里不存 |
| 部署 | `deploy.sh`、`deploy/nginx-site.conf`、`.deploy.env.example` | 备用：rsync 到自建 nginx。机器相关配置走 `.deploy.env`（gitignore，不入库） |

## 部署架构（为什么是 Cloudflare）

站点原先在一台大陆腾讯云上，用 nginx 托管。但未备案域名在大陆机房会被拦：HTTP 直接返回「备案」页，443 上带该 SNI 的 TLS 被 RST，Let's Encrypt 的 HTTP-01/TLS-ALPN 验证都过不了。

现在的主发布路径是 **Cloudflare Pages**：

- 域名 `<SITE_DOMAIN>` 的 NS 在 Cloudflare（`dpdns.org` 在公共后缀列表里，所以子域可独立托管）
- 静态文件直传 Pages，Cloudflare 自动签证书、自动 HTTPS、http 301 跳 https
- 发布：`./deploy-cf.sh`（一个 token + 一条命令，不依赖 Git 远端）
- 腾讯云那台作为备用/构建机，`./deploy.sh` 仍可用


## 内容

- 文章在 `src/content/posts/<slug>/index.md`，frontmatter 用 Fuwari 的格式（`title/published/description/tags/category/draft/image`）。
- 图片占位在 `src/assets/images/`：`banner.png`（首页与文章页横幅）、`avatar.png`（资料卡头像），换成实际插画即可，尺寸建议横幅 ≥ 2400×1350。

## 已知未做

- 评论、友链、留言板、相册、番组等参考站的额外页面。
- 参考站的悬浮快捷按钮。
