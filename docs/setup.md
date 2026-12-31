---
title: Set up and run the check
description: Get the source and compiler, then build ValvaliaOS and test it in QEMU
---

# Set up and run the check

The check builds ValvaliaOS, installs it on temporary virtual disks and tests it
in QEMU. It removes those disks when it ends.

## What you need

- x86-64 Linux with Git, Bash, gzip, GNU binutils and GNU coreutils
- `qemu-system-x86_64` with SeaBIOS or OVMF. The test uses QEMU 8.2.2.
- A readable x86-64 Linux kernel image (bzImage). Initramfs, serial console, VirtIO PCI,
  VirtIO SCSI and SCSI disk support must be built in. The test uses the Ubuntu kernel
  6.8.0-151-generic. A guest with a network needs [more kernel options](network.html#prepare-a-kernel).

## Get the source and compiler

These commands build the exact version of the valvalia compiler that the check
accepts.

```sh
git clone https://github.com/lkjsxc/valvaliaos.git
cd valvaliaos
git init target/valvalia
git -C target/valvalia fetch --depth=1 https://github.com/lkjsxc/valvalia.git 87425776e8f31e7b61490e3d5f399c068014e1be
git -C target/valvalia checkout --detach FETCH_HEAD
sh target/valvalia/tools/bootstrap.sh
```

## Set the paths

Run these commands in the repository. The other guides need both variables, so set
them again in each new shell. If your kernel is somewhere else, change the second path.

```sh
export VALVALIA_COMPILER="$PWD/target/valvalia/target/valvalia"
export VALVALIA_KERNEL="/boot/vmlinuz-$(uname -r)"
```

## Use UEFI

Skip this step for SeaBIOS. To use UEFI, choose an x86-64 kernel with `CONFIG_EFI_STUB=y`
and install OVMF. The [example kernel](network.html#prepare-a-kernel) works with both.
Adjust the directory below if your OVMF files are elsewhere.

```sh
cat >target/qemu-uefi <<'EOF'
#!/bin/sh
dir=/usr/share/OVMF
exec qemu-system-x86_64 \
    -drive "if=pflash,unit=0,format=raw,readonly=on,file=$dir/OVMF_CODE_4M.fd" \
    -drive "if=pflash,unit=1,format=raw,snapshot=on,file=$dir/OVMF_VARS_4M.fd" "$@"
EOF
chmod +x target/qemu-uefi
export VALVALIA_QEMU="$PWD/target/qemu-uefi"
```

This starts every VM with fresh firmware settings. Look for `valvalia: UEFI slot 1`
on the first start. Run `unset VALVALIA_QEMU` to return to SeaBIOS.

## Run the check

```sh
./check
```

A successful check ends with `2/2 interruptions, 13/13 disk boots`. On every boot
from disk it looks for these lines in order.

```text
valvalia: init pid 1
valvalia: viewer started as guest
valvalia: editor started as author
viewer guest notes ro
valvalia: read 0, write denied, still 0
valvalia: reaped editor 137, restarted editor, viewer still running
editor author notes rw
valvalia: read 0, write accepted, now 1
valvalia: reader saw 1, both children exited 0
```

The viewer may only read the shared note, so its write is denied. Init stops the first
editor on purpose and starts another. Status 137 records that stop.
[From description to disk](design.html#what-init-does-at-each-start) explains each line.

## Options

| Setting | Effect |
|---|---|
| `./check --iso FILE` | Writes the tested ISO to a new file and [keeps the build](storage.html) |
| `./check --live FILE` | Writes a [console disk for live changes](apply.html) to a new file |
| `./check --live-iso FILE` | Writes a [live console installer](console-iso.html) to a new ISO file |
| `./check --power` | Also [stops QEMU during the upgrade and again during recovery](upgrades.html#stop-before-each-write) |
| `./check --fetch` | Downloads the [declared programs](tools.html) and checks their digests |
| `./check --fetch jq` | Caches jq for the next live disk. Use `sort` or `wc` for BusyBox. |
| `./check --space` | Shows the saved builds and their size |
| `./check --clean` | Removes builds over the declared number now |
| `./check --restore NUMBER FILE` | Writes a saved ISO to a new file |
| `VALVALIA_QEMU` | Path of another QEMU program |
| `VALVALIA_BOOT_TIMEOUT` | Seconds allowed for each boot. The default is 180. |

## If the check fails

The check ends with `System check failed` and an exit status. The lines above it show
the step that failed.

| Message | What to do |
|---|---|
| `Unexpected valvalia compiler` | Build the compiler with the commands on this page. |
| `Set VALVALIA_COMPILER` or `Set VALVALIA_KERNEL` | Set the paths again in this shell. |
| `missing guest output` | The guest stopped or was too slow. Check the kernel options, then allow more time. |
| `Another ./check is using target/store` | Wait until the other run has finished. |
| `Selection refused` | Correct the listed fields in [your selection](declaration.html#when-a-selection-is-refused). |
