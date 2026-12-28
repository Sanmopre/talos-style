#!/bin/sh
# Writes the Godot theme again after a change of tokens.json or tools/make_theme.gd. GODOT=/path/to/godot godot/build.sh
set -e
set -u
cd "$(dirname "$0")"
node ../build.js
cp ../web/manrope.woff2 ../web/manrope.LICENSE.txt ../LICENSE addons/talos_style/
"${GODOT:-godot}" --headless --path . --import
"${GODOT:-godot}" --headless --path . --script res://tools/make_theme.gd
