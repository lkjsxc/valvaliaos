---
title: Install ValvaliaOS in QEMU
description: Build the ISO, install it on a virtual disk and start the system
---

# Install ValvaliaOS in QEMU

Use a **disposable virtual disk only**. This installer writes a raw disk
layout for QEMU with SeaBIOS or [OVMF](setup.html#use-uefi). Keep physical drives and existing disk
images disconnected.

This guide installs the console system. There is also a [ready-made ISO](release.html) with the default selection.
To apply edits while the console runs, [make a live disk](apply.html)
or [install it from a CD](console-iso.html) on a 128 MiB disk.
For a desktop, see [Install KDE Plasma](installed.html).

## Build the ISO

[Set up the compiler and paths](setup.html) first. In the repository, run the
check with a file name to keep the ISO after the tests pass.

```sh
./check --iso target/installer.iso
```

The output path must be new. The check builds both generations,
installs them twice on empty disks and checks that the disks match.
It removes the virtual CD before booting. The default selection runs 13
disk boots, including recovery checks on copies and a return to the previous system. The ISO you keep contains the Linux kernel you supplied.
The check also [saves the build](storage.html), so that you can restore this ISO later.

## Install on a fresh disk

Run these commands in Bash. Keep the same shell open for the next step.
The first command creates a new file under `target`.

```sh
disk=$(mktemp target/disk.XXXXXXXX) && truncate -s 32M "$disk"
boot_valvalia() {
    "${VALVALIA_QEMU:-qemu-system-x86_64}" \
        -no-user-config -nodefaults -accel tcg -cpu max -smp 1 -m 512M \
        -display none -serial mon:stdio -no-reboot \
        -device virtio-scsi-pci,id=scsi \
        -drive "if=none,id=system,format=raw,cache=writeback,file=$disk" \
        -device scsi-hd,bus=scsi.0,drive=system,bootindex=2 "$@"
}
boot_valvalia -nic none \
    -drive if=none,id=cd,format=raw,media=cdrom,readonly=on,file=target/installer.iso \
    -device ide-cd,drive=cd,bootindex=1
```

At the serial prompt, type `install` and press Enter. The installer
checks the size and scans the entire disk for nonzero bytes before
opening it for writing. It syncs the kernel, all archives and the data
marker, then writes and syncs the boot sector. Wait for this line.

```text
valvalia: installed v1 and v2
```

Press **Ctrl+A**, then **X** to exit QEMU.

## Boot without the CD

Run the same function with a network option instead of the CD.

```sh
boot_valvalia -nic user,model=virtio-net-pci
```

To stay offline, use `-nic none`. The console then opens about 12 seconds later, because Linux waits for a
network card. The [network guide](network.html) lists what the kernel
needs. Without it the system is offline.

The disk supplies the loader, kernel, command line and initramfs.
The viewer tries a forbidden write and the editor completes an allowed
one. After these service checks, look for the initial four records.

```text
valvalia: v1 editor acknowledged and stopped
valvalia: v1 records 1a0Z
```

## Use the console

After the service checks, version 1 opens a console on the serial port.
Type `help` for the commands. The [console guide](console.html) shows how
to keep notes, change the settings and move your home to a new installation.

Press **Ctrl+A**, then **X** to stop the VM.

## What gets installed

The disk holds a boot loader, the kernel, version 1 and version 2 of the current system, the
[previous system](rollback.html) and your saved files. [From description to disk](design.html#the-disk) shows the declaration and
the position of each part. The tests cover BIOS and UEFI in QEMU. See
[what is not proven](limits.html).
