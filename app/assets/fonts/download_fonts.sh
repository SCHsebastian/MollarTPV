#!/usr/bin/env bash
# Downloads the bundled font files that google_fonts expects for offline use.
# Run this once from the repo root:
#   bash app/assets/fonts/download_fonts.sh
#
# The filenames MUST match the google_fonts API convention:
#   {FamilyNameNoSpaces}-{WeightName}.ttf
# The package looks for these names inside any asset path declared in pubspec.yaml.

set -euo pipefail

DEST="$(dirname "$0")"

UA="Wget/1.20.3 (linux-gnu)"

# Resolve TTF download URLs by querying the Google Fonts CSS API once,
# then extract each per-weight src url() entry.

echo "Fetching Plus Jakarta Sans CSS..."
PJS_CSS=$(curl -s -H "User-Agent: $UA" \
  "https://fonts.googleapis.com/css2?family=Plus+Jakarta+Sans:wght@400;500;600;700;800&display=swap")

echo "Fetching Manrope CSS..."
MR_CSS=$(curl -s -H "User-Agent: $UA" \
  "https://fonts.googleapis.com/css2?family=Manrope:wght@400;500;600;700&display=swap")

# Helper: extract URL for a given font-weight block.
# The CSS has blocks like:
#   /* latin */
#   @font-face {
#     font-family: 'Plus Jakarta Sans';
#     font-style: normal;
#     font-weight: 400;
#     ...
#     src: url(https://fonts.gstatic.com/...) format('truetype');
#   }
extract_url() {
  local css="$1"
  local weight="$2"
  # Match the font-weight: <weight>; block and grab the gstatic URL from src:
  echo "$css" | awk -v w="$weight" '
    /font-weight: / { in_block = ($0 ~ "font-weight: " w ";") }
    in_block && /src: url\(/ {
      match($0, /https:\/\/[^)]+/)
      if (RSTART) { print substr($0, RSTART, RLENGTH); in_block=0 }
    }
  '
}

download() {
  local url="$1"
  local dest="$2"
  if [ -f "$dest" ]; then
    echo "  already exists: $(basename "$dest") — skipping"
    return
  fi
  echo "  downloading $(basename "$dest")..."
  curl -s -L -H "User-Agent: $UA" -o "$dest" "$url"
  echo "  done ($(wc -c < "$dest" | tr -d ' ') bytes)"
}

echo ""
echo "=== Plus Jakarta Sans ==="
for weight in 400 500 600 700 800; do
  case $weight in
    400) name="Regular"   ;;
    500) name="Medium"    ;;
    600) name="SemiBold"  ;;
    700) name="Bold"      ;;
    800) name="ExtraBold" ;;
  esac
  url=$(extract_url "$PJS_CSS" "$weight")
  if [ -z "$url" ]; then
    echo "  WARNING: could not find URL for weight $weight — skipping"
  else
    download "$url" "$DEST/PlusJakartaSans-${name}.ttf"
  fi
done

echo ""
echo "=== Manrope ==="
for weight in 400 500 600; do
  case $weight in
    400) name="Regular"  ;;
    500) name="Medium"   ;;
    600) name="SemiBold" ;;
  esac
  url=$(extract_url "$MR_CSS" "$weight")
  if [ -z "$url" ]; then
    echo "  WARNING: could not find URL for weight $weight — skipping"
  else
    download "$url" "$DEST/Manrope-${name}.ttf"
  fi
done

echo ""
echo "All done. Files in $DEST:"
ls -lh "$DEST"/*.ttf 2>/dev/null || echo "(no TTF files yet)"
