#!/bin/bash
# SPDX-License-Identifier: GPL-3.0-or-later
# Preview the boot splash without rebooting or installing anything.
#
# Runs plymouthd with its X11 renderer on a private Xvfb display, inside a
# bubblewrap sandbox that pretends to be root and mounts this checkout as
# /usr/share/plymouth/themes/console-select. Saves screenshots of the start,
# the running animation, a passphrase prompt and a message.
#
#   plymouth/preview.sh OUT_DIR [WIDTHxHEIGHT]
#
# Plymouth's X11 renderer always shows a single screen, so this previews one
# monitor at a time (default 2560x1440).
# Needs: plymouth (with renderers/x11.so), xorg-server-xvfb, bubblewrap,
# ImageMagick (import), xdotool.
set -eu

here=$(cd "$(dirname "$0")" && pwd)
out=${1:?usage: preview.sh OUT_DIR [WIDTHxHEIGHT]}
size=${2:-2560x1440}
mkdir -p "$out"
out=$(cd "$out" && pwd)

if [ "${CONSOLE_SELECT_PREVIEW_INNER:-}" != 1 ]; then
    themes=$(mktemp -d)
    trap 'rm -rf "$themes"' EXIT
    cp -r /usr/share/plymouth/themes/text /usr/share/plymouth/themes/details "$themes/" 2>/dev/null || true
    mkdir "$themes/console-select"
    # plymouthd wants a terminal; script(1) provides one.
    CONSOLE_SELECT_PREVIEW_INNER=1 script -qec "bwrap --unshare-user --uid 0 --gid 0 \
        --dev-bind / / --bind '$themes' /usr/share/plymouth/themes \
        --ro-bind '$here/console-select' /usr/share/plymouth/themes/console-select \
        --tmpfs /run --unshare-net --unshare-ipc --die-with-parent \
        '$0' '$out' '$size'" /dev/null >/dev/null
    echo "screenshots in $out"
    exit
fi

# ---- inside the sandbox ----
display=:$((90 + RANDOM % 100))
Xvfb "$display" -screen 0 "${size}x24" -nolisten tcp >/dev/null 2>&1 &
xpid=$!
sleep 1
export DISPLAY=$display

snap() { import -window root "$out/$1.png"; }

plymouthd --no-daemon --debug --debug-file="$out/plymouthd.log" --no-boot-log \
    --tty="$(tty)" --mode=boot \
    --kernel-command-line="quiet splash plymouth.ignore-udev plymouth.splash=console-select" &
ppid=$!
sleep 1
plymouth show-splash
sleep 0.5;  snap 01-fade-in
sleep 2.5;  snap 02-running
sleep 3;    snap 03-running
plymouth ask-for-password --prompt="Please enter passphrase for disk Samsung SSD 990 PRO 2TB (luks-root):" \
    --command=/bin/true >/dev/null 2>&1 &
sleep 1
xdotool mousemove 200 200 type --delay 60 "correct horse"
sleep 0.5;  snap 04-passphrase
xdotool key Caps_Lock
sleep 0.5;  snap 05-caps-lock
xdotool key Caps_Lock
plymouth display-message --text="Starting version 259 - checking file systems"
sleep 1;    snap 06-message
plymouth quit
sleep 0.5
kill "$ppid" "$xpid" 2>/dev/null || true
wait 2>/dev/null || true
