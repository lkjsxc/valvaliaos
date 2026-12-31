---
title: Declare a ValvaliaOS system
description: Change the host name, files, services and boot settings, preview the result and install it
---

# Declare a ValvaliaOS system

One valvalia description covers the host name, the files in `/etc`, the
users and groups, the time zone and locale, the services with their file
access, the author's home files, the kernel options and the disk layout. The builder, installer and init all compile the same
description. ValvaliaOS runs in QEMU only for now.

To change a running console, see [Apply a change](apply.html). Its
[four definitions](fields.html#live-console-definitions) extend the
installed selection.

- [System defaults](https://github.com/lkjsxc/valvaliaos/blob/main/src/system.vva)
  hold the shipped services and installation.
- [Home defaults](https://github.com/lkjsxc/valvaliaos/blob/main/src/profile.vva)
  hold the console settings.
- [Your selection](https://github.com/lkjsxc/valvaliaos/blob/main/src/selection.vva)
  receives those defaults and returns the system to build. This is the
  only file you need to edit.
- [The previous selection](https://github.com/lkjsxc/valvaliaos/blob/main/src/previous.vva)
  is installed next to it, so that you can [return to it](rollback.html).

For a KDE Plasma installation, see [Choose the desktop settings](desktop-settings.html).
The console and desktop use separate disks.

## Change the system

[Set up the compiler and paths](setup.html) first. Then start from the
[example selection](https://github.com/lkjsxc/valvaliaos/blob/main/examples/selection.vva).

```sh
cp src/selection.vva target/selection.backup
cp examples/selection.vva src/selection.vva
```

The example sets the host name and time zone, and adds a file in `/etc` and a group.
It renames the reader service and its user, starts it second and approves wider access
for it. It also changes the prompt, adds a home file, shows kernel errors and lengthens the restart
delay. Every field that it leaves out keeps its default.

```rust
pub fn select(mut defaults: System) -> System {
    // Host, time zone and groups
    defaults.hostname = "workstation";
    defaults.timezone = "UTC+09:00";
    defaults.etc = vec![Seed { name: "app.conf", text: "color=off\nretries=3\n" }];
    defaults.groups.push(Group { name: "editors", gid: 150, members: vec!["author"] });

    // Services
    defaults.reader.executable = "reader";
    defaults.reader.user = "visitor";
    defaults.reader.after = Some("editor");
    defaults.reader.restart = Restart::Once;
    defaults.allow_viewer_to_replace_notes();

    // Home
    defaults.home = Profile {
        prompt: "author>\n",
        extra: vec![Seed { name: "readme", text: "Type services to see the declared access.\n" }],
        ..defaults.home
    };
    defaults
}

pub fn install(mut defaults: Installation) -> Installation {
    defaults.boot.quiet = false;
    defaults.boot.log_level = Some(4);
    defaults.boot.panic_seconds = 5;
    defaults
}
```

## Preview the result

The preview prints the selected system. It can write only to standard
output and set its exit status, so it cannot change a file or a disk.

```sh
"$VALVALIA_COMPILER" run src/preview.vva --engine interpreter --grant out --grant status
```

The first part lists what differs from the defaults.

```text
Changes from the defaults
  host name         valvaliaos      -> workstation
  time zone         UTC             -> UTC+09:00
  reader program    viewer          -> reader
  reader user       guest           -> visitor
  reader access     can read notes  -> can read and replace notes
  reader restart    never           -> once
  start order       reader first    -> writer first
  kernel messages   quiet           -> level 4
  restart on panic  after 1 second  -> after 5 seconds
  group editors added, GID 150, members author
  /etc/app.conf added, 2 lines
     1  color=off
     2  retries=3
  prompt changed, 1 line
     1  author>
  readme added, 1 line
     1  Type services to see the declared access.
```

The rest lists the whole system. The last part shows what changes if you
[return to the previous system](rollback.html). The preview compares
declarations only. It does not read an installed disk.

## Build and install it

```sh
./check --iso target/selected.iso
```

The check builds the ISO twice and compares the two. It installs each on its
own blank virtual disk, compares the disks, boots both and reads back every
declared home file. It also starts the previous system and returns to the
current one. It then keeps the ISO under the name you gave, which must
be new. To install it on your own virtual disk, follow the
[installation guide](install.html#install-on-a-fresh-disk) with this file name.

A new selection needs a new installation on a blank disk. ValvaliaOS cannot
apply it to an installed system yet.

## What you can declare

| Subject | What you set |
|---|---|
| [Host name and `/etc`](host.html) | The Linux host name and up to 32 configuration files |
| [Users and groups](accounts.html) | Names, numbers and groups of the Linux users |
| [Time zone and locale](accounts.html#time-zone) | A fixed offset from UTC, and `C` or `C.UTF-8` |
| [Services](fields.html#services) | Program names, users and access of the two services |
| [Order and restart](services.html) | Which service starts first, and whether init may start it again |
| [Home](fields.html#home) | Console settings and your own files |
| [Boot](fields.html#boot) | [Kernel messages](services.html#kernel-messages) and the restart after a kernel panic |
| [Network](network.html) | Interface, address, gateway and name servers, or DHCP |
| [Saved builds](storage.html) | How many builds to keep before the oldest are removed |
| [jq, sort and wc](tools.html) | Which of these programs to add, and the file each one receives |
| [Your own program](program.html) | One static Linux program with its digest and input |

[Declaration fields](fields.html) lists each field with its rules.

## When a selection is refused

The compiler refuses access that was not approved. If a service requests write
access while the policy still grants read access, the types differ and nothing
runs. In the output below, `ReadOnly` is the grant and `ReadWrite` is the request.

```text
system.vva:12:17: E_TYPE inference requires different declaration identities: system::ReadOnly and system::ReadWrite
```

Setting the write flag directly in a selection is also refused.

```text
E_PRIVACY field system::Service::writable is private
```

The preview checks the values. It lists every problem with its field and exits
with status 1. This is the output for a selection with three mistakes.

```text
Selection refused. Nothing was built.
  writer.user         Both services use author. Choose two users.
  home.aliases        Line 2. ls is already defined.
  boot.panic_seconds  Use 0 to 600.
Edit src/selection.vva and run the preview again.
```

A mistake in `src/previous.vva` is reported in the same way, under
`Previous selection refused. Nothing was built.`

## Return to the defaults

```sh
cp target/selection.backup src/selection.vva
```

The preview then begins with `No changes from the defaults.`
