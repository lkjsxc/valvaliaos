---
title: Start a graphical session
description: Build a separate test image with a Wayland session and a terminal window, and start it in QEMU
---

# Start a graphical session

This experiment starts a Wayland session with one full-screen terminal. The init process and the
image builder are written in valvalia. The Linux kernel and all graphical programs are
**borrowed from Alpine Linux v3.23**.

It is a separate image that runs from memory. It does not use your
[selection](declaration.html), cannot be installed yet and keeps no changes after it stops.

![A terminal fills the screen. The command uname -sr has printed Linux 6.18.71-0-virt.](assets/desktop-cage.png)

This picture is a capture of the guest's screen during the test.

## What you need

- The [source and compiler](setup.html#get-the-source-and-compiler), with `VALVALIA_COMPILER` set
- `qemu-system-x86_64` with a display window, and 2 GiB of free memory for the guest
- Bash, GNU coreutils, findutils, tar, gzip, curl, awk, grep and sed
- An internet connection for the first build

You do not need your own kernel for this image.

## Choose the session

Replace the text of `desktop/selection.vva` with this declaration.

```rust
use crate::system::{Desktop, Session, Seat, Program};

pub fn desktop() -> Desktop {
    Desktop {
        session: Session::Cage,
        seat: Seat::Seatd,
        user: "author",
        programs: vec![Program::Jq],
    }
}
```

| Field | Value |
|---|---|
| `session` | `Session::Cage` starts the compositor Cage with the terminal foot. |
| `seat` | `Seat::Seatd` gives the session access to the screen and keyboard. Cage needs this value. |
| `user` | The Linux account of the session. 1 to 31 lowercase letters, digits, dashes or underscores, beginning with a letter. System names such as `root` are refused. |
| `programs` | `Program::Jq` adds jq. Use `Vec::new()` for none. |

## Build and start it

The output directory must be new.

```sh
desktop/build target/cage
desktop/run target/cage
```

The first build downloads 83 packages. When the prompt appears, type a command such as
`uname -sr`. Press Ctrl+Alt+Q or close the QEMU window to stop the guest.

The image needs 308 MiB in `target/cage`. The downloaded packages stay in `target/desktop`
for the next build. Remove both folders if you no longer need them.

## What is borrowed

[`desktop/packages.tsv`](https://github.com/lkjsxc/valvaliaos/blob/main/desktop/packages.tsv)
lists every package with its version, SHA-256 digest, licence and source address. The build
stops if a download does not match its digest. It does not run the installation scripts of
the packages.

| Part | Source |
|---|---|
| Init process, package import and image builder | ValvaliaOS |
| Linux kernel, C library, shell and basic commands | Alpine Linux v3.23 |
| Cage, foot, seatd, graphics libraries and fonts | Alpine Linux v3.23 |

The packages keep their own licences, including several versions of the GPL. Check them before you
share an image.

## What was tested

The test starts the image in QEMU 8.2.2 without a window. It types `uname -sr` through a virtual
keyboard, checks that the terminal receives every key and captures the screen.

```sh
desktop/check-wayland target/cage
```

We also ran `desktop/run` once on a virtual display. The QEMU window showed the terminal, accepted
the same command and closed with Ctrl+Alt+Q. In a separate test, one byte added to the downloaded
Cage package stopped the build before it wrote an image.

The tests do not cover the mouse, sound, a network, input methods for other languages or real
hardware. This is not a KDE Plasma desktop.
