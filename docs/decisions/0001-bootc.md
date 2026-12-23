# 0001: Image-based StudyOS with bootc

Status: approved, December 2026.

Fedora Kinoite 45 is the base. Atomic updates and rollback are worth the cost:
users add software with Flatpak or containers, not `dnf install`.
Students are the first audience. Fallback if the ISO cannot be built: a
traditional Fedora KDE image with Kickstart and livemedia-creator.
