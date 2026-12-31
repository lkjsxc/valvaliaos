---
title: Install KDE Plasma
description: Build an ISO with a KDE Plasma desktop, install it on a virtual disk and start it in QEMU
---

# Install KDE Plasma

This guide installs a KDE Plasma desktop on its own virtual disk. The disk then starts in QEMU without the ISO. The
installer, the init process and the image builder are written in valvalia. The installed Linux kernel, KDE Plasma
and the other programs come from [Alpine Linux](desktop.html#what-is-borrowed).

This is a separate installation from the [console system](install.html). The disk holds
one desktop with [two sets of settings](desktop-settings.html#try-the-previous-settings).

The system disk stays read-only. **The home directory starts fresh each time.**
To keep files in `/work`, choose a separate [work disk](work.html) before building.

For a second login, restart QEMU first. See [what happened after Log Out](#second-login-after-log-out).

Use a **new virtual disk only**. Keep physical drives and existing disk images away from the installer.

## What you need

- The [source and compiler](setup.html#get-the-source-and-compiler), with `VALVALIA_COMPILER` set
- The packages for the [graphical session](desktop.html#what-you-need), and GNU binutils
- `qemu-system-x86_64` with SeaBIOS or [OVMF](setup.html#use-uefi), a display window and 3 GiB of free memory for the guest
- An internet connection for the first build
- About 8 GiB of free disk space including the installer kernel build, or 10 GiB with `--choose`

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

To start with Bash shortcuts and Japanese input, [use the example](desktop-settings.html#use-the-example).
To choose between your settings and the example when you install, [build one ISO with both](desktop-settings.html#choose-in-the-installer).

The desktop reads some fields of [your selection](declaration.html) in `src/selection.vva`. This example sets the host name and the name of the user.

```rust
pub fn select(mut defaults: System) -> System {
    defaults.hostname = "workstation";
    defaults.writer.user = "casey";
    defaults.plasma.pipewire = true;
    defaults.plasma.document_portal = true;
    defaults
}
```

| Field | Use in the desktop |
|---|---|
| `hostname` | Host name |
| `writer.user` | The user who logs in. `writer.uid` must stay 1000. |
| `network` | Address, gateway and name servers of `eth0`, or `None` |
| `plasma.pipewire` | Play sound through PipeWire. WirePlumber chooses the device. |
| `plasma.document_portal` | Let programs share selected files through the document portal. |
| `boot` | [Kernel messages and restart after a panic](fields.html#boot) |

Both switches are on by default. Use `false` to turn either one off. The portal uses FUSE and a copy of `fusermount3`
that runs as root inside the guest. Turning the portal off removes that permission.

See [Choose the desktop settings](desktop-settings.html) for login, fonts, Japanese input, the shell,
home files, time, firewall, SSH, swap and file systems. The desktop ignores the console services
and home files, files in `/etc`, other users and groups, locale and `tools`.

jq is installed by default. To leave it out, set `jq: false` in `src/graphical.vva`.
The preview then shows `none` on the programs line. This applies to both the current and previous settings.

## Preview the installation

```sh
./plasma --plan
```

The preview downloads nothing and writes no files. With the default selection, it prints this.

```text
Plasma installation
  host name        valvaliaos
  user             author
  desktop          KDE Plasma
  programs         jq
  PipeWire sound   on
  document portal  on
  login            type the name
  user shell       /bin/sh
  desktop font     desktop default
  fixed font       desktop default
  input method     keyboard
  time zone        UTC
  time servers     off
  firewall         off
  SSH server       off
  compressed swap  off
  tmpfs mounts     none added
  work disk        off

Network
  interface     eth0
  address       10.0.2.15/24, static
  gateway       10.0.2.2
  name servers  10.0.2.3

The previous desktop settings are the same.

Disk
  target disk  sda, 2048 MiB, must be blank
  start area   128 MiB from 0 MiB, BIOS and UEFI loaders, kernel and init
  partition 1  1536 MiB from 128 MiB, programs, read-only
  partition 2  384 MiB from 1664 MiB, reserved for the home, not used yet

Boot
  kernel messages   quiet
  restart on panic  after 1 second
  kernel options    console=ttyS0,115200 rdinit=/init quiet panic=1 scsi_mod.scan=sync

Not part of this installation
  Console services and home, files in /etc, other users, groups,
  locale and programs of the console selection
```

## Build the ISO

The output directory must be new.

```sh
./plasma --iso target/plasma-disk
```

The first build with the defaults downloads 589 packages, 737 MiB in total, and compares each one with its declared SHA-256 digest. Later builds
use the copies in `target/desktop`. At the end, the command prints the name of the ISO and its digest.

```text
Wrote target/plasma-disk/plasma.iso
```

The ISO takes about 810 MiB for one choice or 1.6 GiB with `--choose`. The packages keep
[their own licences](desktop.html#what-is-borrowed). Check them before you share the ISO.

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

With the regular ISO or `--example`, wait for this line, then type `install` and press Enter.

```text
valvalia: type install for the empty 2 GiB virtual disk
```

With `--choose`, wait for the prompt below. Type `install` for your settings or `example` for the example and press Enter.

```text
valvalia: type install for src/selection.vva or example for examples/desktop.vva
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

If you chose a [work disk](work.html#start-with-the-disk), add `--work "$work"` before `"$disk"`.
For [SSH from the host](ssh.html), add `--ssh-public FILE.pub` after any work disk option.

QEMU opens a window. It emulates the processor, so each step needs time. With the default settings, this prompt appeared within half a minute on our test computer.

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

The default prompt repeats after about a minute. You can also choose a
[graphical login or automatic login](desktop-settings.html#fields).
Anyone who can use the QEMU window can log in.

## Use the desktop

- Press the Meta key to open the launcher, type the name of a program, for example `kcalc` or `konsole`, and press Enter.
- If your own desktop reacts to the Meta key, press Ctrl+Alt+G first, so that QEMU sends all keys to the guest.
- The guest reaches the internet through QEMU. No port of the guest is open to the outside. To try the connection, open Konsole and run
  `curl -I https://example.com/`.
- The screen locks after about five minutes without input, and you can lock it from the launcher. Press Enter once and wait. The lock does
  not ask for a password. In our tests, the desktop was back within 20 seconds.
- To log out, open the launcher and choose **Session**, then **Log Out**. In our test, the login appeared again within 45 seconds.
  Stop QEMU and start it again before the next login. A second login in the same start is [not reliable yet](#second-login-after-log-out).
- Sound goes to the virtual sound card. What you hear depends on the audio output available to QEMU on your computer.

## Shut down

Save your files and close programs. Press **Ctrl+Alt+T** to open Konsole and run `poweroff`.
The guest finishes writing and unmounts a [work disk](work.html) before QEMU closes.
If you close QEMU directly, it stops immediately and can interrupt a write.

## If something goes wrong

| What you see | What to do |
|---|---|
| `Selection refused` | Correct the listed fields. If the message names `src/preview.vva`, run the [preview](declaration.html#preview-the-result) to see the reasons. |
| `Set VALVALIA_KERNEL to the kernel for the installer.` | [Prepare the installer kernel](#prepare-the-installer-kernel) and set the variable again in this shell. |
| No prompt from the installer | Check that the kernel was built with `examples/desktop.config`. |
| `valvalia: refused disk size` | Create the disk with `truncate -s 2G`, as shown above. |
| `valvalia: refused disk not empty` | Create a new disk. The installer did not change this one. |
| `valvalia: refused confirmation` | Start the installer again and type `install`, or `example` if the prompt offers it. |
| `Close open files in /work` | Close any program using the work disk. In each terminal there, type `cd`, then try `poweroff` again. |
| The panel disappears | Wait a minute for the Plasma shell to restart. If the panel does not come back, stop QEMU and start it again. |
| The screen turns black while you use the desktop | This is normal for a short time when you lock the screen or log out. If it stays black, stop QEMU and start it again. |
| A line that begins with `valvalia: failed` | Create a new disk. If the line says that the image is damaged, also build the ISO again. |

## Remove it

To remove the installation, delete the system disk file. Keep any separate work disk. `target/plasma-disk` holds the ISO and the build, and `target/desktop` holds the
downloaded packages. Delete them too if you no longer need them.

## What was tested

We use QEMU 8.2.2 with the default selection unless a test says otherwise.
With the [custom user](#choose-the-settings), we logged in as `casey` and reached the desktop.

| Subject | Test |
|---|---|
| Installer | It refuses a disk of the wrong size, a disk that is not empty and a wrong answer. If a file it copies is damaged, it stops before writing the boot sector. |
| [Installer choice](desktop-settings.html#choose-in-the-installer) | We installed both choices with UEFI and SeaBIOS. Each disk matched the one made from its own ISO. We also started the example with its previous settings. |
| Installed disk | After the installation, every byte of the disk is compared with the ISO or with zero. |
| Without jq | We checked that the installed files left out jq and its two libraries. The desktop started with both UEFI and SeaBIOS. |
| [Work disk](work.html#if-the-disk-fills-up) | When the user ran out of space, a write stopped partway through. The previous settings left the disk detached. We freed space, wrote another file and read both saved files after a restart. |
| Desktop | The disk starts without the ISO. A virtual keyboard logs in as `author`, opens the launcher, starts KCalc and calculates 6 × 7. In a separate run, a mouse click on the 7 in KCalc entered a 7. |
| Internet | In Konsole, `curl` reached a public page over HTTP and HTTPS. |
| QEMU window | On a virtual display, Ctrl+Alt+Q stopped the guest at the desktop, and closing the window stopped it at the login. The disk file was unchanged after both. An enlarged window gave a desktop of 1024 × 768 pixels, which is the only larger size we tried. |
| Sound | After the desktop settles, the test plays six short tones through PipeWire. In a separate three-minute test, we shared a file during playback. QEMU recorded all 1,080 tones at the expected times on both channels. |
| Document portal | The test shared a temporary file, read it through the portal, removed the share and checked that it was gone. |
| [Japanese input](desktop-settings.html#change-the-desktop) | We converted **にほん** to **日本** in Konsole and the launcher. In Konsole we also entered **か**, switched back to the US keyboard and typed **hello**. |
| Second login | [The old shell stayed in the process list](#second-login-after-log-out). |
| Repeated starts | We started one installed disk 20 times with UEFI, sound and the document portal. All 20 starts passed the 29 desktop checks and 3 service checks. In each run the shell kept the same process number and KCalc showed 42. |

In [40 more starts on one disk](desktop-starts.html#first-login), all 20 passed
with `Nehalem` and 16 of 20 passed with `max`.

In a separate start, the shell stayed up and KCalc showed 42, but the sound check
failed. The last three tones started 43 ms early on both channels.

With the old QEMU CPU setting (`max`), 17 of 20 starts passed. In the other three the Plasma shell restarted when we used the launcher.
In a separate test we saw a restart after signal 11. We also reproduced this signal in QEMU 8.2.2 with an AVX2 instruction that Qt uses to draw the last few
pixels of a row. The start scripts now use `Nehalem`, so Qt avoids that instruction. We cannot tell whether all three restarts had the same cause.

To repeat the test, build a test ISO in a new directory. To try the example, add `--example` before `--trace`.
The test records session details and signals 4, 6, 7, 8 and 11 on the serial port.
A program can catch a signal and keep running. The test treats any of these signals as a failure.

```sh
./plasma --trace target/plasma-test
```

Install `target/plasma-test/plasma.iso` on another blank disk with the commands above. With `disk` set to that file, run the test.

```sh
desktop/check-installed target/installed-check "$disk"
```

The test adds three service checks to the 29 desktop checks. We tried all four combinations of the two switches.
Some programs still print warnings about real-time priority and registration with the desktop portal. We have not tested a sandboxed application.

The test also checks the input method at startup. For the example,
`desktop/check-input target/installed-check/serial.log anthy` checks that Fcitx reported a Wayland
connection and loaded Anthy. Use `keyboard` for the default settings.

With OVMF we booted the ISO, installed Plasma and started the disk. The same disk then started with SeaBIOS.
The tests do not cover audible sound, real hardware or a power loss.

To check [desktop settings](desktop-settings.html), run the preview tests and try the previous
selection on a test disk. The first command needs only the compiler.

```sh
desktop/check-settings
desktop/check-installed --previous target/previous-check "$disk"
```

For a [work disk](work.html), run `desktop/check-work` on the host. When the selected settings use
a work disk, make a separate one for the test with `desktop/new-work target/test-work.raw`.
Add `--work target/test-work.raw` before the output directory in `desktop/check-installed`.

Run `desktop/check-ssh` to check the SSH options with a temporary test key.
When the selected settings enable SSH, add `--ssh-public FILE.pub` after any work disk option
and before the output directory. The check reads the server settings and checks for a running server.

We tried the name prompt, the graphical login and automatic login.
We checked Bash home files and fonts in a terminal.
We also checked the clock against a local test server, read the firewall rules back from
Linux and checked the sizes of three temporary file systems and the swap device.

### Second login after Log Out

With the name prompt, the second login opened the desktop and KCalc showed 42.
All 29 checks of the process list still found two Plasma shells. The first shell had ended.
Init, process 1, had yet to collect its exit status. The new shell kept running.
The same thing happened with the graphical login under SeaBIOS and OVMF.
Earlier, with the old CPU setting, one of three second logins also lost the panel before KCalc could start.
