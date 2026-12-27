#!/usr/bin/env bash
# Keep our own copy of each pinned base image, with the same digest.
# Needs `sudo podman login ghcr.io` first.
set -euo pipefail
file=$1 mirror=$2
for key in BASE_IMAGE RPM_BUILDER_IMAGE; do
    ref=$(sed -n "s/^${key}=//p" "$file")
    [[ $ref == *@sha256:* ]] || { echo "$key is not pinned" >&2; exit 1; }
    digest=${ref#*@}
    name=${ref%@*}
    name=${name%:*}
    tag="${key,,}-${digest:7:12}"
    if sudo skopeo inspect --raw "docker://$mirror:$tag" >/dev/null 2>&1; then
        echo "$tag already mirrored"
        continue
    fi
    sudo skopeo copy --all --preserve-digests --retry-times 3 \
        "docker://$name@$digest" "docker://$mirror:$tag"
done
