# Building milestone 1

Use a disposable Fedora 45 VM: 4+ CPUs, 8+ GB RAM, 80+ GB disk (starting
estimates). Do not run these steps on your main system.

    sudo dnf install git just podman skopeo ShellCheck qemu-kvm edk2-ovmf
    just lint
    just pin            # then commit image/base.env
    just build
    just test-image
    export STUDYOS_TEST_PASSWORD=choose-a-throwaway
    just disk
    just run-vm         # needs nested virtualisation; or copy the qcow2 out

Log in as `tester`, get this repository into the VM and run
`tests/vm/verify-m1.sh`. The disk holds a test password: never publish it.

## Record the results

Note the base digests, the image-builder image digest
(`sudo podman images --digests`), the Plasma version and each PASS or FAIL.

## Milestone 1 is done when

- [ ] CI builds from a clean checkout
- [ ] Base images are pinned by digest
- [ ] The VM disk boots and Plasma logs in
- [ ] `bootc status` shows the StudyOS image
- [ ] `verify-m1.sh` passes, with SELinux enforcing
- [ ] The wallpaper appears for a new user

## Known unknowns

- Whether Kinoite's `dnf`, the unsigned local RPM install and
  `bootc container lint` behave as written on Fedora 45.
- Whether the changed `ID` upsets anything, including the installer in M2.
- `image-builder-cli` is not pinned yet. Set `IMAGE_BUILDER` to a digest
  after the first good build.
