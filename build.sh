#!/usr/bin/env bash
# Build step (Cloudflare Pages): writes config.js from the TMDB_KEY environment variable.
set -euo pipefail

if [ -z "${TMDB_KEY:-}" ]; then
  echo "TMDB_KEY is not set. Add it to the environment variables of the hosting project." >&2
  exit 1
fi

cat > config.js <<EOF
window.CONFIG = {
  TMDB_KEY: "${TMDB_KEY}",
  REGION: "${REGION:-}",
  SUPABASE_URL: "${SUPABASE_URL:-}",
  SUPABASE_ANON_KEY: "${SUPABASE_ANON_KEY:-}",
};
EOF

echo "config.js written"

# Version the asset URLs so each deploy skips stale CDN and browser caches.
v="${CF_PAGES_COMMIT_SHA:-$(date +%s)}"
v="${v:0:8}"
sed -i -E "s/(config\.js|picker\.js|social\.js|app\.js|styles\.css)\"/\1?v=${v}\"/g" index.html privacy.html terms.html faq.html
echo "assets versioned: ${v}"

# Point canonical, social and sitemap URLs at the live address.
if [ -n "${SITE_URL:-}" ]; then
  sed -i "s|https://cinescout-jcs8.onrender.com|${SITE_URL%/}|g" index.html privacy.html terms.html faq.html sitemap.xml robots.txt
  echo "site URL set: ${SITE_URL%/}"
fi
