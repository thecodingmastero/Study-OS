# Releases and updates

Each push to `main` builds, tests and publishes
`ghcr.io/thecodingmastero/study-os:testing` and a version tag. Images are
**not signed yet**, so this channel is for test machines only.

Move an existing test install onto the channel once:

    sudo bootc switch ghcr.io/thecodingmastero/study-os:testing

Then `sudo bootc upgrade`, reboot, and `sudo bootc rollback` to go back.

The published OS image uses generic logo and release packages. The ISO
installer environment has not been rebranded: do not distribute ISOs yet.
