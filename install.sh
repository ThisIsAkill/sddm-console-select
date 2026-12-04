#!/bin/bash
# SPDX-License-Identifier: GPL-3.0-or-later
# Install or remove the console-select SDDM theme. Needs root.
#   sudo ./install.sh              install and make it the current theme
#   sudo ./install.sh --uninstall  remove the theme and its sddm.conf.d entry
set -eu
src="$(cd "$(dirname "$0")" && pwd)/console-select"
dest=/usr/share/sddm/themes/console-select
conf=/etc/sddm.conf.d/10-console-select.conf

if [ "$(id -u)" -ne 0 ]; then
    echo "Run as root: sudo $0 ${1:-}" >&2
    exit 1
fi

if [ "${1:-}" = "--uninstall" ]; then
    rm -rf /usr/share/sddm/themes/console-select
    rm -f /etc/sddm.conf.d/10-console-select.conf
    rm -f /var/lib/sddm/.config/console-select.conf
    echo "Removed. SDDM falls back to its default theme."
    exit 0
fi

[ -f "$src/Main.qml" ] || { echo "Theme folder not found: $src" >&2; exit 1; }
rm -rf /usr/share/sddm/themes/console-select
install -d "$dest"
cp -r "$src/." "$dest/"
rm -f "$dest/theme.conf.user"
chmod -R u=rwX,go=rX "$dest"
install -d /etc/sddm.conf.d
printf '[Theme]\nCurrent=console-select\n' > "$conf"
echo "Installed to $dest and selected in $conf."
echo "Preview without logging out: sddm-greeter-qt6 --test-mode --theme $dest"
