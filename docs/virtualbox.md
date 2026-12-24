# Testing with VirtualBox

Two VMs: a headless builder, and `StudyOS_boot` (EFI enabled) for testing.
Do not use `just run-vm` here: nested virtualisation can freeze VirtualBox.

## Once

Forward host port 2222 to guest port 22 on the builder. Work over SSH from
your desktop terminal, so that copy and paste work:

    ssh -p 2222 root@127.0.0.1

Use an SSH key, and keep root password login disabled.

## Each time

    cd ~/Study-OS
    just build && just vbox

Then run the command it prints on your desktop, and start `StudyOS_boot`.
