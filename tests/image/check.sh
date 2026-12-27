#!/usr/bin/env bash
# Runs inside the built image.
set -euo pipefail
# shellcheck source=/dev/null
. /usr/lib/os-release
[[ $ID == studyos && $VERSION_ID == 45 ]]
rpm -q studyos-branding plasma-workspace bootc
test -s /usr/share/wallpapers/StudyOS/contents/images/1920x1080.png
systemctl is-enabled firewalld.service studyos-label-home.service
rpm -q generic-logos plasma-desktop firefox NetworkManager
left=$(rpm -qa --qf '%{NAME}\n' | grep -E '^fedora-(logos|release|release-notes)(-|$)' || true)
[[ -z $left ]] || { echo "Fedora-branded packages remain: $left" >&2; exit 1; }
grep -q '^SELINUX=enforcing' /etc/selinux/config
echo "image checks passed"
