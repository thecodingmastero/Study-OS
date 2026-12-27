# StudyOS

An image-based (bootc) Linux distribution for students, built on Fedora Kinoite 45.

**Status: milestone 1, unbuilt.** The files pass static checks. The OS image has
not yet been built or booted.

| Path | Contents |
|---|---|
| `image/` | Containerfile and base image references |
| `packages/` | StudyOS RPMs |
| `scripts/` | Build and VM helpers |
| `tests/` | Static, image and VM checks |
| `docs/` | Build guide and decisions |

Start with [docs/build.md](docs/build.md).

StudyOS's own code and artwork are licensed GPL-3.0-or-later (see `LICENSE`).
Fedora, KDE and other components keep their own licences. StudyOS is not
endorsed by or affiliated with the Fedora Project.
