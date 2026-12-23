#!/usr/bin/env bash
# Needs qemu-kvm and edk2-ovmf, plus /dev/kvm (nested virtualisation in a VM).
set -euo pipefail
disk=$(find output -name '*.qcow2' -printf '%T@ %p\n' | sort -rn | head -1 | cut -d' ' -f2-)
[[ -n $disk ]] || { echo "no disk found; run: just disk" >&2; exit 1; }
[[ -f output/vars.fd ]] || cp /usr/share/edk2/ovmf/OVMF_VARS.fd output/vars.fd
# -snapshot discards changes, so every boot starts from the built disk.
exec qemu-system-x86_64 -enable-kvm -cpu host -smp 4 -m 6G -snapshot \
    -drive if=pflash,format=raw,readonly=on,file=/usr/share/edk2/ovmf/OVMF_CODE.fd \
    -drive if=pflash,format=raw,file=output/vars.fd \
    -drive "file=$disk,if=virtio,format=qcow2" \
    -device virtio-vga -display gtk -nic user,model=virtio-net-pci
