#!/bin/bash
# tools/sheet.sh <dir> — contact sheet of the per-style screenshots in <dir>.
set -u
d=$1; files=()
for n in 00-switcher 01-ps1 02-ps2 03-ps3 04-ps4 05-ps5 06-n64 07-xbox 08-x360 09-gb 10-gbc 11-nes 12-gc; do
    [ -f "$d/$n.png" ] && files+=("$d/$n.png")
done
magick montage "${files[@]}" -resize 960x540 -tile 4x -geometry +8+8 -background '#111' "$d/sheet-latest.png"
