#!/usr/bin/env bash
# Push a tested image as :VERSION and :testing. Not signed yet.
set -euo pipefail
image=$1 repo=$2 version=$3
for tag in "$version" testing; do
    # Retried by hand: `podman push --retry` is missing from Ubuntu 24.04.
    for attempt in 1 2 3; do
        sudo podman push "$image" "docker://$repo:$tag" && break
        if (( attempt == 3 )); then echo "push of $tag failed" >&2; exit 1; fi
        sleep $(( attempt * 15 ))
    done
done
