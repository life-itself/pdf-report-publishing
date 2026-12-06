#!/usr/bin/env bash
# Build a Seeds of Renaissance paper as an EPUB 3.
#
# Usage:  epub/build-epub.sh <topic> [path/to/paper-dir]   (default ../papers/<topic>)
#
# Reads the same essay.md as the PDF (markup: docs/paper-markup.md in the
# papers repo), writes output/<topic>.epub and checks it: epub/check-epub.py
# always, epubcheck where it is installed.
#
# No fonts are embedded: the reader's own are used, and Polyamine and Restora
# may not be redistributed.
set -euo pipefail
ROOT="$(CDPATH= cd -- "$(dirname "$0")/.." && pwd)"

NAME="${1:?usage: epub/build-epub.sh <topic> [paper-dir]}"
SRC="${2:-$ROOT/../papers/$NAME}"
[ -f "$SRC/essay.md" ] || { echo "no essay.md in '${SRC}'" >&2; exit 1; }
SRC="$(CDPATH= cd -- "$SRC" && pwd)"
cd "$ROOT"

# Control characters pasted from a word processor make a page unreadable to strict readers.
if BAD=$(LC_ALL=C grep -n $'[\x01-\x08\x0b\x0c\x0e-\x1f]' "$SRC/essay.md" | cut -c1-80); then
  echo "control character in essay.md, delete it: $BAD" >&2; exit 1
fi

BUILD="$(mktemp -d)"
trap 'rm -rf "$BUILD"' EXIT
mkdir -p output
OUT="output/$NAME.epub"
NEW="$BUILD/$NAME.epub"  # moved to $OUT once it passes the checks
[ ! -d "$SRC/assets" ] || cp -R "$SRC/assets" "$BUILD/assets"

# Ink drawings on a transparent ground vanish in dark mode: put white behind them. Then make them PNGs
# (macOS), since Kindle and older readers are unreliable with SVG; epub.lua picks the PNG where there is one.
python3 - "$BUILD" <<'PY'
import pathlib, re, sys
for p in pathlib.Path(sys.argv[1]).rglob("*.svg"):
    s = p.read_text()
    m = re.search(r'<svg\b[^>]*\bviewBox="([-\d.]+)[ ,]+([-\d.]+)[ ,]+([\d.]+)[ ,]+([\d.]+)"[^>]*>', s)
    if m:
        x, y, w, h = m.groups()
        k = 2000 / float(w)
        tag = re.sub(r'\s(width|height)="[^"]*"', "", m.group(0))[:-1] + f' width="2000" height="{float(h) * k:.0f}">'
        p.write_text(f'{s[:m.start()]}{tag}<rect x="{x}" y="{y}" width="{w}" height="{h}" fill="#ffffff"/>{s[m.end():]}')
PY
if command -v sips >/dev/null; then
  find "$BUILD" -name '*.svg' | while read -r f; do sips -s format png "$f" --out "$f.png" >/dev/null; done
  # flat colours: a 256-colour palette looks the same at a quarter of the size
  if command -v pngquant >/dev/null; then find "$BUILD" -name '*.svg.png' -exec pngquant --force --ext .png --strip 256 {} \;; fi
fi

# The cover: cover_image, as a JPEG or PNG no taller than 2560px (readers choke on print-size images).
COVER=()
CI=$(sed -n '2,/^---$/s/^cover_image:[[:space:]]*["'\'']\{0,1\}\([^[:space:]#"'\'']*\).*/\1/p' "$SRC/essay.md" | head -1)
if [ -n "$CI" ] && [ "$CI" != "null" ]; then
  [ -f "$SRC/$CI" ] || { echo "cover_image not found: $CI" >&2; exit 1; }
  case "$CI" in
    *.jpg|*.jpeg|*.png) C="$BUILD/cover.${CI##*.}"; cp "$SRC/$CI" "$C" ;;
    *) C="$BUILD/cover.jpg"; sips -s format jpeg "$SRC/$CI" --out "$C" >/dev/null ;;
  esac
  if command -v sips >/dev/null; then
    H=$(sips -g pixelHeight "$C" | awk '/pixelHeight/ { print $2 }')
    [ "$H" -le 2560 ] || sips --resampleHeight 2560 "$C" >/dev/null
  fi
  COVER=(--epub-cover-image "$C")
else
  echo "note: no cover_image, so no cover"
fi

# The same identifier at every build, so a reading app sees a new version as the same book.
ID=$(python3 -c 'import sys, uuid; print("urn:uuid:" + str(uuid.uuid5(uuid.NAMESPACE_URL, "https://seedsofrenaissance.org/papers/" + sys.argv[1])))' "$NAME")

# Each page's <title> is the paper's title; pandoc would put the file name.
pandoc -D epub3 | sed 's/\$pagetitle\$/$paper-title$/' > "$BUILD/epub.html"
echo '$title$' > "$BUILD/title.html"
TITLE=$(pandoc "$SRC/essay.md" -t html --template "$BUILD/title.html")

EPUB_ASSETS="$BUILD" pandoc "$SRC/essay.md" \
  -f markdown+gfm_auto_identifiers-implicit_figures -t epub3 \
  --lua-filter epub/epub.lua -M epub-identifier="$ID" \
  --resource-path "$BUILD" --css epub/epub.css ${COVER[@]+"${COVER[@]}"} \
  --epub-title-page=false --split-level=1 --toc-depth=2 \
  --template "$BUILD/epub.html" -V paper-title="$TITLE" --fail-if-warnings -o "$NEW"

python3 epub/check-epub.py "$NEW"
if command -v epubcheck >/dev/null; then
  epubcheck "$NEW"
else
  echo "note: epubcheck is not installed, so the file has not been validated against the EPUB standard"
fi
mv "$NEW" "$OUT"
echo "==> done: $OUT"
