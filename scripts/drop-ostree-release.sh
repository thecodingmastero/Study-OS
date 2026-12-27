#!/usr/bin/env bash
# fedora-release-ostree-desktop must go (Remix rules), but it carries the
# rpm-ostree polkit rules and no generic package replaces it. Keep its
# configuration files (MIT licensed) and remove the package.
set -euo pipefail
pkg=fedora-release-ostree-desktop
rpm -q "$pkg" >/dev/null || exit 0

keep=$(mktemp -d)
rpm -ql "$pkg" | while read -r f; do
    case $f in /usr/share/licenses/*|/usr/share/doc/*) continue ;; esac
    if [[ -f $f || -L $f ]]; then
        cp -a --parents "$f" "$keep"
        echo "keeping $f"
    fi
done
dnf -y remove --no-autoremove "$pkg"
cp -a "$keep"/. /
rm -rf "$keep"
