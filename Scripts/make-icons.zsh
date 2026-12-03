#!/bin/zsh
# Renders the app icon sizes and the README icon from Resources/MicMuterIcon.svg.
# Needs rsvg-convert (brew install librsvg).
set -euo pipefail
cd "${0:A:h}/.."
command -v rsvg-convert >/dev/null || { print -u2 -- "rsvg-convert is missing: brew install librsvg"; exit 1; }
source=Resources/MicMuterIcon.svg
icons=Resources/Assets.xcassets/AppIcon.appiconset
local size
for size in 16 32 128 256 512; do
  rsvg-convert -w $size -h $size "$source" -o "$icons/AppIcon-$size.png"
  rsvg-convert -w $((size * 2)) -h $((size * 2)) "$source" -o "$icons/AppIcon-$size@2x.png"
done
rsvg-convert -w 256 -h 256 "$source" -o Resources/readme-icon.png
print -- "Rendered the app icon and Resources/readme-icon.png."
