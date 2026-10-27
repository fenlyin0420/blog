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
