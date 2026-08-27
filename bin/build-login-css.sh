#!/bin/bash
#
# Build public/login.css: the subset of the main stylesheet that the
# signed-out security pages (login, password reset, incl. the failed-login
# error state) actually use. The full app stylesheet is ~600KB because it
# styles the whole application; the login screen needs a fraction of it.
#
# Run against a locally running Kimai after the frontend assets changed:
#
#   bash bin/build-login-css.sh http://127.0.0.1:8001
set -e
cd "$(dirname "$0")/.."
BASE_URL="${1:-http://127.0.0.1:8001}"

APP_CSS=$(ls public/build/app.*.css | grep -v rtl | head -1)
TMP=$(mktemp -d)
trap 'rm -rf "$TMP"' EXIT

curl -sf "$BASE_URL/en/login" -o "$TMP/login.html"
curl -sf "$BASE_URL/en/resetting/request" -o "$TMP/reset.html"

# failed login, to capture the error alert markup
TOKEN=$(sed -n 's/.*name="_csrf_token" value="\([^"]*\)".*/\1/p' "$TMP/login.html" | head -1)
curl -sf -c "$TMP/cookies" "$BASE_URL/en/login" -o /dev/null
curl -sf -b "$TMP/cookies" -L -d "_username=x&_password=x&_csrf_token=$TOKEN" \
    "$BASE_URL/en/login_check" -o "$TMP/login-error.html" || true

npx -y purgecss --css "$APP_CSS" --content "$TMP/*.html" -o "$TMP/out"
mv "$TMP/out/$(basename "$APP_CSS")" public/login.css

if command -v brotli > /dev/null; then brotli --force --keep --quality=11 public/login.css; fi
if command -v gzip > /dev/null; then gzip -9 --force --keep public/login.css; fi

echo "Built public/login.css ($(wc -c < public/login.css) bytes)"
