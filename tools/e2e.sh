#!/bin/sh
# End-to-end checks against a built binary: tools/e2e.sh dist/storeposter
set -eu
bin=$(cd "$(dirname "$1")" && pwd)/$(basename "$1")
root=$(cd "$(dirname "$0")/.." && pwd)
tmp=$(mktemp -d)
trap 'rm -rf "$tmp"' EXIT
cd "$tmp"
fails=0
raw="$root/example/raw/en/iphone-6.9/list.png"

# refuses NAME EXPECTED JSON
refuses() {
  printf '%s' "$3" > c.json
  if out=$("$bin" render c.json 2>&1); then echo "FAIL $1: was accepted"; fails=$((fails + 1)); return; fi
  case "$out" in
    *"$2"*) echo "ok   $1" ;;
    *) echo "FAIL $1: $out"; fails=$((fails + 1)) ;;
  esac
}
cfg() { printf '{"devices":["iphone-6.9"],"locales":["en"],%s"shots":[{"name":"a","image":"%s","title":{"en":"%s"}}]}' "$1" "$2" "$3"; }

printf 'not a picture' > bad.png
refuses "missing picture" "nope.png: not found" "$(cfg '' nope.png Hi)"
refuses "damaged picture" "bad.png:" "$(cfg '' bad.png Hi)"
refuses "missing glyph" "the font has no" "$(cfg '' "$raw" 'Hi 🩸')"
refuses "missing font" "font" "$(cfg '"font":"nope.ttf",' "$raw" Hi)"
refuses "file that is no font" "font:" "$(cfg '"font":"bad.png",' "$raw" Hi)"
refuses "endless title" "too long" "$(cfg '' "$raw" "$(printf 'long words %.0s' $(seq 1 80))")"
refuses "broken JSON" "c.json:" '{"devices":'
refuses "misspelled key" "colour" "$(cfg '"text_colour":"#ffffff",' "$raw" Hi)"

"$bin" init new.json > /dev/null
"$bin" check new.json > /dev/null && echo "ok   init writes a valid config"
if "$bin" init new.json > /dev/null 2>&1; then echo "FAIL init overwrote a file"; fails=$((fails + 1)); else echo "ok   init never overwrites"; fi

cfg '' "$raw" 'Größe: ÄÖÜß & <b>"' | sed 's/<b>"/<b>/' > ok.json
"$bin" render ok.json > /dev/null
# Width, height, bit depth 8 and color type 2 (RGB, no alpha) in the PNG header.
head=$(od -An -tx1 -j16 -N10 out/en/iphone-6.9/a.png | tr -d ' \n')
if [ "$head" = "0000052800000b340802" ]; then echo "ok   1320 x 2868, opaque RGB"; else echo "FAIL header $head"; fails=$((fails + 1)); fi
cp out/en/iphone-6.9/a.png first.png
"$bin" render ok.json > /dev/null
if cmp -s first.png out/en/iphone-6.9/a.png; then echo "ok   same input, same bytes"; else echo "FAIL output changes"; fails=$((fails + 1)); fi

[ "$fails" -eq 0 ] || { echo "$fails failed"; exit 1; }
