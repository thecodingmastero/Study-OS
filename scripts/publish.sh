#!/usr/bin/env bash
# Push a tested image as :VERSION and :testing. Not signed yet.
set -euo pipefail
image=$1 repo=$2 version=$3
for tag in "$version" testing; do
    sudo podman push --retry 3 "$image" "docker://$repo:$tag"
done
