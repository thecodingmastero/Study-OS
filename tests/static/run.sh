#!/usr/bin/env bash
set -euo pipefail
cd "$(dirname "$0")/../.."
shellcheck iso/*.sh scripts/*.sh packages/rpm/*.sh tests/*/*.sh
python3 -m json.tool packages/studyos-branding/metadata.json >/dev/null

t=$(mktemp); trap 'rm -f "$t"' EXIT
printf '%s\n' 'NAME="Fedora Linux"' 'ID=fedora' 'VERSION_ID=45' \
    'VARIANT_ID=kinoite' 'BUG_REPORT_URL="x"' > "$t"
bash scripts/set-os-release.sh "$t" 9.9.9
for want in 'ID=studyos' 'ID_LIKE="fedora"' 'VERSION_ID=45' 'PRETTY_NAME="StudyOS 9.9.9"'; do
    grep -qxF "$want" "$t" || { echo "missing: $want" >&2; exit 1; }
done
if grep -Eq 'Fedora Linux|kinoite|BUG_REPORT_URL' "$t"; then
    echo "upstream identity left behind" >&2; exit 1
fi
echo "static checks passed"
