#!/usr/bin/env bash
# Print where to pull a pinned base image from: upstream if it still has the
# digest, otherwise our mirror. Usage: base-image.sh REF MIRROR_REPO
set -euo pipefail
ref=$1 mirror=$2
if [[ $ref != *@sha256:* ]]; then echo "$ref"; exit; fi
digest=${ref#*@}
name=${ref%@*}
name=${name%:*}
if sudo podman image exists "$name@$digest" ||
   skopeo inspect --raw "docker://$name@$digest" >/dev/null 2>&1; then
    echo "$ref"
else
    echo "upstream no longer has $ref; using the mirror" >&2
    echo "$mirror@$digest"
fi
