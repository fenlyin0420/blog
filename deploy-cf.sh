#!/usr/bin/env bash
# 构建并发布到 Cloudflare Pages。
#
# 用法：
#   ./deploy-cf.sh              # 构建 + 上传
#   ./deploy-cf.sh --skip-build # 只上传现有 dist/
#
# 需要两个环境变量（放在 .deploy.env，已 gitignore）或 token 文件：
#   CLOUDFLARE_API_TOKEN   带 Account: Cloudflare Pages: Edit 的 token
#   CLOUDFLARE_ACCOUNT_ID  账号 ID
# 没设 CLOUDFLARE_API_TOKEN 时，会读 $CF_TOKEN_FILE（默认 ~/.cf-pages-token，建议 chmod 600）。
# 可选：
#   CF_PAGES_PROJECT        Pages 项目名，默认 fenlyin-blog
#   SITE_URL                构建时注入的站点地址

set -euo pipefail

cd "$(dirname "$0")"

if [[ -f .deploy.env ]]; then
	# shellcheck disable=SC1091
	source .deploy.env
fi

if [[ -z "${CLOUDFLARE_API_TOKEN:-}" ]]; then
	token_file="${CF_TOKEN_FILE:-$HOME/.cf-pages-token}"
	[[ -f "$token_file" ]] || {
		echo "错误：未设置 CLOUDFLARE_API_TOKEN，且 $token_file 不存在。" >&2
		echo "      echo '<token>' > $token_file && chmod 600 $token_file" >&2
		exit 1
	}
	CLOUDFLARE_API_TOKEN=$(tr -d '\n\r ' < "$token_file")
fi

: "${CLOUDFLARE_ACCOUNT_ID:?未设置 CLOUDFLARE_ACCOUNT_ID（见 .deploy.env）}"
CF_PAGES_PROJECT="${CF_PAGES_PROJECT:-fenlyin-blog}"
SITE_URL="${SITE_URL:-}"

export CLOUDFLARE_API_TOKEN CLOUDFLARE_ACCOUNT_ID

# Fuwari 的 build = astro build + pagefind 搜索索引，两步都要跑。
if [[ "${1:-}" != "--skip-build" ]]; then
	echo "==> 构建 (site=${SITE_URL:-默认})"
	SITE_URL="$SITE_URL" pnpm build
fi

[[ -f dist/index.html ]] || { echo "错误：dist/index.html 不存在" >&2; exit 1; }
[[ -d dist/pagefind ]] || { echo "错误：缺少 dist/pagefind，搜索索引没生成" >&2; exit 1; }

echo "==> 上传到 Cloudflare Pages 项目 $CF_PAGES_PROJECT"
npx --yes wrangler@latest pages deploy dist \
	--project-name="$CF_PAGES_PROJECT" \
	--branch=main \
	--commit-dirty=true

echo "==> 完成：$SITE_URL"
