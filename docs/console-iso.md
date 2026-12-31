---
title: Install the live console from a CD
description: Make an ISO and install the console with live changes on an empty virtual disk
---

# Install the live console from a CD

Use this ISO to install a console with the valvalia compiler and cached
tools. If you already have a [live disk](apply.html), start it directly.
The [smaller installer](install.html) uses a different disk size.

## Build the ISO

[Set up the tools](setup.html) and use the default selection. The first
command downloads jq for the [program example](apply.html#enable-a-cached-program).
Skip it if you only need the other examples. Choose a new ISO name.

```sh
./check --fetch jq
./check --live-iso target/live.iso
```

## Install on an empty disk

Use Bash and keep the same shell open. These commands make a fresh
128 MiB virtual disk, print its name and boot the CD.

```sh
disk=$(mktemp target/live.XXXXXXXX) && truncate -s 128M "$disk"
printf '%s\n' "$disk"
boot_live_console() {
    "${VALVALIA_QEMU:-qemu-system-x86_64}" \
        -no-user-config -nodefaults -accel tcg -cpu Nehalem -smp 1 -m 4096M \
        -display none -serial mon:stdio -no-reboot -nic none \
        -device virtio-scsi-pci,id=scsi -device virtio-rng-pci \
        -drive "if=none,id=system,format=raw,cache=writeback,file=$disk" \
        -device scsi-hd,bus=scsi.0,drive=system,bootindex=2 "$@"
}
boot_live_console \
    -drive if=none,id=cd,format=raw,media=cdrom,readonly=on,file=target/live.iso \
    -device ide-cd,drive=cd,bootindex=1
```

Type `install` and press Enter. The installer checks the size and
every byte of the disk. It refuses a disk with any data on it. Wait for
the following line, then press **Ctrl+A**, then **X**.

```text
valvalia: installed v1 and v2
```

## Start without the CD

```sh
boot_live_console
```

Wait for `Live settings, revision 0.` and the console prompt.
[Start a file reader](apply.html#start-a-file-reader), change its account
or try a rollback. Use **Ctrl+A**, then **X** to close QEMU. Run
`boot_live_console` again in the same shell to resume with your saved settings.
