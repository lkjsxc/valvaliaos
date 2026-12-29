---
title: Declaration fields
description: Every value that a ValvaliaOS selection can change, with its rules
---

# Declaration fields

Set these fields in
[your selection](https://github.com/lkjsxc/valvaliaos/blob/main/src/selection.vva).
Fields that you leave out keep their defaults. [Declare a system](declaration.html)
shows how to change, preview and install a selection.

## Services

Set these in `select`, for example `defaults.reader.user = "visitor";`.

| Field | Value |
|---|---|
| `reader.executable`, `writer.executable` | Program name in the guest. The two must differ. |
| `reader.user`, `writer.user` | User name within the supervisor. The two must differ. The writer's user owns the home. |
| `allow_viewer_to_replace_notes()` | Lets the reader replace `notes` as well as read it. Call it on `defaults`. |

Names have 1 to 63 letters, digits, dots, dashes or underscores. The program names
`dev`, `data`, `home`, `init`, `NOTICE` and `TRAILER!!!` are reserved.

## Home

Set these in `select` through `defaults.home`.

| Field | Value |
|---|---|
| `home.prompt` | One line of 1 to 40 characters |
| `home.greeting` | Text shown when the console starts. End it with `\n`. |
| `home.aliases` | One `NAME = COMMAND` per line |
| `home.startup` | Up to 10 commands to run when the console starts, one per line |
| `home.extra` | More home files. The limit is 32 files including the four settings. |

Text may hold printable ASCII, tabs and line feeds.
[Settings files](commands.html#settings-files) has the rules for each settings file.

## Boot

Set these in `install`.

| Field | Value |
|---|---|
| `boot.quiet` | `true` hides most kernel messages on the serial port. |
| `boot.panic_seconds` | Seconds before a restart after a kernel panic, 0 to 600. With 0 it does not restart. The QEMU command in the guide exits instead of restarting. |

## Network

| Field | Value |
|---|---|
| `network` | Address, service and port for the [test network](network.html). Off by default. |

## Program

| Field | Value |
|---|---|
| `program` | One [static Linux program](program.html) with its file, digest and input. None by default. |

## Fixed in this version

The declaration also holds the loader, the installer, the disk layout and the
storage versions. This version accepts only their defaults, and the preview
refuses other values.

| Field | Default |
|---|---|
| `bootloader` | `bios.s` |
| `installer` | `install.vva` |
| `disk` | `sda` with 65,536 sectors of 512 bytes. Data starts at sector 63488 and the home at 63504. |
| `previous` | `Storage::V1` |
| `upgrade` | `Storage::V2(Some(Replay::V1))` |

## Defaults in the source

- [System defaults](https://github.com/lkjsxc/valvaliaos/blob/main/src/system.vva)
- [Home defaults](https://github.com/lkjsxc/valvaliaos/blob/main/src/profile.vva)
- [Example selection](https://github.com/lkjsxc/valvaliaos/blob/main/examples/selection.vva)
