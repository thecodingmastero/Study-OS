#!/usr/bin/env bash
# Build every StudyOS RPM. Usage: build.sh PACKAGES_DIR OUTPUT_DIR
set -euo pipefail
src=$(realpath "$1"); out=$(realpath -m "$2")
top=$(mktemp -d)
mkdir -p "$out"
for spec in "$src"/*/*.spec; do
    rpmbuild -bb "$spec" --define "_topdir $top" \
        --define "_sourcedir $(dirname "$spec")" --define "_rpmdir $out"
done
find "$out" -mindepth 2 -name '*.rpm' -exec mv -t "$out" {} +
find "$out" -mindepth 1 -type d -empty -delete
rm -rf "$top"
