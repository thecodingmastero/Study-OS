#!/usr/bin/env bash
# Run inside the booted VM, after logging in to Plasma.
fail=0
check() { if "${@:2}" >/dev/null 2>&1; then echo "PASS  $1"; else echo "FAIL  $1"; fail=1; fi; }
check "StudyOS identity"   grep -qx 'ID=studyos' /etc/os-release
check "SELinux enforcing"  test "$(getenforce)" = Enforcing
check "No SELinux override" bash -c '! grep -Eq "(selinux|enforcing)=0" /proc/cmdline'
check "SELinux labels"    matchpathcon -V /etc/passwd /etc/shadow /etc/.pwd.lock "/var/home/$USER"
check "Wayland session"    test "${XDG_SESSION_TYPE:-}" = wayland
check "Login manager"      systemctl is-active display-manager.service
check "Firewall"           systemctl is-active firewalld.service
check "No failed units"    test -z "$(systemctl --failed --no-legend)"
echo; systemctl --failed --no-legend; getenforce; cat /proc/cmdline
plasmashell --version; sudo bootc status
exit $fail
