#!/usr/bin/env bash
# Build the site with a style picker.
#
# culina-site writes pages that link one stylesheet and cannot host a
# picker, so this wraps it: build, copy the generator's four sheets next
# to the pages, and add a script that swaps the sheet. The sheets come
# with the culina that builds the pages, so they never drift from it.
#
#   CULINA_BIN=.culina-bin scripts/build-site.sh [out-dir]
#   CULINA=~/Projects/culina scripts/build-site.sh [out-dir]
#
# CULINA_BIN is an unpacked culina release (scripts/fetch-culina.sh
# writes the pinned one to .culina-bin; CI uses it). CULINA is a
# kitlaan/culina checkout, built here, for work on culina itself.
# out-dir is public.
set -euo pipefail

OUT="${1:-public}"

if [[ -n "${CULINA_BIN:-}" ]]; then
  SITE="$CULINA_BIN/culina-site"
  CSS="$CULINA_BIN/css"
else
  CULINA="${CULINA:?set CULINA_BIN (a release) or CULINA (a checkout)}"
  cargo build --release --manifest-path "$CULINA/Cargo.toml" -p culina-site
  SITE="$CULINA/target/release/culina-site"
  CSS="$CULINA/crates/culina-site/css"
fi
"$SITE" --in . --out "$OUT"

mkdir -p "$OUT/static/styles"
cp "$CSS"/*.css "$OUT/static/styles/"

# The generator emits </head> once per page, right after the stylesheet link.
for page in "$OUT"/*.html; do
  perl -pi -e 's|</head>|<script src="static/style-switcher.js"></script>\n</head>|' "$page"
done
