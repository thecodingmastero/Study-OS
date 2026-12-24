#!/usr/bin/env bash
# What lorax normally does so Anaconda can run. Adapted from the
# image-builder ISO documentation (Anaconda GTK example).
set -euo pipefail

echo "install:x:0:0:root:/root:/usr/libexec/anaconda/run-anaconda" >> /etc/passwd
echo "install::14438:0:99999:7:::" >> /etc/shadow
passwd -d root   # live installer environment only, never the installed system

mv /usr/share/anaconda/list-harddrives-stub /usr/bin/list-harddrives
for repos in /etc/yum.repos.d /usr/share/dnf5/repos.d; do
    if [[ -d $repos && ! -e /etc/anaconda.repos.d ]]; then
        mv "$repos" /etc/anaconda.repos.d
    fi
done
ln -sf /usr/lib/systemd/system/anaconda.target /etc/systemd/system/default.target
rm -f /usr/lib/systemd/system-generators/systemd-gpt-auto-generator
ln -s /usr/lib/systemd/system/anaconda-shell@.service /usr/lib/systemd/system/autovt@.service

mkdir -p /usr/lib/systemd/logind.conf.d
printf '[Login]\nReserveVT=2\n' > /usr/lib/systemd/logind.conf.d/anaconda-shell.conf

for unit in service socket; do
    mkdir -p "/etc/systemd/user/pipewire.$unit.d"
    printf '[Unit]\nConditionUser=\n' > "/etc/systemd/user/pipewire.$unit.d/allowroot.conf"
done

mkdir -p "$(realpath -m /root)"
kernel=$(find /usr/lib/modules -mindepth 1 -maxdepth 1 -printf '%f\n' | sort -V | tail -1)
DRACUT_NO_XATTR=1 dracut --force --zstd --reproducible --no-hostonly \
    --add anaconda "/usr/lib/modules/$kernel/initramfs.img" "$kernel"
