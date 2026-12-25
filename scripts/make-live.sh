#!/usr/bin/env bash
# Build the Try StudyOS live ISO. Run inside the builder VM, after `just build`.
set -euo pipefail
image=$1 builder=$2
live=localhost/studyos-live:dev

free=$(df -BG --output=avail . | tail -1 | tr -dc '0-9')
(( free >= 40 )) || { echo "only ${free}G free; need about 40G" >&2; exit 1; }
sudo podman image exists "$image" || { echo "run: just build" >&2; exit 1; }

sudo podman build -f iso/live/Containerfile -t "$live" \
    --build-arg STUDYOS_IMAGE="$image" .

mkdir -p output
marker=$(mktemp); trap 'rm -f "$marker"' EXIT
sudo podman run --rm --privileged --pull=newer \
    --security-opt label=type:unconfined_t \
    -v "$PWD/output:/output" \
    -v /var/lib/containers/storage:/var/lib/containers/storage \
    "$builder" build --output-dir /output \
    --bootc-ref "$live" --bootc-default-fs btrfs generic-iso

built=$(find output -name '*.iso' -newer "$marker" | head -1)
[[ -n $built ]] || { echo "no ISO was produced" >&2; exit 1; }
name="studyos-live-$(date +%m%d-%H%M%S).iso"
mv "$built" "output/$name"

cat <<EOT

Built output/$name

Paste into a terminal on your desktop. The test VM has no hard disk:

scp -P 2222 root@127.0.0.1:$PWD/output/$name ~/ &&
VBoxManage createvm --name StudyOS_live --ostype Fedora_64 --register &&
VBoxManage modifyvm StudyOS_live --firmware efi --memory 6144 --cpus 4 --graphicscontroller vmsvga --vram 128 --nic1 nat &&
VBoxManage storagectl StudyOS_live --name SATA --add sata &&
VBoxManage storageattach StudyOS_live --storagectl SATA --port 0 --device 0 --type dvddrive --medium ~/$name &&
VBoxManage startvm StudyOS_live
EOT
