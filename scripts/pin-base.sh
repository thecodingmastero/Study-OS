#!/usr/bin/env bash
# Pin each base image to what its tag points at now. Safe to run again to
# refresh: the tag is kept beside the digest (repo:tag@sha256:...).
set -euo pipefail
file=${1:?usage: pin-base.sh base.env}
version=$(sed -n 's/^FEDORA_VERSION=//p' "$file")
for key in BASE_IMAGE RPM_BUILDER_IMAGE; do
    ref=$(sed -n "s/^${key}=//p" "$file")
    ref=${ref%@sha256:*}
    # Older pins dropped the tag; it was always the Fedora version.
    [[ ${ref##*/} == *:* ]] || ref="$ref:$version"
    digest=$(skopeo inspect --format '{{.Digest}}' "docker://$ref")
    [[ $digest == sha256:* ]] || { echo "no digest for $ref" >&2; exit 1; }
    sed -i "s|^${key}=.*|${key}=${ref}@${digest}|" "$file"
    echo "$key -> $ref@$digest"
done
