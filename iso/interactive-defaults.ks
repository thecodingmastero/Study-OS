# Install the StudyOS image stored on the ISO. Disk and user stay interactive.
# target-imgref is where installed systems look for updates.
bootc --source-imgref containers-storage:localhost/studyos:dev --target-imgref ghcr.io/thecodingmastero/study-os:testing

# The installer boots permissive (see iso.yaml). The installed system must not.
selinux --enforcing

%post --erroronfail
# composefs cannot remount /, so an fstab line for it makes
# systemd-remount-fs fail on every boot. The initramfs mounts root from kargs.
sed -i -E '\|^[^#[:space:]]+[[:space:]]+/[[:space:]]|d' /etc/fstab

# The installer writes files without correct SELinux labels. setfiles applies
# the installed system's policy even though the installer is permissive.
setfiles -F /etc/selinux/targeted/contexts/files/file_contexts /etc /var
%end
