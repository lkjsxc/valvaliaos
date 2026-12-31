---
title: Start a graphical session
description: Build a separate test image with a KDE Plasma desktop or a single terminal window, and start it in QEMU
---

# Start a graphical session

This experiment starts a KDE Plasma desktop on Wayland. The init process and the image builder are
written in valvalia. The Linux kernel, KDE Plasma and the other programs
come from [Alpine Linux](#what-is-borrowed).

It is a separate image for QEMU. It does not use your
[selection](declaration.html) and keeps no changes after it stops. To start the desktop from a virtual disk with your
host name, user and network, [install KDE Plasma](installed.html).

![The KDE Plasma desktop with a panel at the bottom and an open KCalc window that shows 42.](assets/desktop-plasma.webp)

This picture and the next one are captures of the guest's screen during the test.

## What you need

- The [source and compiler](setup.html#get-the-source-and-compiler), with `VALVALIA_COMPILER` set
- `qemu-system-x86_64` with a display window, and 3 GiB of free memory for the guest
- Bash, GNU coreutils, diffutils, findutils, tar, gzip, curl, awk, grep and sed
- `mksquashfs` with zstd support, from the package squashfs-tools
- An internet connection for the first build

You do not need your own kernel for this image.

## Build and start it

The output directory must be new.

```sh
desktop/build target/plasma
desktop/run target/plasma
```

The first build downloads 578 packages, 735 MiB in total. QEMU emulates the processor here, so the desktop needs
time to appear. On our test computer it was ready within two minutes. It logs in as `author` without a password.

Press the Meta key to open the launcher, type `kcalc` and press Enter. If your own desktop reacts to the Meta key,
press Ctrl+Alt+G first, so that QEMU sends all keys to the guest.
The QEMU window opens small. You can enlarge it, which we tested with the [installed desktop](installed.html#start-the-desktop).
Press Ctrl+Alt+Q or close the QEMU window to stop the guest.

![The open launcher with a search field. KCalc is listed under Favorites.](assets/desktop-launcher.webp)

The image needs about 803 MiB in `target/plasma`. The downloaded packages stay in `target/desktop`
for the next build. Remove both folders if you no longer need them.

## Choose the session

`desktop/selection.vva` holds the declaration of this image.

```rust
use crate::system::{Desktop, Session, Seat, Program};

pub fn desktop() -> Desktop {
    Desktop {
        session: Session::Plasma,
        seat: Seat::Elogind,
        user: "author",
        programs: vec![Program::Jq],
        pipewire: false,
        document_portal: false,
    }
}
```

| Field | Value |
|---|---|
| `session` | `Session::Plasma` starts the KDE Plasma desktop. `Session::Cage` starts one full-screen terminal. |
| `seat` | The service that gives the session access to the screen and keyboard. Plasma needs `Seat::Elogind`, and Cage needs `Seat::Seatd`. |
| `user` | The Linux account of the session. 1 to 31 lowercase letters, digits, dashes or underscores, beginning with a letter. System names such as `root` are refused. |
| `programs` | `Program::Jq` adds jq. Use `Vec::new()` for none. |
| `pipewire`, `document_portal` | Leave both off for this example. The [installed desktop](installed.html#choose-the-settings) has both on. |

## Start only a terminal

The Cage session is much smaller. It needs 2 GiB of memory for the guest, 83 packages and 308 MiB.
Set these two fields, then build into another new directory.

```rust
        session: Session::Cage,
        seat: Seat::Seatd,
```

```sh
desktop/build target/cage
desktop/run target/cage
```

![A terminal fills the screen. The command uname -sr has printed Linux 6.18.71-0-virt.](assets/desktop-cage.png)

## What is borrowed

[`desktop/packages.tsv`](https://github.com/lkjsxc/valvaliaos/blob/main/desktop/packages.tsv) and
[`desktop/installed.tsv`](https://github.com/lkjsxc/valvaliaos/blob/main/desktop/installed.tsv)
list the packages for the desktop and the installer, with versions, SHA-256 digests, licences and source addresses. The build
stops if a download does not match its digest. It does not run the installation scripts of
the packages.

| Part | Source |
|---|---|
| Init process, package import and image builder | ValvaliaOS |
| Linux kernel, shell and basic commands | Alpine Linux v3.23 |
| KDE Plasma, KWin and KCalc | Alpine Linux v3.23 |
| musl C library, elogind, its libraries and busctl | Alpine Linux v3.24 |
| Cage, foot and seatd | Alpine Linux v3.23 |
| Graphics libraries and fonts | Alpine Linux v3.23 |
| Japanese input on the installed desktop | Fcitx 5.1.23 from Alpine Linux v3.25, Anthy and the other packages from v3.23 |

The packages keep their own licences, including several versions of the GPL. Check them before you
share an image.

## What was tested

The tests start each image in QEMU 8.2.2 without a window.

| Session | Test |
|---|---|
| Plasma | The desktop runs as `author` on Wayland. A virtual keyboard opens the launcher, starts KCalc and calculates 6 × 7. We looked at the five captures. |
| Cage | A virtual keyboard types `uname -sr`, and the terminal receives every key. We looked at the capture. |
| Dash | The serial shell finds `/dev/null` and reads exit code 37 from a background command. |

```sh
desktop/check-plasma target/plasma
desktop/check-wayland target/cage
```

For the Dash check, set `session` to `Session::Shell` and `seat` to `Seat::None`.
Keep `Program::Jq`. Run `desktop/build target/shell`, then `desktop/check-shell target/shell`.
This shell runs as root inside the disposable guest. It has no job control.

The start script uses QEMU’s `Nehalem` CPU to avoid a drawing problem that can restart the Plasma shell.
We tested this setting once here and [20 times on the installed desktop](installed.html#what-was-tested).

We also ran `desktop/run` once with each session on a virtual display. With Plasma, the panel was visible after 114
seconds. The Meta key opened the launcher, KCalc showed 42, and Ctrl+Alt+Q closed the window. With Cage, the window
showed the terminal, accepted the same command and closed in the same way. In a separate test, one byte added to the downloaded
Cage package stopped the build before it wrote an image.

In a second Plasma run, Ctrl+Alt+G gave the QEMU window the keyboard and mouse, and the same steps worked. The virtual
display had no desktop of its own, so we have not tested this next to a desktop that uses the Meta key itself. The tests do not cover the mouse, sound, a network, a password at login, input methods for other
languages or real hardware. Plasma prints warnings about sound and shared documents when it starts.
