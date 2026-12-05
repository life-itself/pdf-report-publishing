#!/usr/bin/env bash
# Build the Seeds of Renaissance Manifesto (an A5 booklet), both variants.
#
# Usage:  typst/build-manifesto.sh [path/to/papers/manifesto]
#
# The text lives in the papers repo (default ../papers/manifesto, holding
# manifesto.md and assets/). This script:
#
#   1. copies the seed marks into typst/build/manifesto/
#   2. writes the front matter to typst/build/manifesto/meta.yaml
#   3. converts manifesto.md to Typst with typst/papers/manifesto.lua
#   4. compiles typst/papers/manifesto.typ twice:
#        output/manifesto-a.pdf   after the 2024 art manifesto booklet: white cover, light Restora, one centred column
#        output/manifesto-b.pdf   bold: night cover in Polyamine, numerals in a rail, pull quotes
#
# Fonts: Polyamine and Restora are licensed and never committed; put them
# in fonts/licensed/ (see fonts/README.md). The build sees only fonts/, and
# stops if either is missing rather than falling back.
set -euo pipefail
ROOT="$(CDPATH= cd -- "$(dirname "$0")/.." && pwd)"
cd "$ROOT"

SRC="${1:-../papers/manifesto}"
[ -f "$SRC/manifesto.md" ] || { echo "no manifesto.md in '$SRC'" >&2; exit 1; }

FONTS="$(typst fonts --font-path fonts --ignore-system-fonts)"
grep -qx "Polyamine" <<<"$FONTS" || { echo "Polyamine not in fonts/licensed/ (see fonts/README.md)" >&2; exit 1; }
# Restora's TTFs carry an empty family name, so Typst lists the family as "".
grep -qx -e "Restora" -e "" <<<"$FONTS" && ls fonts/licensed/ | grep -qi restora \
  || { echo "Restora not in fonts/licensed/ (see fonts/README.md)" >&2; exit 1; }

BUILD="typst/build/manifesto"
rm -rf "$BUILD"
mkdir -p "$BUILD" output
cp -R "$SRC/assets" "$BUILD/assets"

echo "==> front matter -> meta.yaml"
python3 - "$SRC/manifesto.md" "$BUILD/meta.yaml" <<'PY'
import sys
text = open(sys.argv[1]).read()
if not text.startswith("---\n"):
    sys.exit("manifesto.md has no front matter")
open(sys.argv[2], "w").write(text.split("\n---\n", 1)[0][4:] + "\n")
PY

echo "==> pandoc + manifesto.lua -> content.typ"
MANIFESTO_ASSET_PREFIX="/$BUILD/" MANIFESTO_EDITORIAL="typst/papers/manifesto.editorial.txt" \
  pandoc "$SRC/manifesto.md" \
  -f markdown+gfm_auto_identifiers-implicit_figures \
  --lua-filter typst/papers/manifesto.lua \
  -t typst --wrap=preserve -o "$BUILD/content.body.typ"
{
  echo '#import "/typst/papers/manifesto-style.typ": *'
  echo
  cat "$BUILD/content.body.typ"
} > "$BUILD/content.typ"

for v in a b; do
  echo "==> typst compile: variant $v"
  # "Restora" is asked for by name first, for a machine where the family is
  # named properly; here that name is unknown, which is not worth a warning.
  typst compile --font-path fonts --ignore-system-fonts --root . --input variant="$v" \
    typst/papers/manifesto.typ "output/manifesto-$v.pdf" 2>&1 \
    | awk '/unknown font family: restora/ { skip = 1; next }
           skip && /^$/ { skip = 0; next }
           skip { next }
           { print }'
done

echo "==> done: output/manifesto-a.pdf output/manifesto-b.pdf"
