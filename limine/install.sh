#!/bin/bash
# SPDX-License-Identifier: GPL-3.0-or-later
# Give the Limine boot menu the Console Select look.
#
#   sudo limine/install.sh                 install
#   sudo limine/install.sh --uninstall     remove again
#   ... --conf /path/to/limine.conf        use another config file
#
# Only the global options at the top of limine.conf are touched; everything
# from the first boot entry on is left byte for byte as it was (the script
# checks this and restores the backup otherwise). A dated backup is written
# next to limine.conf first. Options that the theme sets and that were
# already present are commented out with a "#console-select: " prefix and
# restored by --uninstall. The theme's own lines sit between two marker
# comments, so kernel updates (limine-entry-tool / limine-mkinitcpio, which
# rewrite boot entries) keep them.
set -eu

here=$(cd "$(dirname "$0")" && pwd)
action=install
conf=
while [ $# -gt 0 ]; do
    case $1 in
        --uninstall) action=uninstall ;;
        --conf) conf=${2:?--conf needs a path}; shift ;;
        *) echo "unknown option: $1" >&2; exit 2 ;;
    esac
    shift
done
[ "$(id -u)" = 0 ] || { echo "run as root (sudo)" >&2; exit 1; }

# The ESP the CachyOS limine tooling uses.
esp=
for f in /etc/limine-entry-tool.conf /etc/default/limine; do
    [ -f "$f" ] || continue
    v=$(sed -n 's/^[[:space:]]*ESP_PATH=["'\'']\{0,1\}\([^"'\'']*\)["'\'']\{0,1\}[[:space:]]*$/\1/p' "$f" | tail -n1)
    [ -n "$v" ] && esp=$v
done
if [ -z "$conf" ]; then
    for d in "$esp" /boot /efi /boot/efi; do
        [ -n "$d" ] && [ -f "$d/limine.conf" ] && { conf=$d/limine.conf; break; }
    done
fi
[ -n "$conf" ] && [ -f "$conf" ] || { echo "limine.conf not found (use --conf)" >&2; exit 1; }
espdir=$(dirname "$conf")
# boot():/ is the root of the partition holding limine.conf.
esp=$(findmnt -n -o TARGET -T "$conf" 2>/dev/null || dirname "$conf")

# Limine on EFI reads <EFI app dir>/limine.conf before /limine.conf: warn if
# one of those would shadow the file being edited.
for c in "$esp/EFI/limine/limine.conf" "$esp/EFI/BOOT/limine.conf"; do
    if [ -f "$c" ] && [ "$(readlink -f "$c")" != "$(readlink -f "$conf")" ]; then
        echo "warning: $c exists and Limine may read it instead of $conf" >&2
    fi
done

begin='# >>> console-select (managed by sddm-console-select/limine/install.sh)'
end='# <<< console-select'
keys=$(sed -n 's/^\([a-z_]*\):.*/\1/p' "$here/console-select.conf" | tr '\n' ' ')

backup="$conf.console-select-$(date +%Y%m%d-%H%M%S).bak"
cp -p -- "$conf" "$backup"
echo "backup: $backup"

tmp=$(mktemp "$espdir/.limine.conf.XXXXXX")
trap 'rm -f "$tmp"' EXIT

# Split point: the first menu entry (a line starting with "/").
first=$(grep -n '^[[:space:]]*/' "$conf" | head -n1 | cut -d: -f1 || true)
total=$(wc -l <"$conf")
if [ -z "$first" ]; then head_n=$total; else head_n=$((first - 1)); fi

head -n "$head_n" "$conf" | awk -v keys="$keys" -v begin="$begin" -v end="$end" \
    -v action="$action" -v snippet="$here/console-select.conf" '
    BEGIN { n = split(keys, k, " "); for (i = 1; i <= n; i++) ours[k[i]] = 1 }
    $0 == begin { skip = 1; next }
    $0 == end   { skip = 0; ended = 1; next }
    skip { next }
    ended && $0 == "" { ended = 0; next }   # the blank line the block adds
    { ended = 0 }
    /^#console-select: / {
        if (action == "uninstall") { sub(/^#console-select: /, ""); print; next }
        print; next
    }
    {
        line = $0
        key = tolower(line); sub(/^[[:space:]]*/, "", key)
        if (action == "install" && key ~ /^[a-z_]+[[:space:]]*:/) {
            sub(/[[:space:]]*:.*/, "", key)
            # interface_*_color is an alias of *_colour
            alias = key; gsub(/color/, "colour", alias)
            if (key in ours || alias in ours) { print "#console-select: " line; next }
        }
        print line
    }
    END {
        if (action == "install") {
            print begin
            while ((getline l < snippet) > 0) if (l !~ /^#/ && l != "") print l
            print end; print ""
        }
    }' >"$tmp"

if [ "$head_n" -lt "$total" ]; then
    tail -n +"$((head_n + 1))" "$conf" >>"$tmp"
fi

# Boot entries must be untouched.
if ! cmp -s <(tail -n +"$((head_n + 1))" "$conf") \
            <(tail -n +"$(( $(grep -n '^[[:space:]]*/' "$tmp" | head -n1 | cut -d: -f1 || echo $((total + 1))) ))" "$tmp"); then
    echo "boot entries would change; nothing written (backup kept: $backup)" >&2
    exit 1
fi

if [ "$action" = install ]; then
    install -d -m 755 "$esp/console-select"
    install -m 644 "$here/wallpaper.png" "$esp/console-select/wallpaper.png"
fi
cat "$tmp" >"$conf"
sync
if [ "$action" = uninstall ]; then
    rm -f -- "$esp/console-select/wallpaper.png"
    rmdir -- "$esp/console-select" 2>/dev/null || true
fi

# With an enrolled config hash Limine refuses an edited config until it is
# enrolled again.
enroll=no
for f in /etc/limine-entry-tool.conf /etc/default/limine; do
    [ -f "$f" ] || continue
    v=$(sed -n 's/^[[:space:]]*ENABLE_ENROLL_LIMINE_CONFIG=["'\'']\{0,1\}\([a-z]*\).*/\1/p' "$f" | tail -n1)
    [ -n "$v" ] && enroll=$v
done
if [ "$enroll" = yes ] && command -v limine-enroll-config >/dev/null; then
    limine-enroll-config
fi

echo "limine.conf ${action}ed: $conf"
