---
title: Declare a ValvaliaOS system
---

# Declare a ValvaliaOS system

One valvalia description covers the services, their users and file access,
the author's home files, the kernel options, the disk layout and the two
installed generations. The builder, installer and init all compile the same
description. ValvaliaOS runs in QEMU only for now.

- [System defaults](https://github.com/lkjsxc/valvaliaos/blob/main/src/system.vva)
  hold the shipped services and installation.
- [Home defaults](https://github.com/lkjsxc/valvaliaos/blob/main/src/profile.vva)
  hold the console settings.
- [Your selection](https://github.com/lkjsxc/valvaliaos/blob/main/src/selection.vva)
  receives those defaults and returns the system to build. This is the
  only file you need to edit.

## Change the system

Follow the [setup instructions](./#boot-a-test-guest) through the two
`export` commands. Then start from the
[example selection](https://github.com/lkjsxc/valvaliaos/blob/main/examples/selection.vva).

```sh
cp src/selection.vva target/selection.backup
cp examples/selection.vva src/selection.vva
```

The example changes two values of the reader service, approves wider access
for it, adds a home file and lengthens the restart delay. Every field that
it leaves out keeps its default.

```rust
pub fn select(mut defaults: System) -> System {
    defaults.reader.user = "visitor";
    defaults.reader.executable = "reader";
    defaults.allow_viewer_to_replace_notes();
    defaults.home = Profile {
        prompt: "author>\n",
        extra: vec![Seed { name: "readme", text: "Type services to see the declared access.\n" }],
        ..defaults.home
    };
    defaults
}

pub fn install(defaults: Installation) -> Installation {
    Installation { boot: Boot { panic_seconds: 5, ..defaults.boot }, ..defaults }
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
  reader program    viewer          -> reader
  reader user       guest           -> visitor
  reader access     can read notes  -> can read and replace notes
  restart on panic  after 1 second  -> after 5 seconds
  prompt changed, 1 line
     1  author>
  readme added, 1 line
     1  Type services to see the declared access.
```

The rest lists all services, home files and installation settings. The
comparison is with the shipped defaults. It does not read an installed disk.

## Build and install it

```sh
./check --iso target/selected.iso
```

The check builds the ISO twice and compares the two. It installs each on its
own blank virtual disk, compares the disks, boots both and reads back every
declared home file. It then keeps the ISO under the name you gave, which must
be new. To install it on your own virtual disk, follow the
[installation guide](install.html#install-on-a-fresh-disk) with this file name.

A new selection needs a new installation on a blank disk. ValvaliaOS cannot
apply it to an installed system yet.

## What you can declare

| Field | Value |
|---|---|
| `reader.executable`, `writer.executable` | Program name in the guest. The two must differ. |
| `reader.user`, `writer.user` | User name within the supervisor. The two must differ. The writer's user owns the home. |
| `defaults.allow_viewer_to_replace_notes()` | Lets the reader replace `notes` as well as read it. |
| `home.prompt` | One line of 1 to 40 characters. |
| `home.greeting` | Text shown when the console starts. |
| `home.aliases` | One `NAME = COMMAND` per line. |
| `home.startup` | Up to 10 commands to run when the console starts, one per line. |
| `home.extra` | More home files. The limit is 32 files including the four settings. |
| `boot.quiet` | `true` hides most kernel messages on the serial port. |
| `boot.panic_seconds` | Seconds before a restart after a kernel panic, 0 to 600. With 0 it does not restart. The QEMU command in the guide exits instead of restarting. |

The declaration also holds the loader, the installer, the disk layout and the
storage versions. This version accepts only their defaults, and the preview
refuses other values.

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

## Return to the defaults

```sh
cp target/selection.backup src/selection.vva
```

The preview then begins with `No changes from the defaults.`
