// 本项目在 Fuwari 之上的额外配置。
// 上游没有的开关都放这里，升级 Fuwari 时只需处理 src/config.ts 的冲突，这个文件不受影响。
// 代码里统一 `import { customConfig } from "../config.custom"`（相对路径，避免改动 tsconfig 别名）。

export const customConfig = {
	// 右侧边栏（站点统计 + 日历 + 文章目录）
	rightSidebar: {
		enable: true,
		// 首页/归档页也显示统计与日历；文章页额外显示目录
		showSiteStats: true,
		showCalendar: true,
	},
	// 站点统计里"运行时长"的起点（部署第一天）
	siteStartDate: "2026-10-27",
	// 左栏公告卡
	announcement: {
		enable: true,
		title: "公告",
		content: "欢迎来到风凌札记！这里记录折腾、阅读与一点绯色。",
		link: { text: "了解更多", url: "/about/" },
		// 关闭后写 localStorage，下次进来不再显示；改 version 可以让已关闭的人重新看到
		dismissible: true,
		version: "1",
	},
	// 左栏音乐卡：音频放 public/music/ 下，构建时找不到文件的曲目会被跳过，全部跳过则整张卡不渲染
	music: {
		enable: true,
		title: "音乐",
		tracks: [
			{
				src: "/music/A Small Miracle.mp3",
				title: "小小奇迹",
				artist: "飞行雪绒", // 鸣潮 OST「The Night the Stars Left No Trail」
				cover: "/music/covers/a-small-miracle.webp",
			},
			{
				src: "/music/Moonlit Solitude.mp3",
				title: "风吹月影的独步",
				artist: "jixwang, jkinss", // 鸣潮 OST「Unending Verses」，取自 mp3 的 ID3 标签
				cover: "/music/covers/moonlit-solitude.webp", // 从 mp3 内嵌封面导出
			},
			{
				src: "/music/Where Wind Whispers.mp3",
				title: "故风吟游之地",
				artist: "jkinss", // 鸣潮 OST「Sleepless Jubilation」
				cover: "/music/covers/where-wind-whispers.webp",
			},
		],
	},
	// 首页文章列表上方的分类筛选胶囊
	categoryPills: {
		enable: true,
		maxCount: 8,
	},
	// 看板娘：右下角立绘 + 对话气泡，点一下换一句
	mascot: {
		enable: true,
		image: "/mascot.webp",
		lines: [
			"欢迎来到风凌札记，随便逛逛。",
			"左上角可以换主题色，试试别的色号。",
			"文章都能用 Ctrl+F 搜，也可以点放大镜。",
			"笔记写多了，自然就成了博客。",
			"雪落下来的时候，声音是听不见的。",
		],
	},
};
