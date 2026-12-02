#!/bin/zsh
# Builds a publish-ready copy of the site in dist/.
# Usage: npm run build   (or: scripts/build.sh)
set -e
cd "${0:A:h}/.."

rm -rf dist
mkdir -p dist/css dist/js

# Minified stylesheet (same name, so the HTML needs no changes)
npx sass --no-source-map --style=compressed scss/style.scss dist/css/style.css

# Pages
cp index.html productos.html privacidad.html terminos.html dist/
cp -R productos dist/

# Scripts and vendor files (source maps left out)
rsync -a --exclude '*.map' --exclude '.DS_Store' js/ dist/js/
rsync -a --exclude '*.map' --exclude '.DS_Store' css/vendor dist/css/

# Favicons (site.webmanifest points to the android-chrome icons)
mkdir -p dist/assets && cp -R assets/favicon_io dist/assets/

# Only the assets that pages, scripts or styles reference
grep -hoE "(\.\./)?assets/[^\"' )]+" *.html productos/*.html js/*.js css/style.css \
  | sed 's#^\.\./##' | sort -u | while read -r f; do
    if [[ -f $f ]]; then
      mkdir -p "dist/${f:h}" && cp "$f" "dist/$f"
    else
      echo "WARNING: referenced but missing: $f" >&2
    fi
  done

echo "dist/ ready: $(find dist -type f | wc -l | tr -d ' ') files, $(du -sh dist | cut -f1)"
