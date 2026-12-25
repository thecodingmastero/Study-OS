#!/usr/bin/env bash
# Runs inside the built image.
set -euo pipefail
# shellcheck source=/dev/null
. /usr/lib/os-release
[[ $ID == studyos && $VERSION_ID == 45 ]]
rpm -q studyos-branding plasma-workspace bootc
test -s /usr/share/wallpapers/StudyOS/contents/images/1920x1080.png
systemctl is-enabled firewalld.service studyos-label-home.service
grep -q '^SELINUX=enforcing' /etc/selinux/config
echo "image checks passed"
