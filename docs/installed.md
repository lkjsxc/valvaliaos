---
title: Install KDE Plasma
description: Build an ISO with a KDE Plasma desktop, install it on a virtual disk and start it in QEMU
---

# Install KDE Plasma

This guide installs a KDE Plasma desktop on its own virtual disk. The disk then starts in QEMU without the ISO. The
installer, the init process and the image builder are written in valvalia. The installed Linux kernel, KDE Plasma and all other
programs are **borrowed from Alpine Linux v3.23**.

This is a separate installation from the [console system](install.html). Its disk holds only the desktop, without the
ValvaliaOS console or a [previous system](rollback.html).

**The installed desktop keeps no files yet.** The system uses the disk read-only. Everything you save or change in the desktop is
lost when it stops.

The Plasma shell crashed and restarted in 3 of our 20 starts. See [what was tested](#what-was-tested).

Use a **new virtual disk only**. Never connect a physical drive or a disk image that holds data.

## What you need

- The [source and compiler](setup.html#get-the-source-and-compiler), with `VALVALIA_COMPILER` set
- The packages for the [graphical session](desktop.html#what-you-need), and GNU binutils
- `qemu-system-x86_64` with SeaBIOS and a display window, and 3 GiB of free memory for the guest
- An internet connection for the first build
- About 8 GiB of free disk space, including the source and build of the installer kernel

## Prepare the installer kernel

The installer starts with a kernel that you supply. It needs support for the virtual CD drive. Get the Linux source and set `LINUX` as in
[Prepare a kernel](network.html#prepare-a-kernel), then run these commands in the ValvaliaOS repository. They use another configuration file.

```sh
CONFIG="$PWD/examples/desktop.config"
KCONFIG_ALLCONFIG="$CONFIG" make -C "$LINUX" ARCH=x86_64 allnoconfig
make -C "$LINUX" ARCH=x86_64 bzImage
export VALVALIA_KERNEL="$LINUX/arch/x86/boot/bzImage"
```

This replaces a kernel that you built earlier in the same source directory. The installed desktop does not use this kernel. It starts
with the one from Alpine Linux.

## Choose the settings

The desktop reads some fields of [your selection](declaration.html) in `src/selection.vva`. This example sets the host name and the name of the user.

```rust
pub fn select(mut defaults: System) -> System {
    defaults.hostname = "workstation";
    defaults.writer.user = "casey";
    defaults
}
```

| Field | Use in the desktop |
|---|---|
| `hostname` | Host name |
| `writer.user` | The user who logs in. `writer.uid` must stay 1000. |
| `network` | Address, gateway and name servers of `eth0`, or `None` |
| `boot` | [Kernel messages and restart after a panic](fields.html#boot) |

The other fields have no effect here. That includes services, home files, files in `/etc`, more users and groups, the time zone, the
locale and `tools`.

jq is installed by default. To leave it out, set `jq: false` in `src/graphical.vva`. We tested the installation only with jq.

## Preview the installation

```sh
./plasma --plan
```

The preview downloads nothing and writes no files. With the default selection, it prints this.

```text
Plasma installation
  host name  valvaliaos
  user       author
  desktop    KDE Plasma
  programs   jq

Network
  interface     eth0
  address       10.0.2.15/24, static
  gateway       10.0.2.2
  name servers  10.0.2.3

Disk
  target disk  sda, 2048 MiB, must be blank
  start area   128 MiB from 0 MiB, boot loader, kernel and init
  partition 1  1536 MiB from 128 MiB, programs, read-only
  partition 2  384 MiB from 1664 MiB, reserved for the home, not used yet

Boot
  kernel messages   quiet
  restart on panic  after 1 second
  kernel options    console=ttyS0,115200 rdinit=/init quiet panic=1 scsi_mod.scan=sync

Not part of this installation
  The services, home files, files in /etc, other users, groups, time zone, locale,
  programs and previous system of your selection
```

## Build the ISO

The output directory must be new.

```sh
./plasma --iso target/plasma-disk
```

The first build downloads 579 packages, 735 MiB in total, and compares each one with its declared SHA-256 digest. Later builds
use the copies in `target/desktop`. At the end, the command prints the name of the ISO and its digest.

```text
Wrote target/plasma-disk/plasma.iso
```

The ISO has about 805 MiB. It contains the borrowed packages, which keep [their own licences](desktop.html#what-is-borrowed). Check them before
you share it.

## Install it

Run these commands in Bash, and keep the same shell open for the next step. They create an empty disk of 2 GiB and start the installer.

```sh
disk=$(mktemp target/plasma.XXXXXXXX) && truncate -s 2G "$disk"
"${VALVALIA_QEMU:-qemu-system-x86_64}" \
    -no-user-config -nodefaults -accel tcg -cpu max -smp 1 -m 512M \
    -display none -serial mon:stdio -no-reboot -nic none \
    -device virtio-scsi-pci,id=scsi \
    -drive "if=none,id=system,format=raw,cache=writeback,file=$disk" \
    -device scsi-hd,bus=scsi.0,scsi-id=0,drive=system,bootindex=2 \
    -drive if=none,id=cd,format=raw,media=cdrom,readonly=on,file=target/plasma-disk/plasma.iso \
    -device scsi-cd,bus=scsi.0,scsi-id=1,drive=cd,bootindex=1
```

Wait for this line, then type `install` and press Enter.

```text
valvalia: type install for the empty 2 GiB virtual disk
```

The installer reads the whole disk first and refuses it if any byte is not zero. Then it copies the system, compares every block with
its digest and reads it back from the disk. It writes the boot sector last. On our test computer this took about two minutes.

```text
valvalia: checking that the disk is empty
valvalia: copying KDE Plasma
valvalia: installed KDE Plasma
```

After the last line, press **Ctrl+A**, then **X** to stop QEMU.

## Start the desktop

Run this in the same shell. In another shell, set `disk` to the name of the disk file first.

```sh
desktop/run-installed "$disk"
```

QEMU opens a window. It emulates the processor, so each step needs time. On our test computer, the login appeared within half a minute.

```text
ValvaliaOS with KDE Plasma
Type author and press Enter. There is no password.

valvaliaos login:
```

Click the window, type the name and press Enter. If you chose another user or host name, the screen shows yours. The desktop was ready within
three minutes of the start of QEMU.

The guest starts with a small screen of 640 × 480 pixels. Enlarge the QEMU window before or after the login, and the desktop
takes the new size. The login text only becomes larger.

![The KDE Plasma desktop after login, with an empty background and a panel at the bottom.](assets/desktop-installed.webp)

This picture is a capture of the guest's screen, started from the installed disk. It was taken without a QEMU window, at 1024 × 768 pixels.

If nobody logs in for about a minute, the same login appears again. Anyone who can use the QEMU window can log in.

## Use the desktop

- Press the Meta key to open the launcher, type the name of a program, for example `kcalc` or `konsole`, and press Enter.
- If your own desktop reacts to the Meta key, press Ctrl+Alt+G first, so that QEMU sends all keys to the guest.
- The guest reaches the internet through QEMU. No port of the guest is open to the outside. To try the connection, open Konsole and run
  `curl -I https://example.com/`.
- The screen locks after about five minutes without input, and you can lock it from the launcher. Press Enter once and wait. The lock does
  not ask for a password. In our tests, the desktop was back within 20 seconds.
- To log out, open the launcher and choose **Session**, then **Log Out**. In our test, the login appeared again within 45 seconds.
  Stop QEMU and start it again before the next login. A second login in the same start is [not reliable yet](#second-login-after-log-out).
- You will not hear any sound. The guest has a sound device, but QEMU discards its output.

The launcher has no entry to shut down yet. Press Ctrl+Alt+Q or close the QEMU window to stop the guest. QEMU does not ask
for confirmation. The disk does not change, so the next start is the same as the first one.

## If something goes wrong

| What you see | What to do |
|---|---|
| `Selection refused` | Correct the listed fields. If the message names `src/preview.vva`, run the [preview](declaration.html#preview-the-result) to see the reasons. |
| `Set VALVALIA_KERNEL to the kernel for the installer.` | [Prepare the installer kernel](#prepare-the-installer-kernel) and set the variable again in this shell. |
| No prompt from the installer | Check that the kernel was built with `examples/desktop.config`. |
| `valvalia: refused disk size` | Create the disk with `truncate -s 2G`, as shown above. |
| `valvalia: refused disk not empty` | Create a new disk. The installer did not change this one. |
| `valvalia: refused confirmation` | Start the installer again and type exactly `install`. |
| The panel disappears | Wait a minute. The Plasma shell, which draws the panel, may have crashed. In our tests it restarted by itself. Then open the launcher again. If the panel does not come back, stop QEMU and start it again. |
| The screen turns black while you use the desktop | This is normal for a short time when you lock the screen or log out. If it stays black, stop QEMU and start it again. |
| A line that begins with `valvalia: failed` | Create a new disk. If the line says that the image is damaged, also build the ISO again. |

## Remove it

To remove the installation, delete the disk file. `target/plasma-disk` holds the ISO and the build, and `target/desktop` holds the
downloaded packages. Delete them too if you no longer need them.

## What was tested

The tests use QEMU 8.2.2 and the default selection. We also installed the example from [Choose the settings](#choose-the-settings) once,
logged in as `casey` and reached the desktop.

| Subject | Test |
|---|---|
| Installer | It refuses a disk of the wrong size, a disk that is not empty and a wrong answer. It stops at a damaged ISO before the disk can start. |
| Installed disk | After the installation, every byte of the disk is compared with the ISO or with zero. |
| Desktop | The disk starts without the ISO. A virtual keyboard logs in as `author`, opens the launcher, starts KCalc and calculates 6 × 7. In a separate run, a mouse click on the 7 in KCalc entered a 7. |
| Internet | In Konsole, `curl` reached a public page over HTTP and HTTPS. |
| QEMU window | On a virtual display, Ctrl+Alt+Q stopped the guest at the desktop, and closing the window stopped it at the login. The disk file was unchanged after both. An enlarged window gave a desktop of 1024 × 768 pixels, which is the only larger size we tried. |
| Second login | Not reliable. After Log Out, without a restart of QEMU, the desktop appeared again in three of three trials. KCalc then calculated 6 × 7 in two of them. [None of the three trials passed all the checks](#second-login-after-log-out). |
| Repeated starts | We started the installed disk 20 times. KCalc showed 42 in all 20 starts. Only 17 passed all 29 checks. In the other 3, the Plasma shell crashed and restarted during the launcher test. We do not know the cause. |

In one of the 17 starts that passed, the test sent `kcalc`. The launcher showed `kcalcc` and still found KCalc.

To run the desktop test yourself, build a test ISO in another new directory. It records more about the session on the serial port.

```sh
./plasma --trace target/plasma-test
```

Install `target/plasma-test/plasma.iso` on another blank disk with the commands above. With `disk` set to that file, run the test.

```sh
desktop/check-installed target/installed-check "$disk"
```

The document portal of the desktop does not work, because its file system cannot be mounted. Sandboxed programs use this portal
to open files that you choose.

The tests do not cover audible sound, input methods for other languages, real hardware, UEFI or a power loss.

### Second login after Log Out

In one trial, the Plasma shell crashed and restarted during the launcher test. KCalc did not open, and the last capture before the test
stopped was completely black. We do not know the cause.

In both trials where KCalc opened, the process list still showed two Plasma shells.
One trial used the launcher. The other one started Konsole with Alt+F2 and KCalc from there. In that trial we also looked for
programs from the first session. KCalc, which was open at Log Out, had ended, and so had the window manager. The old Plasma shell had
ended too, but stayed in the process list as a zombie. We did not check every program.
