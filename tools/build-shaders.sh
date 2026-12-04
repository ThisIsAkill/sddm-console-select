#!/bin/bash
# SPDX-License-Identifier: GPL-3.0-or-later
# Rebuild shaders/*.frag.qsb from the GLSL sources (needs qt6-shadertools).
# Only needed after editing a .frag: the compiled files are shipped.
set -eu
dir=$(cd "$(dirname "$0")/../console-select/shaders" && pwd)
qsb=$(command -v qsb6 || command -v qsb || echo /usr/lib/qt6/bin/qsb)
for f in "$dir"/*.frag; do
    "$qsb" --qt6 -o "$f.qsb" "$f"
done
echo "built $(ls "$dir"/*.qsb | wc -l) shaders"
