#!/usr/bin/env bash
# Site prêt à déposer sur un hébergement statique (Firebase Hosting, Vercel, Netlify…).
#   tools/build_web.sh https://adresse-du-serveur https://adresse-du-site
# Sans argument : le site parle au serveur qui l'héberge (cas du Dockerfile et de Render).
set -euo pipefail
cd "$(dirname "$0")/../app"
api="${1:-}"
site="${2:-}"
flutter build web --release --no-web-resources-cdn --no-wasm-dry-run ${api:+--dart-define=API_BASE="$api"}
find build/web -name '*.symbols' -delete
rm -f build/web/canvaskit/skwasm* build/web/canvaskit/wimp*
if [ -n "$site" ]; then
  python3 - "$site" <<'PY'
import sys
path = 'build/web/index.html'
html = open(path, encoding='utf-8').read().replace('%SITE_URL%', sys.argv[1].rstrip('/'))
open(path, 'w', encoding='utf-8').write(html)
PY
fi
echo "Site prêt : app/build/web"
