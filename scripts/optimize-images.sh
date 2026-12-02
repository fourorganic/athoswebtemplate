#!/bin/zsh
# Usage: scripts/optimize-images.sh <image> <width1> <width2> ...
set -e
src=$1; shift
name=${${src:t}:r}            # filename without folder or extension
out=assets/img; mkdir -p $out
tmp=$(mktemp -d)

for w in "$@"; do
  # resize (never upscale beyond the original)
  orig=$(sips -g pixelWidth "$src" | awk '/pixelWidth/{print $2}')
  (( w > orig )) && w=$orig
  sips --resampleWidth $w "$src" --out $tmp/$name.png >/dev/null

  cwebp  -quiet -q 78 -alpha_q 85 $tmp/$name.png -o $out/$name-$w.webp
  avifenc -q 60 -s 6 $tmp/$name.png $out/$name-$w.avif >/dev/null
  echo "$out/$name-$w  webp=$(( $(stat -f%z $out/$name-$w.webp)/1024 ))KB  avif=$(( $(stat -f%z $out/$name-$w.avif)/1024 ))KB"
done
rm -rf $tmp
