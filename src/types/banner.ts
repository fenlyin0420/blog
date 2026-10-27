export interface BannerSlideConfig {
	src: string;
	position?: "top" | "center" | "bottom";
	// 单张图的版权信息；不写则用 config.ts 里的 siteConfig.banner.credit
	credit?: {
		text: string;
		url?: string;
	};
}

export interface BannerCarouselConfig {
	enable: boolean;
	// 每张图停留时间，单位秒
	interval: number;
	// 停留期间缓慢放大的比例，0.06 表示放大 6%
	zoom: number;
	// 留空则退回 config.ts 里的单张 banner
	images: BannerSlideConfig[];
}
