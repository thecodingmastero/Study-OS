# Milestone 2: install ISO

    just build && just iso

`just iso` prints the commands that create an empty VirtualBox VM and boot it.
Choose the virtual disk, create a user and install. Then power off, eject the
ISO and boot from the disk:

    VBoxManage storageattach StudyOS_install --storagectl SATA --port 1 --device 0 --type dvddrive --medium emptydrive

For a later ISO, attach it to the same VM on port 1 instead of creating a new one.

## Done when

- [ ] The ISO boots to the installer
- [ ] It installs to the blank disk with no network
- [ ] The installed system boots to Plasma as the new user
- [ ] `tests/vm/verify-m1.sh` passes on it
- [ ] A "Try StudyOS" live entry boots (part 2, not written yet)

## Known issues

- The installer refuses to start on a machine with no network device at all.
- `NetworkManager-wait-online.service` can fail with no connection.

- The installer can leave the new home folder mislabelled.
  `studyos-label-home.service` corrects it on first boot.

## Known unknowns

- Untested on Fedora 45.
- image-builder's docs warn that `systemd-remount-fs.service` can fail on
  systems installed this way, which would fail the "no failed units" check.
- The installer base image is not pinned yet.
- Updates have no source until milestone 3.
