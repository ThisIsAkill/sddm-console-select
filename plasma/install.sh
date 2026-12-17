#!/bin/bash
# SPDX-License-Identifier: GPL-3.0-or-later
# Console Select for Plasma: the start-up splash and the lock screen, for the
# current user only (no root needed).
#   plasma/install.sh               install and switch both on
#   plasma/install.sh --uninstall   remove and restore the previous settings
set -eu
here=$(cd "$(dirname "$0")" && pwd)
theme="$here/../console-select"
data=${XDG_DATA_HOME:-$HOME/.local/share}
conf=${XDG_CONFIG_HOME:-$HOME/.config}
lnf="$data/plasma/look-and-feel/console-select"
shell="$data/plasma/shells/console-select.lockscreen"
dropin="$conf/systemd/user/plasma-kwin_wayland.service.d/console-select-lockscreen.conf"
state="$data/console-select-plasma/previous.conf"

read_key() { kreadconfig6 --file "$1" --group "$2" --key "$3" 2>/dev/null || true; }
write_key() {   # file group key value ("" deletes the key)
    if [ -n "$4" ]; then kwriteconfig6 --file "$1" --group "$2" --key "$3" "$4"
    else kwriteconfig6 --file "$1" --group "$2" --key "$3" --delete; fi
}

if [ "${1:-}" = "--uninstall" ]; then
    theme_was="" engine_was=""
    if [ -f "$state" ]; then
        theme_was=$(sed -n 's/^ksplash_theme=//p' "$state")
        engine_was=$(sed -n 's/^ksplash_engine=//p' "$state")
    fi
    # An empty previous value means the key was unset: Plasma's default (Breeze).
    write_key ksplashrc KSplash Theme "$theme_was"
    write_key ksplashrc KSplash Engine "$engine_was"
    rm -f "$dropin"
    rmdir "$(dirname "$dropin")" 2>/dev/null || true
    systemctl --user daemon-reload 2>/dev/null || true
    rm -rf "$lnf" "$shell"
    rm -f "$state"
    rmdir "$(dirname "$state")" 2>/dev/null || true
    echo "Removed. The splash is back to '${theme_was:-Breeze}'; the stock lock screen returns at the next login."
    exit 0
fi

# Each package gets the shared adapter and the SDDM theme's styles next to its QML.
assemble() {    # source package dir, destination, contents subdir
    rm -rf "$2"
    mkdir -p "$2"
    cp -r "$1/." "$2/"
    local dir="$2/contents/$3"
    cp "$here/common/Console.qml" "$here/common/Shared.qml" "$here/common/qmldir" "$dir/"
    cp -r "$theme/styles" "$theme/components" "$theme/fonts" "$dir/"
    mkdir -p "$dir/shaders"
    cp "$theme"/shaders/*.frag.qsb "$dir/shaders/"
    cp "$here/../LICENSE" "$2/LICENSE"
}

# Remember the settings this replaces (only on the first install).
if [ ! -f "$state" ]; then
    mkdir -p "$(dirname "$state")"
    {
        echo "ksplash_theme=$(read_key ksplashrc KSplash Theme)"
        echo "ksplash_engine=$(read_key ksplashrc KSplash Engine)"
    } > "$state"
fi

assemble "$here/splash" "$lnf" splash
assemble "$here/lockscreen" "$shell" lockscreen

# Splash: ksplashrc [KSplash] Theme.
write_key ksplashrc KSplash Engine KSplashQML
write_key ksplashrc KSplash Theme console-select

# Lock screen: since Plasma 6.5 kscreenlocker takes its lock screen from the
# Plasma shell package, not from a global theme, and has no theme setting.
# The shell package name falls back to $PLASMA_DEFAULT_SHELL, so it is set for
# KWin alone (KWin starts the lock screen); plasmashell keeps its own shell.
if grep -qs '^ShellPackage=' "$conf/plasmashellrc"; then
    echo "note: plasmashellrc sets [Shell] ShellPackage, which wins over this lock screen." >&2
fi
mkdir -p "$(dirname "$dropin")"
cat > "$dropin" <<'EOF'
# Console Select: KWin starts the lock screen from this Plasma shell package
# (it holds only the lock screen; everything else falls back to org.kde.plasma.desktop).
[Service]
Environment=PLASMA_DEFAULT_SHELL=console-select.lockscreen
EOF
systemctl --user daemon-reload 2>/dev/null || true

echo "Installed. Splash: next login. Lock screen: from the next login (KWin reads it at start)."
echo "Try now:  ksplashqml --test --window console-select"
echo "          /usr/lib/kscreenlocker_greet --testing --shell console-select.lockscreen"
