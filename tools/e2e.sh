#!/bin/sh
# End-to-end checks against a built binary: tools/e2e.sh dist/storeposter
set -eu
umask 022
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

refuses "Arabic" "right-to-left" "$(cfg '' "$raw" 'مرحبا')"
refuses "Hebrew" "right-to-left" "$(cfg '' "$raw" 'שלום')"
refuses "Hindi" "shaping" "$(cfg '' "$raw" 'नमस्ते')"
refuses "Thai" "shaping" "$(cfg '' "$raw" 'สวัสดี')"
refuses "loose accent" "U+0301" "$(cfg '' "$raw" "$(printf 'Cafe\314\201')")"
refuses "side text on a portrait picture" "landscape" "$(cfg '"text_position":"left",' "$raw" Hi)"
refuses "missing background picture" "nobg.png: not found" "$(cfg '"background_image":"nobg.png",' "$raw" Hi)"
refuses "missing locale font" "nope.ttf" "$(cfg '"locale_fonts":{"en":{"file":"nope.ttf"}},' "$raw" Hi)"

# passes NAME CONDITION...
passes() {
  name=$1; shift
  if "$@"; then printf "ok   %s\n" "$name"; else printf "FAIL %s\n" "$name"; fails=$((fails + 1)); fi
}
# Width, height, bit depth 8 and color type 2 (RGB, no alpha) in the PNG header.
header() { od -An -tx1 -j16 -N10 "$1" | tr -d ' \n'; }
is() { [ "$1" = "$2" ] || { echo "     got $1, expected $2"; false; }; }
has() { case "$1" in *"$2"*) ;; *) echo "     no \"$2\" in: $1"; false ;; esac; }

want=$(sed -n 's/.*version: "\(.*\)"/\1/p' "$root/package.blood")
passes "version matches the package" is "$("$bin" --version)" "storeposter $want"

# check finds in one go what render would trip over one by one.
cfg '' nope.png 'שלום' > c.json
out=$("$bin" check c.json 2>&1) && passes "check fails" false
passes "check names the bad text" has "$out" "right-to-left"
passes "check names the missing picture" has "$out" "nope.png: not found"

# A guided init with typed answers, then real pictures, check and render.
mkdir guided && cd guided
out=$(printf 'iphone-6.9 ipad-13-landscape\nen, de\n#102030\nhome\nHello "you"\nHallo\n' | "$bin" init --ask)
passes "init says where pictures go" has "$out" "raw/de/ipad-13-landscape/home.png"
for l in en de; do for d in iphone-6.9 ipad-13-landscape; do cp "$raw" "raw/$l/$d/home.png"; done; done
passes "the answers make a working config" has "$("$bin" check 2>/dev/null)" "4 pictures"
"$bin" render > /dev/null 2>&1
passes "2752 x 2064, opaque RGB" is "$(header out/de/ipad-13-landscape/01-home.png)" "00000ac0000008100802"
cd ..

# Every new choice at once.
printf '{"devices":["iphone-6.9-landscape","mac"],"locales":["en"],"text_size":"large","device_color":"#dddddd","background_image":"%s","background_dim":0.4,"shots":[{"name":"a","images":["%s","%s","%s"],"text_position":"right","title":{"en":"A"},"subtitle":{"en":"B"}}]}' "$raw" "$raw" "$raw" "$raw" > all.json
"$bin" render all.json > /dev/null 2>&1
passes "2868 x 1320 with every choice" is "$(header out/en/iphone-6.9-landscape/a.png)" "00000b34000005280802"
passes "2880 x 1800 with every choice" is "$(header out/en/mac/a.png)" "00000b40000007080802"

# Odd answers to init end in a message, not in a crash.
for answers in ',\n' '\n,\n' '\n\n\n,\n' '\n\n\na/b\n' 'nokia\n' '\n\nred\n'; do
  code=0; out=$(printf "$answers" | "$bin" init --ask odd.json 2>&1) || code=$?
  passes "init refuses $answers" is "$code" 1
  passes "  and writes nothing" test ! -e odd.json
done

"$bin" init --defaults new.json > /dev/null
passes "init without questions" has "$(cat new.json)" '"iphone-6.9"'
if "$bin" init new.json > /dev/null 2>&1; then echo "FAIL init overwrote a file"; fails=$((fails + 1)); else echo "ok   init never overwrites"; fi

cfg '' "$raw" 'Größe: ÄÖÜß & <b>"' | sed 's/<b>"/<b>/' > ok.json
"$bin" render ok.json > /dev/null
mode=$(ls -l out/en/iphone-6.9/a.png | cut -c1-10)
passes "pictures are readable for everyone" is "$mode" "-rw-r--r--"
passes "no temporary files stay behind" is "$(find out -name '*.part')" ""
passes "1320 x 2868, opaque RGB" is "$(header out/en/iphone-6.9/a.png)" "0000052800000b340802"
cp out/en/iphone-6.9/a.png first.png
"$bin" render ok.json > /dev/null
if cmp -s first.png out/en/iphone-6.9/a.png; then echo "ok   same input, same bytes"; else echo "FAIL output changes"; fails=$((fails + 1)); fi

[ "$fails" -eq 0 ] || { echo "$fails failed"; exit 1; }
