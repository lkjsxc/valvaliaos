---
title: Return to the previous system
description: Keep an earlier selection on the installed disk and start it when you need it
---

# Return to the previous system

An installed disk holds two selections. The current system comes from
`src/selection.vva` and the previous system from `src/previous.vva`. You can
switch between them in the console without a new installation.

As shipped, both files declare the defaults.

## Keep your present selection

Before you change a selection that works, save it as the previous one.

```sh
cp src/selection.vva src/previous.vva
```

Then edit `src/selection.vva`, for example to
[set a host name and add a file to `/etc`](host.html#set-the-values).

## Preview both systems

```sh
"$VALVALIA_COMPILER" run src/preview.vva --engine interpreter --grant out --grant status
```

The preview checks both selections. Its last part shows what changes if you go back.
This is the result for the host name example.

```text
Changes if you return to the previous system
  host name  workstation  -> valvaliaos
  /etc/app.conf removed
```

## Build and install

Build an ISO and [install it](install.html#install-on-a-fresh-disk) on a blank
virtual disk, using this file name.

```sh
./check --iso target/rollback.iso
```

The new disk starts the current system.

## Switch

Type `boot previous` in the console.

```text
valvaliaos> boot previous
valvalia: next boot previous
The console is closed. To stop QEMU, press Ctrl+A, then X.
Every start now uses the previous system. To return, type boot current there.
```

Stop QEMU and start the disk again. `status` shows which system is running.

```text
ValvaliaOS version 1, home of author
  system       previous, host valvaliaos
  files        4, all default
  saved edits  none
  services     viewer and editor passed their checks
  network      eth0, 10.0.2.15/24
```

The choice stays until you change it. `boot current` returns to the current system.

## What changes and what stays

| Item | When you switch |
|---|---|
| Host name, `/etc` files, services, network, programs and boot settings | Taken from the selection that starts |
| Home files | Each system has its own declared files and its own saved edits. Neither changes the other. |
| Kernel and disk layout | Shared by both systems |

A note that you save in one system is therefore not visible in the other. It is
still there when you switch back.

## Limits

- The disk keeps one previous system. Both must fit in the first 32 MiB with the kernel.
  Older ISOs can be [restored from the saved builds](storage.html#restore-an-iso) and installed on another disk.
- You choose the system in the console. If the current system does not reach its
  console, you cannot switch.
- A new pair of selections needs a new installation on a blank disk.
- A [live disk](apply.html) has extra space for settings on the current system.
  Use `apply --rollback` to undo a live change. This leaves the boot choice alone.
- `upgrade` works only in the current system. It belongs to the separate
  [test of interrupted upgrades](upgrades.html).
