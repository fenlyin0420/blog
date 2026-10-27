#!/usr/bin/env bash
# 构建并发布到服务器。
#
# 用法：
#   ./deploy.sh              # 构建 + 上传
#   ./deploy.sh --skip-build # 只上传现有 dist/
#
# 机器相关的配置放在 .deploy.env（已 gitignore，不进仓库），字段见 .deploy.env.example。

set -euo pipefail

cd "$(dirname "$0")"

# ---------- 配置 ----------
if [[ -f .deploy.env ]]; then
	# shellcheck disable=SC1091
	source .deploy.env
fi

DEPLOY_HOST="${DEPLOY_HOST:?未设置 DEPLOY_HOST，请在 .deploy.env 里填写 ssh 别名}"
DEPLOY_DIR="${DEPLOY_DIR:-/var/www/blog}"
SITE_URL="${SITE_URL:-}"

if [[ -z "$SITE_URL" ]]; then
	echo "警告：未设置 SITE_URL，canonical / sitemap / RSS 会指向默认值。" >&2
	echo "      在 .deploy.env 里设置 SITE_URL 后重新部署。" >&2
fi

# ---------- 构建 ----------
# Fuwari 的 build = astro build + pagefind 搜索索引，两步都要跑。
if [[ "${1:-}" != "--skip-build" ]]; then
	echo "==> 构建 (site=${SITE_URL:-默认})"
	SITE_URL="$SITE_URL" pnpm build
fi

[[ -f dist/index.html ]] || {
	echo "错误：dist/index.html 不存在，构建似乎失败了。" >&2
	exit 1
}

[[ -d dist/pagefind ]] || {
	echo "错误：缺少 dist/pagefind，搜索索引没生成（pagefind 那一步失败了）。" >&2
	exit 1
}

# ---------- 预检 ----------
echo "==> 预检 $DEPLOY_HOST"
ssh -o ConnectTimeout=10 "$DEPLOY_HOST" 'command -v rsync >/dev/null' || {
	echo "错误：远程缺少 rsync。" >&2
	exit 1
}

# ---------- 上传 ----------
# 先传到临时目录，再整体替换，避免访问者看到半新半旧的站点。
echo "==> 上传到 $DEPLOY_HOST:$DEPLOY_DIR"
rsync -az --delete --info=stats1 dist/ "$DEPLOY_HOST:/tmp/blog-dist/"

ssh "$DEPLOY_HOST" "set -e
	sudo mkdir -p '$DEPLOY_DIR'
	sudo rsync -a --delete /tmp/blog-dist/ '$DEPLOY_DIR/'
	sudo chown -R www-data:www-data '$DEPLOY_DIR'
	sudo chmod -R a+rX '$DEPLOY_DIR'
	rm -rf /tmp/blog-dist
"

echo "==> 完成：$SITE_URL"
