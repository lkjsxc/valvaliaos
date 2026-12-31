---
title: Declare users, groups, time zone and locale
description: Set the Linux users and groups of the guest, its time zone and its locale, and read them in the running system
---

# Declare users, groups, time zone and locale

A selection can set the Linux users and groups of the guest, a fixed time zone and the
locale. ValvaliaOS creates the matching files in `/etc` from it at every start.

To add a service account while the console is running, [edit `users.vva`](apply.html#change-the-account).

## Set the values

In `src/selection.vva`, replace the `select` function with this one.

```rust
pub fn select(mut defaults: System) -> System {
    defaults.groups = vec![
        crate::system::Group { name: "users", gid: 100, members: Vec::new() },
        crate::system::Group { name: "editors", gid: 150, members: vec!["author"] },
    ];
    defaults.users = vec![
        crate::system::Account { name: "backup", uid: 1002, group: "users" },
    ];
    defaults.timezone = "UTC+09:00";
    defaults.locale = "C.UTF-8";
    defaults
}
```

This adds the group `editors` with `author` as a member, and a user named `backup`. The list in
`groups` replaces the default list, so it repeats the group `users`.

## Preview the change

```sh
"$VALVALIA_COMPILER" run src/preview.vva --engine interpreter --grant out --grant status
```

The preview begins with these changes.

```text
Changes from the defaults
  time zone  UTC  -> UTC+09:00
  locale     C    -> C.UTF-8
  group editors added, GID 150, members author
  user backup added, UID 1002, group users
```

Further down, it lists every user and group of the system.

```text
Users
  root    UID 0     group root   built in
  guest   UID 1001  group users  runs viewer
  author  UID 1000  group users  runs editor, owns the home
  backup  UID 1002  group users  not used by a service

Groups
  root     GID 0    root
  users    GID 100  guest, author, backup
  editors  GID 150  author
```

To use the selection, [build an ISO and install it](declaration.html#build-and-install-it)
on a blank virtual disk.

## Read the files in the guest

```text
valvaliaos> etc passwd
root:x:0:0:root:/:
guest:x:1001:100::/:/sbin/nologin
author:x:1000:100::/home/author:/sbin/nologin
backup:x:1002:100::/:/sbin/nologin
valvaliaos> etc group
root:x:0:
users:x:100:
editors:x:150:author
```

As usual on Linux, the group file lists only additional members. The main group of a user is the
fourth value in the user's line.

## Users

The two services run as the users `guest` and `author`. You can
[change their names, numbers and groups](fields.html#users-and-groups). The user of the writer owns the home.

Users that you add in `users` have a name, a number and a main group. They have no password, no login and no home
directory. No service runs as one of them yet. They are useful when a program expects a certain user to exist.

The console and a declared [Linux program](program.html) run as `root`, with full privileges.

## Time zone

Use `UTC` or a fixed offset, such as `UTC+09:00` for Japan or `UTC-03:30`. Offsets go from
`UTC-12:00` to `UTC+14:00` in steps of 15 minutes. The offset stays the same all year, so it does not
follow daylight saving time.

A program sees the time zone if it reads `/etc/localtime`. Do not copy the value into the variable `TZ`.
There, `UTC+09:00` means nine hours behind UTC.

## Locale

Use `C` or `C.UTF-8`. Both services and a declared program receive it as the variable `LANG`. With
`C.UTF-8`, a program that supports it can treat text as UTF-8. The console stays in English and accepts
ASCII only.

## Rules

| Item | Rule |
|---|---|
| User or group name | 1 to 31 lowercase letters, digits, dashes or underscores, beginning with a letter. `root` is built in. |
| Number (`uid`, `gid`) | 1 to 65533. No two users and no two groups can have the same number. |
| Users | Up to 14 in addition to the two users of the services |
| Groups | 1 to 16. The main group of each user must be one of them. |
| `members` | Users for whom this is an additional group. Leave out users for whom it is the main group. |
