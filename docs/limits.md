---
title: What is not proven
description: What the ValvaliaOS tests show, where they stop and what is not available
---

# What is not proven

ValvaliaOS is a test system. Use it only in QEMU with a disposable virtual disk. This page
separates what the [check](setup.html) tests from what nobody has shown yet.

## What the check tests

| Subject | Test |
|---|---|
| Access rules | The compiler refuses access that is not approved. The running init denies the viewer's write. |
| Repeatable builds | Two separate builds give identical programs, ISOs and installed disks. |
| Damaged builds | A damaged or missing file in the store stops the build. |
| Safe installation | The installer refuses a disk with a single nonzero byte. |
| Service restart | Init replaces a stopped service once while the other one keeps running. Without a declared restart, a service that ends too early makes the start fail. |
| Start order | Init starts the services in the declared order, with either one first. |
| Boot | QEMU starts the console and Plasma installers and their disks under both SeaBIOS and [OVMF](setup.html#use-uefi). |
| Upgrades | Version 1 refuses a damaged replay record. Under both SeaBIOS and OVMF, [all 14 disks stopped once and all 45 stopped twice](upgrades.html#stop-before-each-write) recovered. |
| Home | Edits, restored defaults and the reset of a damaged home are checked after restarts. |
| [Live console ISO](console-iso.html) | The installer checks all 128 MiB. We tried an empty disk, a smaller disk, a change to the last byte and a second installation on a used disk. |
| [Live changes](apply.html) | With the default selection, `./check --live` checks a preview, a reader, a file change, rollback and a restart. It refuses to remove an account that the reader needs. |
| Previous system | A disk with a changed selection starts the previous system and [returns to the current one](rollback.html). Each keeps its own home. |
| Saved builds | Old builds are removed without harming the others, and a [restored ISO](storage.html) is identical to the original. Damaged or missing data stops the cleanup. |
| Users and groups | Both services run with their declared user and group numbers, and Linux reports the same numbers back. |
| Echo test | One service exchanges a message with an [isolated test server](echo.html). Init refuses the other service. |
| Linux programs | Unmodified jq 1.8.1, and `sort` and `wc` from BusyBox 1.36.1, [run from the console](tools.html) with a declared input. |
| Graphical session | A [separate image](desktop.html) with borrowed packages starts a KDE Plasma desktop. A virtual keyboard opens its launcher and starts a calculator. |
| Desktop sound and files | On the installed desktop, a PipeWire test tone reached both channels of the virtual sound card. The document portal shared a test file. [All four settings](installed.html#what-was-tested) passed. |
| Desktop settings | We started one disk with the [current settings, the previous settings and the current ones again](desktop-settings.html#try-the-previous-settings). The disk stayed the same. |
| [Installer choice](desktop-settings.html#choose-in-the-installer) | We built the default ISO, the example ISO and one with both choices twice on the same host. Each pair matched byte for byte. |
| Installed desktop | The [Plasma installer](installed.html) checks only the chosen files on the ISO. It refuses a disk that is not empty. With QEMU set to `Nehalem`, all [20 starts](installed.html#what-was-tested) with sound and the portal passed. The earlier CPU setting passed 17 of 20. |

For a selection with other services or home files, the check boots two installations and
reads back every declared file. The upgrade tests run only with the default services and home files. The prompt and boot settings may differ.

For the ordinary installation and upgrade checks, the host compares the whole
disk with an independent expectation after each boot. On a separate copy of
the live disk it checks the running console and the result after a restart.
For some custom selections, such as one with an extra home file, the live
test only checks that the command is available.

## Where the tests stop

- **Real hardware and Secure Boot.** Both firmware tests run in QEMU with Secure Boot off.
- **Power loss.** The tests stop the QEMU process. They do not cut power or leave a
  sector half written.
- **Interrupted live changes.** With small definitions we stopped QEMU
  during the [revision write](design.html#applying-a-live-edit) and during
  rollback. With larger definitions we also stopped it at each of four
  data writes. All eight restarts kept the last accepted settings. All
  eight retries worked. An earlier test missed a write in its log. We
  recovered that disk separately and repeated the test with the full log.
  In a separate file test we tried all 256 combinations of old and new
  sectors in a page. This models incomplete writes on the host.
- **[Live changes](apply.html).** The current console on a disk made with
  `./check --live` or the [live installer](console-iso.html) can add service
  accounts, file readers, cached programs and text files in `/etc` or
  your home. The definitions share the
  [home limits](commands.html) with your other edits. The disk keeps the current
  and immediately preceding settings. The previous system selected
  at boot skips these settings.
  Use trusted definitions. A function that never returns can hold up the console.
  The [timings](timing.html) cover small edits with programs already on disk.
- **Desktop shutdown.** Use [poweroff in Konsole](installed.html#shut-down).
  With elogind 255.22 the virtual power button caused a helper to stop on signal 11.
  With 255.24, QEMU shut down cleanly under both firmware settings. When a terminal was
  in `/work`, the guest kept the disk mounted. We left the directory and ran `poweroff`.
- **Sound.** During login, QEMU sometimes repeated part of the test sound or left gaps.
  The test now prepares the tones first and waits for the desktop to settle.
  In one later start the last three tones still arrived 43 ms early. The test allows 10 ms.
  Our longest test lasted [three minutes](installed.html#what-was-tested).
  We checked the recording from the virtual sound card. We did not try speakers.
- **[Japanese input](desktop-settings.html#change-the-desktop).** We tried Anthy in Konsole
  and the Plasma launcher with a US keyboard. Fcitx 5.1.16 warned about Wayland before
  it was ready. With 5.1.23 the startup check passed.
- **Desktop files.** We filled the [work disk](work.html#if-the-disk-fills-up) in QEMU,
  freed space and read the old and new files after a restart. We did not test power loss
  or repair. Both settings use the same user ID when they mount this disk.
- **[SSH from the host](ssh.html).** Only the installed desktop in QEMU supports it.
  Each boot makes a new server identity. Anyone at the QEMU window can still
  [log in locally](desktop-settings.html#fields) without a password.
- **Interrupted home changes.** A new live disk keeps [two copies of saved edits](save-time.html#if-qemu-stops-during-a-change).
  You can still lose the latest edit. Damage to both copies or their marker can
  prevent the console from opening your home. The standard console, the previous
  system and older disks have one copy. An interruption can lose all their edits.
- **A system that does not reach its console.** You choose the previous system in the console, so a
  current system that stops earlier cannot be left that way.
- **Isolation of services.** Init decides about requests on its own pipes. The services run as separate Linux
  users, but the test does not show that Linux would stop a hostile program.
- **Time zone and locale in programs.** The desktop's `date` command read the selected offset.
  Other programs may read their own settings.
- **Network time and firewall.** We checked the rules Linux loaded and synchronized the clock
  with a local test server. We did not test an internet time source or all kinds of traffic.
- **Isolation of Linux programs.** They run with full privileges in the guest. The declaration chooses their input
  and does not limit what they can do.
- **Internet access.** The check keeps its guests off the internet. A name lookup and a download from one
  public page were tried by hand.
- **Trust in the store.** Digests detect damage. Someone who can write to the store can
  replace both a file and its digest.
- **Other computers.** The result depends on the kernel that you supply. The test uses QEMU 8.2.2 and the
  Ubuntu kernel 6.8.0-151-generic.

## What is not available

- Incoming connections and a firewall on the console, and IPv6
- Encrypted connections in the console
- A package system for other projects
- Further boot services or a choice of server programs for the live readers
- Replacing the whole `src/selection.vva` on an installed system
- Return to a system older than the previous one
- Data migrations other than the tested one
- Passwords, logins and home directories for more users
- Daylight saving time, and locales for languages
- A desktop and the console in one installation. The [installed desktop](installed.html) has its own disk.
- A persistent home directory and verified audible sound in the installed desktop. Its two sets of settings share one system.
- A reliable [second login after Log Out](desktop-starts.html#after-log-out) in the installed desktop. Restart QEMU first.
