---
title: Declaration fields
description: Every value that a ValvaliaOS selection can change, with its rules
---

# Declaration fields

Set these fields in
[your selection](https://github.com/lkjsxc/valvaliaos/blob/main/src/selection.vva).
Fields that you leave out keep their defaults. [Declare a system](declaration.html)
shows how to change, preview and install a selection.

Set `plasma` to choose the [desktop settings](desktop-settings.html#fields).
Only the [Plasma installer](installed.html) uses that field.

## Live console definitions

On a [live disk](apply.html), put these files in your home. Each defines
one public function with the same name as the file, without `.vva`. It
takes no arguments and returns a vector of pairs. Names in each list
must be unique. Use `apply --preview` to check all pending edits together.

| File | Pair | Rules |
|---|---|---|
| `users.vva` | Account and UID | Use a free UID from 1 to 65533. The account needs the `users` group. Live accounts and [additional installed accounts](#users-and-groups) share 14 places. |
| `services.vva` | Reader and account | Up to 32 readers. A reader needs an installed or live account. A change to its UID restarts it. |
| `programs.vva` | Program and input | Choose a cached `jq`, `sort` or `wc` that the installation has left out. Save its input in your home or include it in `files.vva`. |
| `files.vva` | File name and text | Use a new name in `/etc` other than `localtime`, or `home/NAME` for a new file in your home. |

In `/etc` the installed and live extra files share 32 places and 16 KiB.
[Live home files](apply.html#add-a-file-to-your-home) have their own 16 KiB
in the settings area and count towards the [32 names](commands.html#limits)
in your home. Use a plain file name without subdirectories. A home file
cannot replace an installed file, your own edits or a definition.

Use `u32` for a UID and `&'static str` for every other value.
Remove a file and run `apply` to drop its entries. To remove an account
in use, change or remove its readers in the same update.

You can [split a list across lines](edit-costs.html#writing-a-pair-on-several-lines).
Here is the same account as in the [console example](apply.html).

```rust
pub fn users() -> Vec<(&'static str, u32)> {
    vec![
        ("helper", 1200),
    ]
}
```

You can keep [a comment](lists.html#adding-a-comment) on its own line
or after an entry. Start the comment with `//`. The console keeps it
when you save. A file change leaves the [running readers](lists.html#changing-one-of-20-files)
in place.

## Host

Set these in `select`, for example `defaults.hostname = "workstation";`.

| Field | Value |
|---|---|
| `hostname` | The Linux host name, 1 to 63 lowercase letters, digits or dashes. It cannot begin or end with a dash. The default is `valvaliaos`. |
| `etc` | Up to 32 files directly in `/etc`, 16 KiB in total. None by default. |
| `timezone` | `UTC` or a fixed offset from `UTC-12:00` to `UTC+14:00` in steps of 15 minutes. The default is `UTC`. |
| `locale` | `C` or `C.UTF-8`. The default is `C`. |

[Host name and `/etc` files](host.html#rules) has the rules for names and contents.

## Services

Set these in `select`, for example `defaults.reader.user = "visitor";`.

| Field | Value |
|---|---|
| `reader.executable`, `writer.executable` | Program name in the guest. The two must differ. |
| `reader.user`, `writer.user` | The Linux user that runs the service. See [Users and groups](#users-and-groups). |
| `reader.after`, `writer.after` | `Some("NAME")` with the program name of the service that must start first, or `None`. Only one of the two can be set. The default is `None` for both, and the reader starts first. |
| `reader.restart`, `writer.restart` | `crate::system::Restart::Once` or `Never`. The defaults are `Never` for the reader and `Once` for the writer. |
| `allow_viewer_to_replace_notes()` | Lets the reader replace `notes` as well as read it. Call it on `defaults`. |

Program names have 1 to 63 letters, digits, dots, dashes or underscores. The names
`dev`, `data`, `home`, `etc`, `usr`, `init`, `launch`, `NOTICE` and `TRAILER!!!` are reserved.
[Service order and restart](services.html) explains `after` and `restart`.

## Users and groups

Set these in `select`. [Users, groups, time zone and locale](accounts.html) has an example.

| Field | Value |
|---|---|
| `reader.user`, `writer.user` | The defaults are `guest` and `author`. The two must differ. The writer's user owns the home. |
| `reader.uid`, `writer.uid` | User numbers. The defaults are 1001 and 1000. |
| `reader.group`, `writer.group` | Main groups. The default for both is `users`. |
| `users` | Up to 14 more users, each an `Account { name, uid, group }`. None by default. |
| `groups` | 1 to 16 groups, each a `Group { name, gid, members }`. The default is `users` with the number 100 and no additional members. |

[The rules](accounts.html#rules) for names, numbers and members are the same for all users and groups.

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
| `boot.quiet` | `true` hides most kernel messages on the serial port. This is the default. |
| `boot.log_level` | `Some(1)` to `Some(8)`. A higher [level](services.html#kernel-messages) shows more kernel messages. It needs `boot.quiet = false`. The default is `None`. |
| `boot.panic_seconds` | Seconds before a restart after a kernel panic, 0 to 600. With 0 it does not restart. The QEMU command in the guide exits instead of restarting. |

## Network

`network` holds one `Network`, or `None` to leave the network unconfigured. The
[network guide](network.html#change-the-settings) shows how to change one field.

| Field | Value |
|---|---|
| `interface` | `eth0` to `eth9`. The default is `eth0`. |
| `address` | `Address::Static { address, gateway }` or `Address::Dhcp`. The default is `10.0.2.15/24` with the gateway `10.0.2.2`. |
| `nameservers` | 1 to 3 different IPv4 addresses, also with DHCP. The default is `10.0.2.3`. |
| `test` | Service and port for the [echo test](echo.html). `None` by default. |

A static address has a prefix from `/1` to `/30`. The gateway must be another address in the
same network. Write IPv4 addresses as four numbers without leading zeros.

## Saved builds

| Field | Value |
|---|---|
| `keep_builds` | How many different builds [the store keeps](storage.html), 1 to 100. The default is 3. |

## Program

| Field | Value |
|---|---|
| `tools` | Up to one each of `Tool::Jq("FILE")`, `Tool::Sort("FILE")` and `Tool::Wc("FILE")`. `FILE` is a declared home file. None by default. See [Use jq, sort and wc](tools.html). |
| `program` | One [static Linux program](program.html) with its file, digest and input. None by default. |

## Fixed in this version

The declaration also holds the loader, the installer, the disk layout and the
storage versions. This version accepts only their defaults, and the preview
refuses other values. The field `previous` is a storage version. It is not the
[previous system](rollback.html).

| Field | Default |
|---|---|
| `bootloader` | `bios.s` |
| `installer` | `install.vva` |
| `disk` | The base system uses the first 65,536 sectors of 512 bytes on `sda`. Data starts at sector 63488 and the home at 63504. A live disk stores tools and settings after this area. |
| `previous` | `Storage::V1` |
| `upgrade` | `Storage::V2(Some(Replay::V1))` |

## Defaults in the source

- [System defaults](https://github.com/lkjsxc/valvaliaos/blob/main/src/system.vva)
- [Home defaults](https://github.com/lkjsxc/valvaliaos/blob/main/src/profile.vva)
- [Example selection](https://github.com/lkjsxc/valvaliaos/blob/main/examples/selection.vva)
