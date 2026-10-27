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
| 本地配置 | `src/config.ts` | 站点名/副标题/语言/hue 345/横幅（指向 `public/banner/` 原图，避免 Astro 二次压缩）/导航/资料卡/许可证 |
| 纯新增 | `src/config.custom.ts` | 上游没有的开关：右栅、统计起点、公告、音乐、分类胶囊、看板娘、banner 轮播。升级时不受影响 |
| 纯新增 | `src/components/custom/Announcement.astro` | 左栏公告卡，可关闭（localStorage 记住，改 `version` 后重新展示） |
| 纯新增 | `src/components/custom/MusicPlayer.astro` | 左栏音乐卡：每首曲目带封面（未配封面用音符占位），播放时封面旋转；单曲/列表播放、进度拖动与方向键微调、三态循环；列表行显示歌名 + 歌手；构建时找不到音频的曲目自动跳过 |
| 纯新增 | `src/components/custom/SiteStats.astro` | 站点统计（文章/分类/标签/总字数/运行时长/最后活动），构建期算好 |
| 纯新增 | `src/components/custom/SideCalendar.astro` | 侧边日历，自定义元素，按月翻页，有文章的日期可点 |
| 纯新增 | `src/components/custom/CategoryPills.astro` | 首页列表上方的分类筛选胶囊，跳归档页筛选 |
| 纯新增 | `src/components/custom/RightSidebar.astro` | 右栅容器：统计 + 目录（有标题时）+ 日历（无目录时） |
| 纯新增 | `src/components/custom/BannerCarousel.astro` | banner 多图轮播：停留期间缓慢放大，切换时交错淡出淡入；只有一张图时退化成静态大图；每张图可单独覆盖署名 |
| 纯新增 | `src/components/custom/BannerWave.astro` | banner 下沿的波浪：五层错速横向流动（各自振幅/基线/速度/方向）拼成无缝循环，用 `--page-bg` 裁出起伏轮廓；窄屏只留前两层 |
| 纯新增 | `src/types/banner.ts` | 轮播配置类型（`bannerCarousel` 的 `images/interval/zoom`） |
| 纯新增 | `src/pages/tags/index.astro`、`src/pages/categories/index.astro` | 上游没有标签/分类索引页，导航需要 |
| 加性改动 | `src/layouts/MainGridLayout.astro` | ① 三栅网格（左 17.5rem / 中自适应 / 右 19rem）② banner 上的 Hero 标题与署名徽章 ③ banner 换成轮播 + 下沿动态波浪 ④ 导航行改成 `fixed`，浮在 banner 上方（上游是随文档流的下拉卡片）⑤ 右栅挂载；上游的悬浮 TOC 在右栅开启时关闭 |
| 加性改动 | `src/layouts/Layout.astro` | 放开「文章封面作为 banner」（上游有 TODO 强制回退到站点 banner）；banner 从页面顶端铺开、不再上移 30vh；导航栏到顶端时透明压在 banner 上（白字），滚动后变成贴上沿的半透明毛玻璃条并常驻（上游是滚过 banner 就整个隐藏）；去掉上游 `#sidebar-sticky` 的 banner 偏移（左栅改成随页面滚动） |
| 加性改动 | `src/pages/[...page].astro` | 首页插入分类胶囊（仅第一页） |
| 加性改动 | `src/pages/posts/[...slug].astro` | 向布局传 `heroMeta`（发布日期 · 字数 · 阅读时长） |
| 加性改动 | `src/components/Navbar.astro` | 去掉顶部补白块与 `!rounded-t-none`，卡片背景/圆角/阴影交给 `Layout.astro` 的 `.navbar-card` 状态样式控制 |
| 加性改动 | `src/components/widget/SideBar.astro` | 左栅顺序改为 资料卡 / 公告 / 音乐 / 分类 / 标签，取消 sticky（卡片总高超过一屏） |
| 加性改动 | `src/components/widget/Categories.astro`、`Tags.astro` | 折叠阈值下调（分类 >3、标签 >8），收起的卡片带「••• 更多」展开 |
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
- 横幅图在 `public/banner/`（`banner-1~3.webp`，原样输出不压缩），头像在 `src/assets/images/avatar.webp`，换成实际插画即可，尺寸建议横幅 ≥ 2400×1350。
- 音乐在 `public/music/`，曲目清单写在 `src/config.custom.ts` 的 `music.tracks`（`src` 是 `/music/<文件名>`）；同名文件不存在或没登记的曲目不会出现在播放器里。
- 曲目封面放 `public/music/covers/`，在 `music.tracks[].cover` 填 `/music/covers/<文件名>`；不填则显示音符图标占位。能播但不显示歌手时，`artist` 留空会回退成「未知歌手」。
- 公告文案在 `src/config.custom.ts` 的 `announcement`，改完想重新推送给已关闭的用户，就把 `version` 加一。

## 已知未做

- 评论、友链、留言板、相册、番组等参考站的额外页面。
- 参考站的悬浮快捷按钮。
