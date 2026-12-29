---
title: Set up and run the check
description: Get the source and compiler, then build ValvaliaOS and test it in QEMU
---

# Set up and run the check

The check builds ValvaliaOS, installs it on temporary virtual disks and tests it
in QEMU. It removes those disks when it ends.

## What you need

- x86-64 Linux with Git, Bash, gzip, GNU binutils and GNU coreutils
- `qemu-system-x86_64` with SeaBIOS. The test uses QEMU 8.2.2.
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
| `./check --fetch` | Downloads the [declared programs](tools.html) and checks their digests |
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
