<img src="docs/assets/logo.svg" width="96" height="96" alt="">

# ValvaliaOS

ValvaliaOS is a system declared in valvalia. It uses the Linux kernel
and its own init process written in valvalia. The guest contains no Nix,
NixOS or systemd. A serial console provides a small shell and line editor.

The source contains 11,182 lines of valvalia, 473 of x86 assembly, 1,508 of Bash and
599 of shell script for the guest. The assembly and scripts are left out of GitHub's
language chart, because the chart does not yet recognize valvalia.

[The declaration](src/system.vva) names two packages, two users and the
access each service requests to a shared note. The viewer can read the
note. The editor can also replace it. The same declaration specifies the
installer, BIOS loader, disk layout, the current and previous systems and an imported
[home profile](src/profile.vva).

[Download the ready-made ISO](https://lkjsxc.github.io/valvaliaos/release.html)
to try the console system in QEMU, or [build your own](https://lkjsxc.github.io/valvaliaos/install.html).
Use a disposable 32 MiB virtual disk. The
[guide](https://lkjsxc.github.io/valvaliaos/) also covers the console, every
setting, the design and [what is not proven](https://lkjsxc.github.io/valvaliaos/limits.html).

For KDE Plasma, [preview the desktop example](https://lkjsxc.github.io/valvaliaos/desktop-settings.html#use-the-example)
with `./plasma --example --plan`. It includes Bash shortcuts and Japanese input.
Use `./plasma --choose --plan` to preview [both choices on one ISO](https://lkjsxc.github.io/valvaliaos/desktop-settings.html#choose-in-the-installer).

## Declare a system

Edit [one file](src/selection.vva) to change the host name, files in `/etc`,
users and groups, the time zone and locale, the services with their users,
access, start order and restart, the home files, the network and the boot
settings. The rest comes from the [system](src/system.vva) and
[home](src/profile.vva) defaults. The [example](examples/selection.vva)
changes the host, a service, the home and the boot settings.

After [setting up the compiler](#reproduce-the-test), preview the selection.

```sh
"$VALVALIA_COMPILER" run src/preview.vva --engine interpreter --grant out --grant status
```

The preview lists every change from the defaults, or every reason the
selection is refused. It cannot write files. The
[guide](https://lkjsxc.github.io/valvaliaos/declaration.html) covers all
fields. A new selection needs a new installation on a blank disk.

The disk also holds the [previous selection](src/previous.vva). Type
`boot previous` in the console to
[return to it](https://lkjsxc.github.io/valvaliaos/rollback.html) and
`boot current` to come back. Each system keeps its own saved home edits.

The installed system has a [network](https://lkjsxc.github.io/valvaliaos/network.html)
by default if your kernel supports it and QEMU provides one. The console can look up a
host and save a small text page over HTTP.

`./check --iso` keeps the newest three builds in `target/store` and stores
files that they share only once. `./check --space` shows their size and
`./check --restore` writes an older ISO again. See
[Control disk use](https://lkjsxc.github.io/valvaliaos/storage.html).

## Apply a change while the guest is running

Build a [live console disk](https://lkjsxc.github.io/valvaliaos/apply.html)
with `./check --live target/live.raw` or
[install it from a CD](https://lkjsxc.github.io/valvaliaos/console-iso.html).
Edit a valvalia function in your home
to add a user, change a reader service, enable a cached program or put a file
in `/etc` or your home. Check the plan with `apply --preview`. Use `apply` to make the
change or `apply --rollback` to undo it. Each command reports its
[elapsed time](https://lkjsxc.github.io/valvaliaos/timing.html).

## Work on the console

[Try the console](https://lkjsxc.github.io/valvaliaos/console.html)
on the installed disk. The version 1 supervisor runs the [shell](src/console.vva)
and [line editor](src/lines.vva) after the service checks. The console
operates on text files under `/home/author`. It runs its own commands and
declared Linux programs. [jq, sort and wc](https://lkjsxc.github.io/valvaliaos/tools.html)
can be added by name, and [one program](https://lkjsxc.github.io/valvaliaos/program.html)
can be your own. `./check --fetch` downloads the first three from their publishers.
The [home store](src/home.vva) saves new and changed files in a checksummed
16 KiB area on the virtual disk and reapplies them over defaults at boot.
It supports up to 32 files including the settings. Names are single ASCII
basenames. Contents may include printable ASCII, tabs and line feeds.

The settings files are original to ValvaliaOS and covered by its
[Apache 2.0 license](LICENSE). Several ideas come from well-known projects.
Separate local changes follow [thoughtbot/dotfiles](https://github.com/thoughtbot/dotfiles).
Aliases, history and spelling hints follow [Oh My Zsh](https://github.com/ohmyzsh/ohmyzsh).
Comparing a home with its declared state follows [chezmoi](https://github.com/twpayne/chezmoi).
Prompt fields follow [Starship](https://github.com/starship/starship).

Wait for each change to finish before stopping QEMU. An interrupted
change can make all saved edits unreadable. On a copy with damaged edits
the check verifies that declining a reset preserves every disk byte and
confirming one clears only the home record.

## What the check covers

The compiler rejects a missing package output, a string in a grant slot
and a request for write access that exceeds the viewer's grant. The same
request passes when the change explicitly allows it. A direct change to
the private write flag also fails. Both the interpreter
and the native engine must produce the expected plans for the original
and the approved change, including the boot line and individual files.
A native test fills all 32 home slots, checks limits and reloads every
file in a fresh directory. The guest edits two settings and a new file,
then checks them again after recovery and a restart.

The [builder](src/build.vva) compiles init, the viewer and the editor
in separate directories. It records each result in a [local store](src/store.vva)
under a digest of its name, mode and bytes. A generation records the plan
and the objects it uses, including the notice. The [packer](src/pack.vva)
writes the verified bytes to a cpio initramfs.

Two clean builds must produce identical stores and archives. An editor
change must reuse init and the viewer. The check then rebuilds the original
archive with the compiler's execute permission removed. It also checks
that a damaged executable, a damaged recipe reference and a missing
executable each stop the build before any archive is written.

The [media builder](src/media.vva) packs the Linux kernel and all
archives into a disk image. It puts that image and the
[installer](src/install.vva) in a new initramfs and writes an
[ISO 9660 CD](src/iso.vva). The CD and disk use the same [BIOS loader](src/bios.s).
With an x86-64 EFI kernel they also have a [UEFI loader](src/efi.s).
Both loaders use the same kernel, archives and boot settings.

The [valvalia test](tests/check.vva) independently checks the store,
archives, ISO directory, boot catalog and disk contents. It boots the CD
in QEMU, confirms that a single nonzero byte at the end of a disk prevents
installation, then compares two independent ISO builds and their full
32 MiB installations. It removes the CDs before the first disk boot.
QEMU gets no separate kernel, command line or initramfs. Each guest has
one CPU and 512 MiB of memory. The check keeps its guests off the internet.

On every disk boot, [init](src/init.vva) runs as PID 1 and starts the
[viewer](src/viewer.vva) and [editor](src/editor.vva).
Each has standard input and output connected to init through its own pipes.
Init owns the data directory and identifies callers by their pipes. With the
default [order and restart](https://lkjsxc.github.io/valvaliaos/services.html):

1. The viewer reads `0`. Init denies its write and the value stays `0`.
2. Init kills the editor after its first read, reaps it and starts a
   replacement. The original viewer stays alive on the same pipes.
3. The replacement reads `0`, replaces it with `1` and reads back `1`.
4. The viewer sees `1`. Both remaining children exit successfully. Init
   reaps them before starting the storage test.

This tests the supervisor's grant decisions for these two programs.
Each service runs under its declared Linux user and groups. The test uses
neither passwords nor a read-only mount, and it does not show that Linux
would stop a hostile program. The store assumes a
single writer and trusted local inputs. Its checks detect damage. Anyone
with write access can replace both objects and checksums. The test removes
its temporary stores on exit.

## Interrupted upgrades

The [recovery test](src/recovery.vva) uses the same editor and the last
1 MiB of the installed disk. The builder refuses a new format without a
way to replay writes in the old format. A serial request to version 1
selects version 2 for the next boot. Version 2 resets the selector to
version 1 before touching the records.

- Version 1 writes four records and waits for the editor to exit.
- Version 2 takes a snapshot and starts converting records in place.
  After two records the host kills QEMU. Version 1 boots on the same
  disk, restores the snapshot and checks all four records.
- Version 1 accepts another upgrade request. This time the host lets
  version 2 finish the conversion. Before acknowledging the next write,
  init syncs a version 1 replay record,
  the version 2 update and the commit marker. The host kills QEMU again.
  Version 1 restores the snapshot with the new write applied. It boots
  once more to check that the recovered data persists.
- On a separate copy, version 1 refuses a damaged replay record and leaves
  the entire disk unchanged.

The host compares the complete disk image after each boot.
`./check --power` stops QEMU before each of 14 upgrade writes.
Nine cases need more writes to recover. The test stops QEMU again before
each of those writes. With both SeaBIOS and OVMF, the system recovered on
all 14 copies stopped once and all 45 copies stopped twice.
Host power loss, torn sectors and concurrent writers remain untested.

## Reproduce the test

Use x86-64 Linux with Git, Bash, gzip, GNU binutils, GNU coreutils
and `qemu-system-x86_64` with SeaBIOS or [OVMF](https://lkjsxc.github.io/valvaliaos/setup.html#use-uefi) and software emulation.
Supply a readable x86-64 Linux bzImage with initramfs, serial console,
VirtIO PCI, VirtIO SCSI and SCSI disk support built in. The test uses QEMU 8.2.2 and Linux
6.8.0-151-generic. See the [setup guide](https://lkjsxc.github.io/valvaliaos/setup.html).

From this checkout, build the [pinned compiler](https://github.com/lkjsxc/valvalia/tree/87425776e8f31e7b61490e3d5f399c068014e1be)
or set `VALVALIA_COMPILER` to an existing copy. The check verifies its digest.

```sh
git init target/valvalia
git -C target/valvalia fetch --depth=1 https://github.com/lkjsxc/valvalia.git 87425776e8f31e7b61490e3d5f399c068014e1be
git -C target/valvalia checkout --detach FETCH_HEAD
sh target/valvalia/tools/bootstrap.sh
export VALVALIA_COMPILER="$PWD/target/valvalia/target/valvalia"
```

Set `VALVALIA_KERNEL` to your kernel image. For a readable host kernel
in the usual Linux boot directory, run

```sh
export VALVALIA_KERNEL="/boot/vmlinuz-$(uname -r)"
./check
```

Use `./check --iso target/installer.iso` to keep the tested ISO in a new
file. Set `VALVALIA_QEMU` to select another QEMU executable. The per-boot timeout
defaults to 180 seconds. Set `VALVALIA_BOOT_TIMEOUT` to allow more time.
The default check ends with `2/2 interruptions, 13/13 disk boots`.
For a custom service or home selection, the check instead boots both
installations and reads back every declared file. A one-line prompt
override alone still runs the full default test.

## Not yet

- Recipes for external packages
- Return to more than one previous system, and arbitrary data migrations
- Secure Boot or real hardware
- A desktop and the console in one installation. [KDE Plasma](https://lkjsxc.github.io/valvaliaos/installed.html), borrowed from Alpine Linux, installs on its own virtual disk. A separate [work disk](https://lkjsxc.github.io/valvaliaos/work.html) can keep files.
