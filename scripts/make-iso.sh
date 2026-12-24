#!/usr/bin/env bash
# Build the StudyOS install ISO. Run inside the builder VM, after `just build`.
set -euo pipefail
image=$1 builder=$2
installer=localhost/studyos-installer:dev

free=$(df -BG --output=avail . | tail -1 | tr -dc '0-9')
(( free >= 40 )) || { echo "only ${free}G free; need about 40G" >&2; exit 1; }
sudo podman image exists "$image" || { echo "run: just build" >&2; exit 1; }

sudo podman build -f iso/Containerfile -t "$installer" .

mkdir -p output
marker=$(mktemp); trap 'rm -f "$marker"' EXIT
sudo podman run --rm --privileged --pull=newer \
    --security-opt label=type:unconfined_t \
    -v "$PWD/output:/output" \
    -v /var/lib/containers/storage:/var/lib/containers/storage \
    "$builder" build --output-dir /output \
    --bootc-ref "$installer" --bootc-installer-payload-ref "$image" \
    --bootc-default-fs btrfs generic-iso

built=$(find output -name '*.iso' -newer "$marker" | head -1)
[[ -n $built ]] || { echo "no ISO was produced" >&2; exit 1; }
name="studyos-$(date +%m%d-%H%M%S).iso"
mv "$built" "output/$name"
(cd output && sha256sum "$name" > "$name.sha256")

cat <<EOT

Built output/$name

Paste into a terminal on your desktop. It copies the ISO and creates an empty
test VM with its network card on an isolated internal network, to prove the install works offline:

scp -P 2222 root@127.0.0.1:$PWD/output/$name ~/ &&
VBoxManage createvm --name StudyOS_install --ostype Fedora_64 --register &&
VBoxManage modifyvm StudyOS_install --firmware efi --memory 6144 --cpus 4 --graphicscontroller vmsvga --vram 128 --nic1 intnet &&
VBoxManage createmedium disk --filename ~/StudyOS_install.vdi --size 61440 &&
VBoxManage storagectl StudyOS_install --name SATA --add sata &&
VBoxManage storageattach StudyOS_install --storagectl SATA --port 0 --device 0 --type hdd --medium ~/StudyOS_install.vdi &&
VBoxManage storageattach StudyOS_install --storagectl SATA --port 1 --device 0 --type dvddrive --medium ~/$name &&
VBoxManage startvm StudyOS_install
EOT
