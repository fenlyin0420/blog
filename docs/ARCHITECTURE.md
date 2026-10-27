# 风凌札记 · 站点架构

本文档描述这个博客的技术架构、构建流水线和部署链路，供后续维护时快速定位。
**本文件会进版本库，所以一律使用占位符**：真实域名、IP、主机名、账号 ID 只存在于
`.deploy.env`（gitignore）和 `~/.cf-pages-token` 这类本地文件里。

- 站点：`<SITE_URL>`
- 代码仓库：`<PROJECT_ROOT>`（`main` = 上游纯净，`dev` = 本项目定制）
- 与上游的具体差异见 [`CUSTOMIZATION.md`](./CUSTOMIZATION.md)

---

## 1. 一句话架构

纯静态站点：Markdown 在本地构建成 HTML，产物直传 Cloudflare Pages，由 Cloudflare 的边缘节点
直接对外提供，没有源站、没有数据库、没有运行时。

```
                 ┌──────────────────────────────┐
  Markdown  ───► │  pnpm build                   │
  插画/配置      │  ├─ astro build → dist/       │  ────►  dist/ (HTML/CSS/JS/图片)
                 │  └─ pagefind → dist/pagefind/ │         静态文件，约 200 个
                 └──────────────────────────────┘
                              │
                              │  wrangler pages deploy（直传，不经 Git）
                              ▼
                 ┌──────────────────────────────┐
                 │  Cloudflare Pages 项目         │
                 │  production ⇄ 预览部署         │
                 └──────────────────────────────┘
                              │
                              │  CNAME（代理模式，橙云）
                              ▼
                 ┌──────────────────────────────┐
                 │  DNS / TLS / CDN              │
                 │  证书自动签发续期 · HTTP→HTTPS │
                 └──────────────────────────────┘
                              │
                              ▼
                          读者浏览器
```

---

## 2. 技术栈

| 层 | 选型 | 版本/说明 |
| --- | --- | --- |
| 框架 | [Astro](https://astro.build/) | 5.13（上游 Fuwari 锁定） |
| 主题底座 | [Fuwari](https://github.com/saicaca/fuwari) | 以 fork + 加性定制方式使用 |
| 交互岛 | Svelte 5 | 搜索、归档面板、主题切换等少数组件 |
| 样式 | Tailwind CSS 3 + 少量原生 CSS | 配色由 `--hue` 变量驱动，默认 345（绯色） |
| 代码高亮 | Expressive Code | 行号、折叠、语言徽章 |
| 搜索 | Pagefind | 构建期生成静态索引，运行期纯前端检索 |
| 页面过渡 | Swup | `@swup/astro` |
| 包管理 | pnpm | `preinstall` 强制 pnpm |
| 卡片/图表 | KaTeX、PhotoSwipe | 公式与图片放大 |

---

## 3. 目录结构（只看关键部分）

```
<PROJECT_ROOT>/
├── src/
│   ├── config.ts              # 站点身份：标题、副标题、语言、主题色、banner、导航、资料卡
│   ├── config.custom.ts       # 本项目独有的开关：右栅、统计起点、分类胶囊、看板娘、banner 轮播
│   ├── content/
│   │   ├── posts/<slug>/      # 文章：index.md + cover.webp（同目录存放该文资源）
│   │   └── spec/about.md      # 「关于」页正文（含插画来源与版权说明）
│   ├── layouts/
│   │   ├── Layout.astro       # <html>、head、全局 CSS 变量、banner 变量、导航栏透明/吸顶状态
│   │   └── MainGridLayout.astro  # 三栏网格 + banner hero + 右栅 + 看板娘挂载点
│   ├── components/
│   │   ├── custom/            # 本项目新增组件（见下表）
│   │   ├── widget/            # 上游侧栏部件：Profile / TOC / Categories / Tags
│   │   └── misc/              # Markdown 渲染、图片包装、许可证块
│   ├── pages/                 # 路由（文件即路由）
│   ├── assets/images/         # 需要走 Astro 图片优化的图（banner、avatar）
│   └── styles/                # 变量与全局样式
├── public/                    # 原样拷贝到产物根：mascot.webp、art/、favicon、robots
├── deploy-cf.sh               # 主发布脚本（Cloudflare Pages 直传）
├── deploy.sh                  # 备用发布脚本（rsync 到自建 nginx）
├── deploy/nginx-site.conf     # 备用方案的 nginx 站点配置（占位符版本）
├── .deploy.env.example        # 部署配置模板；真实值在同名无 .example 的文件里（gitignore）
└── docs/                      # 本文档与定制台账
```

### 本项目新增组件

| 组件 | 作用 |
| --- | --- |
| `custom/SiteStats.astro` | 右栏站点统计：文章数/分类数/标签数/总字数/运行时长/最后活动，构建期算好 |
| `custom/SideCalendar.astro` | 右栏日历，自定义元素 `<side-calendar>`，按月翻页，有文章的日期可点进文章 |
| `custom/CategoryPills.astro` | 首页列表上方的分类筛选胶囊，跳归档页带 `?category=` 参数 |
| `custom/RightSidebar.astro` | 右栏容器：统计 + 目录（文章页）+ 日历（非文章页） |
| `custom/Mascot.astro` | 看板娘，左下角；宽屏贴留白显示全身立绘，窄屏退化成圆形头像按钮 |
| `custom/BannerCarousel.astro` | banner 图片轮播：每张停留期间缓慢放大，再淡淡交错淡出淡入，单张时退化成静态大图 |
| `custom/BannerWave.astro` | banner 下沿的波浪，五层错速横向流动，用页面背景色裁出起伏轮廓 |

---

## 4. 内容模型

文章是目录式集合：`src/content/posts/<slug>/index.md`，`<slug>` 即 URL 路径 `/posts/<slug>/`。

```yaml
---
title: "文章标题"
published: 2026-10-26          # 必填，决定排序与日历标记
image: "./cover.webp"          # 可选封面；同时会作为该文页面的 banner
description: "一句话摘要"       # 列表页摘要 + meta description
tags: [虚拟化, KVM]            # 标签，会生成 /tags/ 索引
category: "Linux"              # 单值分类，会生成 /categories/ 索引与首页胶囊
draft: false                   # true 则生产构建不收录
---
```

派生规则：字数与阅读时长由 `reading-time` 在构建期算出；相邻文章的上/下一篇由排序结果自动写入。

---

## 5. 页面地图

| 路由 | 说明 |
| --- | --- |
| `/` | 首页：banner hero + 分类胶囊 + 文章卡片 + 右栏统计/日历 |
| `/posts/<slug>/` | 文章页：以封面为 banner、超大标题、目录进右栏 |
| `/archive/` | 归档，支持 `?category=` / `?tag=` 筛选（前端过滤） |
| `/categories/`、`/tags/` | 分类/标签索引（本项目新增，上游没有） |
| `/about/` | 关于页，同时承载插画来源与版权声明 |
| `/rss.xml`、`/sitemap-index.xml` | 订阅与站点地图，地址由构建期 `SITE_URL` 决定 |

---

## 6. 构建流水线

```bash
pnpm install          # 首次
SITE_URL=<SITE_URL> pnpm build
```

`pnpm build` 实际是两步，缺一不可：

1. `astro build` → `dist/`（静态 HTML、内联 CSS、优化后的图片）
2. `pagefind --site dist` → `dist/pagefind/`（搜索索引，没有它搜索框会静默失效）

`SITE_URL` 通过环境变量注入 `astro.config.mjs` 的 `site`，决定 canonical、sitemap、RSS 里的绝对地址；
仓库里不写死真实域名，本地开发时回落到默认值。

---

## 7. 部署架构

### 7.1 主路径：Cloudflare Pages

```
deploy-cf.sh
 ├─ 读 .deploy.env（账号 ID、项目名、SITE_URL）
 ├─ 读 ~/.cf-pages-token（API Token，600 权限，不入库）
 ├─ pnpm build
 └─ wrangler pages deploy dist --project-name=<PROJECT> --branch=main
```

- **直传模式**：不接 Git、不排队构建，本地构建好什么就传什么，构建环境完全可控。
- **DNS**：域名的 NS 托管在 Cloudflare；`<SITE_DOMAIN>` 有一条代理模式（橙云）的 CNAME 指向
  `<PROJECT>.pages.dev`。`dpdns.org` 在公共后缀列表里，所以子域可以当独立 zone 托管。
- **TLS**：Cloudflare 自动签发并续期（边缘证书 + 通用证书），无需 certbot，无需关心 90 天到期。
- **强制 HTTPS**：zone 级别开启 Always Use HTTPS，`http://` 一律 301 到 `https://`。
- **缓存**：HTML 为 `max-age=0, must-revalidate`，静态资源走 CF 默认缓存策略。
- **预览**：`--branch` 换成别的名字就是预览部署，得到独立 URL，不影响生产。

### 7.2 为什么不在大陆机房自建

最初的方案是自建 nginx 静态托管（`deploy.sh` + `deploy/nginx-site.conf`）。实测在大陆机房
未备案域名会被拦：

- HTTP 请求被替换成「未备案」提示页
- 443 上携带该域名的 TLS 握手被直接 RST

后果是 Let's Encrypt 的 HTTP-01 与 TLS-ALPN-01 验证都过不了，证书签不下来；即使绕过，
读者也访问不到。这属于机房合规拦截，改配置无解。

`.dpdns.org` 这类免费子域无法完成 ICP 备案（备案要求域名在境内注册商实名），所以导出到
Cloudflare 是成本最低的正解：请求在边缘就被响应，不落到大陆机房，备案规则不适用。

### 7.3 备用路径：自建 nginx

`deploy.sh` 保留可用，走 rsync 到 `<SSH_HOST>` 的 `/var/www/blog`，配置见 `deploy/nginx-site.conf`。
适合以下场景：Cloudflare 不可用时临时顶替、内网/局域网访问、或将来换到境外服务器。

差异提醒：这条路没有自动 HTTPS，证书需自行处理（境外机器可直接 certbot）；`SITE_URL`
仍从 `.deploy.env` 读取，两条路径共用同一个构建结果。

---

## 8. 运维手册

| 我要… | 怎么做 |
| --- | --- |
| 写新文章 | 新建 `src/content/posts/<slug>/index.md`，填 frontmatter，封面图放同目录 |
| 发布 | `./deploy-cf.sh`（已上传过的文件会自动跳过） |
| 只发布不构建 | `./deploy-cf.sh --skip-build` |
| 发到自建服务器 | `./deploy.sh` |
| 回滚 | Cloudflare 面板 Deployments 里对任一历史部署点 Rollback，或用旧 commit 重新 `deploy-cf.sh` |
| 换图 | 横幅 `public/banner/`（`banner-1~3.webp`，原样输出不做二次压缩）、头像 `src/assets/images/avatar.webp`、看板娘 `public/mascot.webp`，替换后重新发布 |
| 加轮播图 / 改切换节奏 | `src/config.custom.ts` 的 `bannerCarousel`：`images` 依次列图（`credit` 可单张覆盖署名），`interval` 是停留秒数，`zoom` 是停留期间的放大比例 |
| 改站点名/副标题/主题色 | `src/config.ts` |
| 改右栏、日历、看板娘、banner 轮播开关 | `src/config.custom.ts` |
| 改导航 | `src/config.ts` 的 `navBarConfig` |
| 同步上游 Fuwari | `git fetch upstream && git checkout main && git merge --ff-only upstream/main && git checkout dev && git merge main`，冲突按 `CUSTOMIZATION.md` 台账逐处解 |
| 轮换 API Token | 新建 token → `echo '<token>' > ~/.cf-pages-token && chmod 600 ~/.cf-pages-token` → revoke 旧的 |

### 配置与凭据的边界

| 内容 | 放哪 | 是否入库 |
| --- | --- | --- |
| 站点身份、主题、导航 | `src/config.ts` | 是 |
| 本项目独有开关 | `src/config.custom.ts` | 是 |
| 部署目标、账号 ID、`SITE_URL` | `.deploy.env` | **否**（gitignore） |
| Cloudflare API Token | `~/.cf-pages-token`（或环境变量） | **否**（仓库外） |
| nginx 站点配置 | `deploy/nginx-site.conf`（占位符版） | 是 |
| 服务器上的实际 nginx 配置（含真实域名/证书路径） | `/etc/nginx/sites-available/<site>` | 不在仓库 |

---

## 9. 已知限制与后续

- **未做**：评论、友链、留言板、相册、番组等参考站的额外页面。
- **未做**：参考站的右下角悬浮快捷按钮组。
- **图片分辨率**：目前插画最宽 1200px，超大屏下 banner 会略微放大；有原图时替换即可。
- **画师署名**：部分作品只记了 Pixiv 作品链接，画师名待补（关于页有对应表格）。
- **搜索**：Pagefind 只索引 HTML 正文，代码块的检索能力有限。

## 10. 成本

| 项 | 费用 |
| --- | --- |
| Cloudflare Pages | 免费（静态站不限带宽，每月 500 次构建） |
| 域名 | 免费（DigitalPlat 子域） |
| 备用服务器 | 已有，非必需 |
