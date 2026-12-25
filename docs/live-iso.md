# Milestone 2: one ISO to try and install

    just build && just live

Boots to a Plasma live session with an "Install StudyOS" launcher.
`just iso` still builds the separate installer, which is known to work.

## Done when

- [x] Live session: no password prompt, wallpaper, Firefox, shutdown
- [ ] "Install StudyOS" opens the installer
- [ ] It installs to the blank disk with no internet
- [ ] With the ISO ejected, the installed system passes `verify-m1.sh`

## Known limits

- Installing from the live session is untested.
- SELinux is permissive in the live session only.
- Anaconda's bootc support does not cover multi-disk setups or arbitrary
  mount points.
