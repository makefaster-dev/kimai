#!/bin/bash
#
# Generate pre-compressed brotli (.br) and gzip (.gz) siblings for the static
# frontend assets, so the webserver can serve maximum-compression responses
# without spending CPU on every request. Run after deploying new assets:
#
#   bash bin/precompress-assets.sh
#
# The matching content-negotiation rules live in public/.htaccess.
set -e
cd "$(dirname "$0")/.."

find public/build -type f \( -name '*.js' -o -name '*.css' -o -name '*.svg' -o -name '*.json' \) \
    ! -name '*.br' ! -name '*.gz' -print0 | while IFS= read -r -d '' file; do
    brotli --force --keep --quality=11 "$file"
    gzip -9 --force --keep "$file"
done

echo "Pre-compressed $(find public/build -name '*.br' | wc -l) assets."
