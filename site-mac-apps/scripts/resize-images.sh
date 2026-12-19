#!/bin/sh
# Writes the display-size copies the pages use, next to each source image:
#   public/icons/<slug>-112.png  list icons, shown at 48-56 px (2x)
#   public/shots/<slug>-800.jpg  screenshots on narrow screens (srcset)
# Sources stay untouched: icons/<slug>.png (192 px) is the app-page hero icon and
# the schema image; shots/<slug>.jpg (1440 px) is the wide srcset candidate.
# Run after adding or replacing an icon or screenshot, then commit the outputs.
# Uses macOS sips, so it needs no npm dependency.
set -eu
cd "$(dirname "$0")/../public"

for src in icons/*.png; do
  case "$src" in *-112.png) continue ;; esac
  sips -Z 112 "$src" --out "${src%.png}-112.png" >/dev/null
done

for src in shots/*.jpg; do
  case "$src" in *-800.jpg) continue ;; esac
  sips --resampleWidth 800 -s format jpeg -s formatOptions 80 "$src" --out "${src%.jpg}-800.jpg" >/dev/null
done

echo "Resized $(ls icons/*-112.png | wc -l | tr -d ' ') icons and $(ls shots/*-800.jpg | wc -l | tr -d ' ') screenshots."
