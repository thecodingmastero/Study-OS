set shell := ["bash", "-euo", "pipefail", "-c"]

image := "localhost/studyos:dev"
image_builder := env_var_or_default("IMAGE_BUILDER", "ghcr.io/osbuild/image-builder-cli:latest")

default:
    @just --list

# Static checks; no containers needed
lint:
    tests/static/run.sh

# Replace base image tags with digests (needs skopeo)
pin:
    scripts/pin-base.sh image/base.env

# Build the OS image into root's container storage
build:
    source image/base.env; \
    sudo podman build -f image/Containerfile -t {{image}} \
      --build-arg BASE_IMAGE="$BASE_IMAGE" \
      --build-arg RPM_BUILDER_IMAGE="$RPM_BUILDER_IMAGE" .

# Check the built image
test-image:
    sudo podman run --rm -v "$PWD/tests/image:/t:ro,Z" {{image}} bash /t/check.sh

# Make a test VM disk (set STUDYOS_TEST_PASSWORD first)
disk:
    scripts/make-disk.sh {{image}} {{image_builder}}

# Boot the newest test disk with UEFI
run-vm:
    scripts/run-vm.sh

# Make a VirtualBox disk and print the command that installs it
vbox:
    bash scripts/make-vbox.sh {{image}} {{image_builder}}

# Make the install ISO (run `just build` first)
iso:
    bash scripts/make-iso.sh {{image}} {{image_builder}}

# Make the Try StudyOS live ISO (run `just build` first)
live:
    bash scripts/make-live.sh {{image}} {{image_builder}}
