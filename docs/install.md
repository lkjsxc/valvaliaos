---
title: Install ValvaliaOS in QEMU
---

# Install ValvaliaOS in QEMU

Use a **disposable virtual disk only**. This installer writes a raw disk
layout for QEMU with SeaBIOS. Keep physical drives and existing disk
images disconnected.

## Build the ISO

Follow the [setup instructions](./#boot-a-test-guest) through the two
`export` commands. In the repository, run this command in place of
`./check` to keep the ISO after the tests pass.

```sh
./check --iso target/installer.iso
```

The output path must be new. The check builds both generations,
installs them, removes the virtual CD and boots the disk seven times.
The ISO you keep contains the Linux kernel you supplied.

## Install on a fresh disk

Run these commands in Bash. Keep the same shell open for the next step.
The first command creates a new file under `target`.

```sh
disk=$(mktemp target/disk.XXXXXXXX) && truncate -s 32M "$disk"
boot_valvalia() {
    "${VALVALIA_QEMU:-qemu-system-x86_64}" \
        -no-user-config -nodefaults -accel tcg -cpu max -smp 1 -m 512M \
        -display none -serial mon:stdio -nic none -no-reboot \
        -device virtio-scsi-pci,id=scsi \
        -drive "if=none,id=system,format=raw,cache=writeback,file=$disk" \
        -device scsi-hd,bus=scsi.0,drive=system,bootindex=2 "$@"
}
boot_valvalia \
    -drive if=none,id=cd,format=raw,media=cdrom,readonly=on,file=target/installer.iso \
    -device ide-cd,drive=cd,bootindex=1
```

At the serial prompt, type `install` and press Enter. The installer
checks the size and scans the entire disk for nonzero bytes before
opening it for writing. It syncs the kernel, both archives and the data
marker, then writes and syncs the boot sector. Wait for this line.

```text
valvalia: installed v1 and v2
```

Press **Ctrl+A**, then **X** to exit QEMU.

## Boot without the CD

Run the same function with no extra arguments.

```sh
boot_valvalia
```

The disk supplies the loader, kernel, command line and initramfs.
The viewer tries a forbidden write and the editor completes an allowed
one. After these service checks, look for the initial four records.

```text
valvalia: v1 editor acknowledged and stopped
valvalia: v1 records 1a0Z
```

Press **Ctrl+A**, then **X** to stop the VM. The file named by `$disk`
is your installed test disk. For a guided recovery test, see the
[two interrupted upgrades](./#follow-the-two-interrupted-upgrades).

## What gets installed

The [installation declaration](https://github.com/lkjsxc/valvaliaos/blob/main/src/system.vva)
names the loader and installer, the target disk and the storage formats.

```rust
pub fn installation() -> Installation {
    Installation {
        bootloader: "bios.s",
        installer: "install.vva",
        disk: DiskLayout { device: "sda", sectors: 65536, data: 63488 },
        previous: Storage::V1,
        upgrade: Storage::V2(Some(Replay::V1)),
    }
}
```

The disk uses 512-byte sectors. The loader occupies the first four,
including the generation selector in sector 1. The shared kernel and
two initramfs archives follow. The final MiB starts at sector 63488
and holds the records, snapshot and replay entry.

The [installer](https://github.com/lkjsxc/valvaliaos/blob/main/src/install.vva)
and [ISO writer](https://github.com/lkjsxc/valvaliaos/blob/main/src/iso.vva)
are written in valvalia. The [loader](https://github.com/lkjsxc/valvaliaos/blob/main/src/bios.s)
uses x86 assembly. This test covers BIOS boot in QEMU. Real hardware,
UEFI, host power loss and torn sectors remain untested.
