#!/usr/bin/env bash
# Run inside the builder VM, never on your main system.
set -euo pipefail
image=$1 builder=$2
pass=${STUDYOS_TEST_PASSWORD:?export a throwaway password first}
[[ $pass =~ ^[A-Za-z0-9_-]+$ ]] || { echo "use letters, digits, _ or -" >&2; exit 1; }

mkdir -p output
bp=output/blueprint.toml
(umask 077; cat > "$bp" <<EOT
[[customizations.user]]
name = "tester"
password = "$pass"
groups = ["wheel"]
EOT
)
trap 'rm -f "$bp"' EXIT

sudo podman run --rm --privileged --pull=newer \
    --security-opt label=type:unconfined_t \
    -v "$PWD/$bp:/blueprint.toml:ro" \
    -v "$PWD/output:/output" \
    -v /var/lib/containers/storage:/var/lib/containers/storage \
    "$builder" build \
    --blueprint /blueprint.toml --output-dir /output \
    --bootc-ref "$image" --bootc-default-fs btrfs qcow2
