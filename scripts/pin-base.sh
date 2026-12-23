#!/usr/bin/env bash
set -euo pipefail
file=${1:?usage: pin-base.sh base.env}
for key in BASE_IMAGE RPM_BUILDER_IMAGE; do
    ref=$(sed -n "s/^${key}=//p" "$file")
    if [[ $ref == *@sha256:* ]]; then echo "$key already pinned"; continue; fi
    digest=$(skopeo inspect --format '{{.Digest}}' "docker://$ref")
    [[ $digest == sha256:* ]] || { echo "no digest for $ref" >&2; exit 1; }
    sed -i "s|^${key}=.*|${key}=${ref%:*}@${digest}|" "$file"
    echo "$key -> $digest"
done
