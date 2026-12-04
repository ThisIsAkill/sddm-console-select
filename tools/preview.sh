#!/bin/bash
# SPDX-License-Identifier: GPL-3.0-or-later
# Render the theme in sddm-greeter-qt6 --test-mode inside a private, virtual
# KWin and play a harness script (see HarnessMain.qml).
#   tools/preview.sh "<script>" [width height [outputs]]
set -u
here=$(cd "$(dirname "$0")" && pwd)
theme="$here/../console-select"
work=${CS_WORK:-/tmp/console-select-preview}
w=${2:-2560}; h=${3:-1440}; outs=${4:-1}
mkdir -p "$work/theme" "$work/run" "$work/config"
chmod 700 "$work/run"
rsync -a --delete "$theme/" "$work/theme/"
command cp -f "$here/HarnessMain.qml" "$work/theme/Main.qml"
printf '[General]\nscript="%s"\nharnessForm=%s\n' "$1" "${CS_FORM:-auto}" > "$work/theme/theme.conf.user"
[ -n "${CS_CONF:-}" ] && printf '%s\n' "$CS_CONF" >> "$work/theme/theme.conf.user"
export XDG_RUNTIME_DIR="$work/run" XDG_CONFIG_HOME="$work/config" QT_FORCE_STDERR_LOGGING=1
dbus-run-session -- bash -c '
  kwin_wayland --virtual --width '"$w"' --height '"$h"' --output-count '"$outs"' --no-lockscreen --socket cs-preview >"'"$work"'/kwin.log" 2>&1 &
  kpid=$!
  for i in $(seq 50); do [ -S "$XDG_RUNTIME_DIR/cs-preview" ] && break; sleep 0.1; done
  WAYLAND_DISPLAY=cs-preview QT_QPA_PLATFORM=wayland timeout '"${CS_TIMEOUT:-60}"' sddm-greeter-qt6 --test-mode --theme "'"$work"'/theme" >"'"$work"'/greeter.log" 2>&1
  kill $kpid
  wait $kpid 2>/dev/null
' >/dev/null 2>&1 </dev/null
grep -v -E "^\[.*(Reading from|Loading theme|Adding view|Loading file|Connected to|Session |file:///usr)|Socket error|Cannot connect" "$work/greeter.log" || true
