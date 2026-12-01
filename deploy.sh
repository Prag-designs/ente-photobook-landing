#!/bin/zsh
# Packs only what the page uses into dist/ and deploys it to ente-photobooks.pages.dev (classic Pages, no account name in the address).
# Pinned to wrangler 4.20.0: newer versions turn Pages projects into Workers on <account>.workers.dev.
set -e
cd "$(dirname "$0")"
rm -rf dist && mkdir -p dist/img
cp index.html dist/
for f in $(grep -o 'img/[A-Za-z0-9._/-]*\.[a-z]*' index.html | sort -u); do mkdir -p "dist/$(dirname $f)"; cp "$f" "dist/$f"; done
python3 - <<'PY'
p='dist/index.html'; s=open(p).read()
s=s.replace('<meta name="viewport" content="width=device-width, initial-scale=1">','<meta name="viewport" content="width=device-width, initial-scale=1">\n<meta name="robots" content="noindex, nofollow">',1)
s=s.replace('<!-- Rough pass. The real page bundles these fonts like the app does. -->\n','')
open(p,'w').write(s)
PY
npx --yes wrangler@4.20.0 pages deploy dist --project-name ente-photobooks --branch main --commit-dirty=true
