---
title: ValvaliaOS
description: A small Linux system described in one language, with its own init, installer and console
---

# ValvaliaOS

ValvaliaOS builds a small Linux system from one description written in
[valvalia](https://github.com/lkjsxc/valvalia). The description covers the
host name, the files in `/etc`, the users and groups, the time zone, the services, the
user's home, the network, the boot settings and the disk. A preview shows every change before you build, and
the installed disk keeps your previous system. Like NixOS, it describes the whole
system in one language. It contains no Nix, NixOS or systemd.

The init process, services, console, builder and installer are written in
valvalia. The kernel is Linux. The system runs in QEMU for now and
reaches the network through it.

```rust
pub fn select(mut defaults: System) -> System {
    defaults.hostname = "workstation";
    defaults.home = Profile { prompt: "author>\n", ..defaults.home };
    defaults
}
```

This selection sets the host name and the console prompt and keeps every other
default. The preview shows both changes or explains why a value is refused.
{: #preview-an-approved-change}

## Start here

You need x86-64 Linux with QEMU. Use a disposable virtual disk only.
{: #run-valvaliaos-in-qemu}

To try the console system without building it, use the [ready-made ISO](release.html). To build it yourself, follow these steps.

1. {: #boot-a-test-guest}[Set up and run the check](setup.html) to build the system and test it in QEMU.
2. [Install in QEMU](install.html) to keep an installed system and use it.
3. [Declare a system](declaration.html) to change it and build your own.

To try a change while the guest is running, [make a live console disk](apply.html)
or [install it from a CD](console-iso.html).
See [how long each change takes](timing.html).

## Find a topic

- [Host name and `/etc` files](host.html) shows how to set the host name and add
  configuration files.
- [Control disk use](storage.html) shows which builds are kept, the space they need and
  how to restore one.
- [Service order, restart and kernel messages](services.html) shows how to control the start
  of the system.
- [Set up the network](network.html) connects the system and changes its address.
- [Return to the previous system](rollback.html) keeps an earlier selection on the
  same disk.
- [Use jq, sort and wc](tools.html) adds ready-made programs, and [Run a Linux program](program.html)
  adds one of your own.
- [Install KDE Plasma](installed.html) puts a desktop with borrowed packages on its own virtual disk.
- [Choose the desktop settings](desktop-settings.html) adds Japanese input, fonts, home files and more. Start the same disk with either selection.
- [Keep files in /work](work.html) adds a separate virtual disk to the installed desktop.
- [Use SSH from the host](ssh.html) opens a terminal on the installed desktop.
- [Use the console](console.html) to keep notes, change settings and move your home to
  a new installation.
- {: #try-a-refused-edit}[Declaration fields](fields.html) lists every value you can change and
  [why a selection is refused](declaration.html#when-a-selection-is-refused).
- [Console commands](commands.html) lists all commands, editor commands and limits.
- {: #read-the-declaration}[From description to disk](design.html) explains the declaration, the build, the
  disk layout and the start of the system.
- {: #follow-the-two-interrupted-upgrades}[Interrupted upgrades](upgrades.html) follows recovery after QEMU stops during an upgrade.

## What is not covered

ValvaliaOS is a test system. It has not been run on real hardware or
through a power loss. It keeps one previous system and has no package system for other
projects. The installed desktop is separate from the console system. Its home directory is temporary.
[What is not proven](limits.html) lists what the tests show and where they stop.
