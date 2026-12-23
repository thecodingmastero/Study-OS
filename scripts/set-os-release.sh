#!/usr/bin/env bash
# Give the image its own identity. VERSION_ID stays the Fedora release, and
# ID_LIKE=fedora lets tools such as image-builder find matching definitions.
set -euo pipefail

file=${1:?usage: set-os-release.sh FILE VERSION}
version=${2:?usage: set-os-release.sh FILE VERSION}
grep -q '^VERSION_ID=' "$file" || { echo "no VERSION_ID in $file" >&2; exit 1; }

drop='NAME|PRETTY_NAME|ID|ID_LIKE|VARIANT|VARIANT_ID|DEFAULT_HOSTNAME|LOGO'
drop+='|HOME_URL|DOCUMENTATION_URL|SUPPORT_URL|BUG_REPORT_URL|CPE_NAME'
drop+='|REDHAT_[A-Z_]+|IMAGE_ID|IMAGE_VERSION'

tmp=$(mktemp)
grep -Ev "^(${drop})=" "$file" > "$tmp"
cat >> "$tmp" <<EOT
NAME="StudyOS"
ID=studyos
ID_LIKE="fedora"
PRETTY_NAME="StudyOS ${version}"
DEFAULT_HOSTNAME="studyos"
IMAGE_ID=studyos
IMAGE_VERSION="${version}"
EOT
cat "$tmp" > "$file"
rm -f "$tmp"
