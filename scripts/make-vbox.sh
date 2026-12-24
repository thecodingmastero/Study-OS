#!/usr/bin/env bash
# Build a test disk for VirtualBox. Run inside the builder VM.
set -euo pipefail
image=$1 builder=$2

free=$(df -BG --output=avail . | tail -1 | tr -dc '0-9')
(( free >= 30 )) || { echo "only ${free}G free; free up space first (need about 30G)" >&2; exit 1; }

if [[ -z ${STUDYOS_TEST_PASSWORD:-} ]]; then
    read -rsp "Password for the test user 'tester': " first; echo
    read -rsp "Type it again: " second; echo
    [[ $first == "$second" ]] || { echo "passwords do not match" >&2; exit 1; }
    export STUDYOS_TEST_PASSWORD=$first
fi

mkdir -p output
marker=$(mktemp); trap 'rm -f "$marker"' EXIT
bash scripts/make-disk.sh "$image" "$builder"

qcow=$(find output -name '*.qcow2' -newer "$marker" | head -1)
[[ -n $qcow ]] || { echo "no new disk was produced" >&2; exit 1; }

# A new name each time, so VirtualBox never sees two disks at one path.
vdi="studyos-$(date +%m%d-%H%M%S).vdi"
qemu-img convert -p -O vdi "$qcow" "output/$vdi"

cat <<EOT

Done. Log in as: tester, with the password you just chose.

On your desktop, with StudyOS_boot powered off:

scp -P 2222 root@127.0.0.1:$PWD/output/$vdi ~/ && VBoxManage storageattach StudyOS_boot --storagectl SATA --port 0 --device 0 --type hdd --medium ~/$vdi
EOT
