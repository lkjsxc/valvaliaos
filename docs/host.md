---
title: Declare the host name and /etc files
description: Set the host name, add configuration files to /etc and read them in the running system
---

# Declare the host name and /etc files

A selection can set the Linux host name and add files to `/etc`. Both are the same
at every start, because the system creates them again from your declaration.

## Set the values

In `src/selection.vva`, replace the `select` function with this one.

```rust
pub fn select(mut defaults: System) -> System {
    defaults.hostname = "workstation";
    defaults.etc = vec![
        Seed { name: "app.conf", text: "color=off\nretries=3\n" },
    ];
    defaults
}
```

Each `Seed` is one file directly in `/etc`. The name `app.conf` is only an example.
The console and the two services do not read these files. They are for a
[program](program.html) that looks for its configuration in `/etc`.

## Preview the change

```sh
"$VALVALIA_COMPILER" run src/preview.vva --engine interpreter --grant out --grant status
```

The preview begins with these changes.

```text
Changes from the defaults
  host name  valvaliaos  -> workstation
  /etc/app.conf added, 2 lines
     1  color=off
     2  retries=3
```

To use the selection, [build an ISO and install it](declaration.html#build-and-install-it)
on a blank virtual disk. To keep your present selection on the same disk,
[save it as the previous system](rollback.html) before you edit.

## Read the files in the guest

`status` shows the host name. `etc` lists the files, and `etc NAME` prints one.

```text
valvaliaos> etc
hostname     1 line   generated
hosts        2 lines  generated
resolv.conf  1 line   generated
passwd       3 lines  generated
group        2 lines  generated
timezone     1 line   generated
locale.conf  1 line   generated
os-release   6 lines  generated
app.conf     2 lines  declared
valvaliaos> etc app.conf
color=off
retries=3
```

ValvaliaOS generates the first seven files from the declared host name,
[network](network.html), and [users, time zone and locale](accounts.html). The preview shows
those values instead of the generated files. A further generated file, `localtime`, holds the time zone
in binary form, so the list leaves it out.

`os-release` holds the name and web address of ValvaliaOS and the name of its icon. Programs such as fastfetch read it
to identify the system. It is the same in every selection.

## Rules

| Item | Rule |
|---|---|
| Host name | 1 to 63 lowercase letters, digits or dashes. It cannot begin or end with a dash. |
| Number of files | Up to 32, in addition to the generated files |
| File name | 1 to 63 letters, digits, dots, dashes or underscores. No subdirectories. |
| Reserved names | `hostname`, `passwd`, `group`, `hosts`, `resolv.conf`, `timezone`, `localtime`, `locale.conf` and `os-release` |
| Contents | Printable ASCII, tabs and line feeds. All files together hold up to 16 KiB. |
| Mode | 0644, so every user can read them |

Do not put passwords or keys in these files. Their text is part of the ISO and
the installed disk, and it is not encrypted.

A program can change a file in `/etc` while the system runs. The declared text returns
at the next start. To change a file for good, change the declaration.
