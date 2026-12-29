---
title: Use the ValvaliaOS console
description: Keep notes, change the settings and move your home to a new installation
---

# Use the ValvaliaOS console

Version 1 opens a console on the serial port after the service checks. It
works on text files in one home. It runs its own commands and one
[declared Linux program](program.html).

[Install ValvaliaOS in QEMU](install.html) first. At every start the console
prints the greeting and a summary.

```text
ValvaliaOS console. Type help for the commands.
ValvaliaOS version 1, home of author
  system       current, host valvaliaos
  files        4, all default
  saved edits  none
  services     viewer and editor passed their checks
  network      eth0, 10.0.2.15/24
valvaliaos>
```

Your edits are saved on the virtual disk and remain after a restart. Wait for
the response to a change before you stop the virtual machine. An interrupted
change can make all saved edits unreadable. The current and the
[previous system](rollback.html) each keep their own edits.

## Keep a task list

`task`, `tasks` and `done` are aliases for commands on the file `todo`.

```text
valvaliaos> task Review the service list
Created todo with 1 line.
valvaliaos> task Try the upgrade
Added line 2 to todo.
valvaliaos> tasks
   1  Review the service list
   2  Try the upgrade
valvaliaos> done 1
Dropped line 1 of todo: Review the service list
```

`note` adds a line to the file `inbox` in the same way. `find` searches all files.
For longer changes, use `edit todo`. Type `.help` in the editor for its commands.
[Console commands](commands.html) lists every command.

## Change the settings

| File | Controls |
|---|---|
| `prompt` | The text before each command. `{user}`, `{version}` and `{edits}` show current values. |
| `greeting` | The text shown at the start |
| `aliases` | Short names for commands, one `NAME = COMMAND` per line |
| `startup` | Commands that run at the start, such as `status` or `number todo` |

`edit` changes a file, `compare` shows how it differs from its default and
`remove` restores the default.

```text
valvaliaos> add aliases st = status
Added line 17 to aliases.
valvaliaos> compare aliases
Changes to aliases
  +  17  st = status
valvaliaos> remove aliases
Restored the default aliases.
```

## Move your home to a new installation

`declare` prints your settings and files as valvalia code.

```text
valvaliaos> declare
// Your home. In src/selection.vva, put this inside select, before the
// last line. Replace any other line that sets defaults.home.
    defaults.home = Profile {
        extra: vec![
            Seed { name: "todo", text: "Try the upgrade\n" },
        ],
        ..defaults.home
    };
```

Copy the block into your [selection](declaration.html), preview it and build a new
ISO. A system installed from that ISO starts with these files as its defaults.

## Limits

The home holds up to 32 files, and all saved edits together use up to 16 KiB. Files
hold printable ASCII, tabs and line feeds. History lasts until the virtual
machine stops. Version 2 has no console.
