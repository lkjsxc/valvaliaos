---
title: Try the ready-made ISO
description: Download the console system, check it, install it on a virtual disk and start it in QEMU
---

# Try the ready-made ISO

This is the shortest way to try ValvaliaOS. You need neither the compiler nor a kernel of your own. The ISO installs the
[default selection](declaration.html) with its text console. It has no graphical desktop and none of the
[additional programs](tools.html). You can build a [desktop ISO](installed.html) yourself.

Use it in QEMU with a **new virtual disk only**. Never connect a physical drive or a disk image that holds data.

This download predates the `apply` command. It can save your edits.
To use new settings immediately, [build a live console disk](apply.html)
or [install the live console from a CD](console-iso.html).

## What you need

- x86-64 Linux with Bash, curl and GNU coreutils
- `qemu-system-x86_64` with SeaBIOS. The test uses QEMU 8.2.2.

## Download and check it

These commands create a new directory, download the ISO and compare its SHA-256 digest.

```sh
dir=$(mktemp -d valvaliaos.XXXXXXXX) && cd "$dir"
curl -fLO https://github.com/lkjsxc/valvaliaos/releases/download/console-20261230/valvaliaos-console-x86_64.iso
echo 'b439547443ee8f43c88303d3ae047e184448f10b528c383a6fd12c7c4414dfd4  valvaliaos-console-x86_64.iso' | sha256sum --check
```

Continue only if the last command prints this line.

```text
valvaliaos-console-x86_64.iso: OK
```

## Install it

Run these commands in the same shell. They create an empty disk of 32 MiB and start the installer from the ISO.

```sh
disk=$(mktemp disk.XXXXXXXX) && truncate -s 32M "$disk"
boot_valvalia() {
    "${VALVALIA_QEMU:-qemu-system-x86_64}" \
        -no-user-config -nodefaults -accel tcg -cpu max -smp 1 -m 512M \
        -display none -serial mon:stdio -no-reboot \
        -device virtio-scsi-pci,id=scsi \
        -drive "if=none,id=system,format=raw,cache=writeback,file=$disk" \
        -device scsi-hd,bus=scsi.0,drive=system,bootindex=2 "$@"
}
boot_valvalia -nic none \
    -drive if=none,id=cd,format=raw,media=cdrom,readonly=on,file=valvaliaos-console-x86_64.iso \
    -device ide-cd,drive=cd,bootindex=1
```

Wait for this line, then type `install` and press Enter.

```text
valvalia: type install for the empty virtual disk
```

The installer refuses a disk that is not empty. When it is done, it prints one more line.

```text
valvalia: installed v1 and v2
```

Press **Ctrl+A**, then **X** to stop QEMU.

## Start the installed system

The disk now starts without the ISO. Run this in the same shell.

```sh
boot_valvalia -nic user,model=virtio-net-pci
```

The system reaches the internet through QEMU, and no port of the guest is open to the outside. To stay offline, use `-nic none`
instead. The console then opens about 12 seconds later.

After its service checks, the system opens the console.

```text
ValvaliaOS console. Type help for the commands.
ValvaliaOS version 1, home of author
```

Press **Ctrl+A**, then **X** to stop it. Your files stay on the disk. To start it again in another shell, go to the same directory,
set `disk` to the name of the disk file and define `boot_valvalia` again.

## What to try

| Command | What it does |
|---|---|
| `help` | Lists all commands |
| `task Try the console`, then `tasks` | Adds a line to a list and shows it. See [Use the console](console.html). |
| `fetch http://example.com/ page`, then `show page` | Saves a small web page and prints it. See [Set up the network](network.html). |
| `boot previous` | Starts the [previous system](rollback.html) from the next start. It has its own saved files. `boot current` returns. |
| `upgrade` | Uses version 2 for the next start only, for the [test of interrupted upgrades](upgrades.html#try-it-yourself). It pauses halfway. Type `y` and press Enter to finish it. |

In this ISO, the previous system declares the same defaults as the current one.

## Make your own system

To change the selection, [set up the compiler](setup.html) and [build your own ISO](declaration.html). The release has the state of
the tag [`console-20261230`](https://github.com/lkjsxc/valvaliaos/tree/console-20261230). This guide follows the newest source, so it can
describe settings that the ISO does not have.

## The kernel in the ISO

The ISO contains Linux 6.8.12, built from the Ubuntu source package `linux-source-6.8.0`, version 6.8.0-151.151. Linux is under the GPL,
version 2, with an exception for system calls. The [release](https://github.com/lkjsxc/valvaliaos/releases/tag/console-20261230) offers
the complete source, the configuration and a script that builds this kernel.

```sh
base=https://github.com/lkjsxc/valvaliaos/releases/download/console-20261230
for file in linux-source-6.8.0.tar.bz2 linux-6.8.12.config build-linux.sh; do
    curl -fLO "$base/$file"
done
bash build-linux.sh
```

The script checks both input files, builds in the new directory `linux-build` and prints the digest of the kernel. You need the usual tools for a Linux
build. With GCC 13.3.0 and GNU binutils 2.42 from Ubuntu, the digest was the same as for the kernel in the ISO.

```text
fd9a5396c357ff38b7eeaa5cad5e6a0795e951fea948003ea72264ba3872d451  linux-build/arch/x86/boot/bzImage
```

Other tools can give another digest. ValvaliaOS itself is under the
[Apache License 2.0](https://github.com/lkjsxc/valvaliaos/blob/console-20261230/LICENSE).

## What was not tested

This ISO was not tested on real hardware, with UEFI or through a power loss. [What is not proven](limits.html) has the full list.
