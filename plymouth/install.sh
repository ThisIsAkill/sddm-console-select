#!/bin/bash
# SPDX-License-Identifier: GPL-3.0-or-later
# Install the Console Select boot splash and make it the Plymouth default.
#
#   sudo plymouth/install.sh               install, set as default, rebuild initramfs
#   sudo plymouth/install.sh --no-rebuild  install and set default only
#   sudo plymouth/install.sh --uninstall   go back to the previous theme and remove it
#
# The theme that was active before is remembered in
# /usr/share/plymouth/themes/console-select/.previous-theme.
set -eu

src=$(cd "$(dirname "$0")" && pwd)/console-select
dest=/usr/share/plymouth/themes/console-select
rebuild=1
action=install
for arg in "$@"; do
    case $arg in
        --no-rebuild) rebuild=0 ;;
        --uninstall) action=uninstall ;;
        *) echo "unknown option: $arg" >&2; exit 2 ;;
    esac
done

[ "$(id -u)" = 0 ] || { echo "run as root (sudo)" >&2; exit 1; }
command -v plymouth-set-default-theme >/dev/null || { echo "plymouth is not installed" >&2; exit 1; }

rebuild_initramfs() {
    [ "$rebuild" = 1 ] || return 0
    # CachyOS with Limine regenerates the images and boot entries this way.
    if command -v limine-mkinitcpio >/dev/null; then
        limine-mkinitcpio
    else
        mkinitcpio -P
    fi
}

if [ "$action" = uninstall ]; then
    previous=$(cat "$dest/.previous-theme" 2>/dev/null || true)
    [ -n "$previous" ] && [ "$previous" != console-select ] || previous=bgrt
    plymouth-set-default-theme "$previous"
    rm -r -- "$dest"
    rebuild_initramfs
    echo "Plymouth theme set back to '$previous'; console-select removed."
    exit 0
fi

current=$(plymouth-set-default-theme)
install -d -m 755 "$dest" "$dest/glyphs"
install -m 644 "$src"/*.png "$src"/console-select.plymouth "$src"/console-select.script "$dest/"
install -m 644 "$src"/glyphs/*.png "$dest/glyphs/"
if [ "$current" != console-select ]; then
    echo "$current" >"$dest/.previous-theme"
fi
plymouth-set-default-theme console-select
rebuild_initramfs
echo "Plymouth theme set to console-select (was '$current')."
