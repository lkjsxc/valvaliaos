---
title: Console commands
description: All ValvaliaOS console commands, editor commands, settings files and limits
---

# Console commands

[Use the console](console.html) shows common tasks. This page is the full list.

## Commands

`help` prints this list.

```text
Commands
  files             List the files in your home
  show NAME         Print a file
  number NAME       Print a file with line numbers
  edit NAME         Change a file or create a new one
  add NAME TEXT     Add a line to a file or create a new one
  drop NAME NUMBER  Delete one line of a file
  copy NAME NEW     Copy a file to a new name
  remove NAME       Remove your file or restore a default
  find TEXT         Search all files
  compare NAME      Show your changes to a default file
  declare           Print your home as valvalia code
  status            Show the system and the state of your home
  services          List the declared services and their access
  apply --help      Show how to apply settings on a live disk
  query NAME FILE   Ask a running reader for a file in /etc
  etc [NAME]        List the files in /etc or print one
  network           Show the network settings
  lookup HOST       Find the IPv4 address of a host
  fetch URL NAME    Save a text page from the network as a new file
  programs          List the declared programs and their input
  run NAME          Run a declared program
  history [TEXT]    List recent commands, or only those with TEXT
  !!  !NUMBER       Run the last command or one from history again
  boot SYSTEM       Use the current or previous system from the next start
  upgrade           Select version 2 for the next start only
  help              Show this list

The files prompt, greeting, aliases and startup hold the console settings.
Use edit to change them. Type show aliases to see the short names.
If output stops after Ctrl+S, press Ctrl+Q.
To stop the virtual machine in QEMU, press Ctrl+A, then X.
```

On a [live disk](apply.html), `apply --preview` checks edits in your home.
Use `apply` to put them into effect and `apply --rollback` to return to the
previous settings. Use `services` to find a reader and `query NAME FILE`
to ask it for a declared file in `/etc`. For a [home file](apply.html#add-a-file-to-your-home),
use `show NAME`. Edit `files.vva` to change it. See the
[four definitions and their limits](fields.html#live-console-definitions).

`SYSTEM` is `current` or `previous`. [Return to the previous system](rollback.html)
explains the choice, and [Host name and `/etc` files](host.html#read-the-files-in-the-guest)
shows `etc`.

`remove` works at once and does not ask. `find` and `history` ignore upper and lower
case. After a mistyped command, the console suggests the nearest name if exactly one is close.

## Network commands

| Command | Rules |
|---|---|
| `network` | Shows the declared settings. It does not test the connection. |
| `lookup HOST` | Asks the declared name servers over TCP and prints one IPv4 address. |
| `fetch URL NAME` | Loads `http://HOST/PATH` from port 80 and saves it as a new file in your home. |

`HOST` can be a name or, for `fetch`, an IPv4 address. A URL has no port, user name or `#`
part. `fetch` saves only a complete page of printable ASCII, tabs and line feeds, up to 16 KiB
and only if the home has space for it. Any error leaves the home unchanged. Neither command
can run at the start.

## Editor

`edit NAME` opens a line editor. Use `.save` to save and close.
Use `.cancel` to close without saving.

On a [live disk](apply.html) the editor also offers [`.apply`](save-time.html)
for the [four settings files](fields.html#live-console-definitions).
It saves the open file, closes the editor and tries every pending change.
Even if you made no new edits it will try changes saved earlier.
You can use `.save` and then `apply --preview` to check them first.

```text
Editor commands
  .list                  Show every line with its number
  .change NUMBER TEXT    Replace a line
  .insert NUMBER TEXT    Add a line before that number
  .delete NUMBER         Delete a line
  .save                  Save and close
  .cancel                Close without saving
  .help                  Show this list

Any other text is added as a new last line. Enter alone adds an empty line.
To add a line that begins with a period, type two periods.
If output stops after Ctrl+S, press Ctrl+Q.
```

## Settings files

| File | Rules |
|---|---|
| `prompt` | Only the first line is used. It has 1 to 40 characters. `{user}` is the owner, `{version}` the system version and `{edits}` the number of files with saved edits. |
| `greeting` | Any text. A change appears at the next start. |
| `aliases` | One `NAME = COMMAND` per line. A name has 1 to 20 letters, digits or dashes and cannot be a console command. Words typed after the alias are added to the command. |
| `startup` | Up to 10 commands. Only `files`, `show`, `number`, `find`, `compare`, `status`, `services` and `network` may run at the start. |

Lines in `aliases` and `startup` that begin with `#` are comments. The console names each line that it ignores and
the reason. `remove` restores a default.

## Default aliases

| Alias | Command |
|---|---|
| `ls` | `files` |
| `cat` | `show` |
| `vi` | `edit` |
| `nano` | `edit` |
| `rm` | `remove` |
| `h` | `history` |
| `todo` | `edit todo` |
| `ll` | `files` |
| `cp` | `copy` |
| `grep` | `find` |
| `diff` | `compare` |
| `task` | `add todo` |
| `tasks` | `number todo` |
| `done` | `drop todo` |
| `note` | `add inbox` |

## File states

`files` shows one of these states for each file.

| State | Meaning |
|---|---|
| `default` | Declared, with no saved edit |
| `changed` | Declared, with a saved edit |
| `yours` | Not declared. You created it in the console. |

## If the saved edits are damaged

On a new [live disk](apply.html) the console can start with one of
[two copies](design.html#the-home). It tells you when that happens.

> One copy of your saved edits is damaged. Check your files before applying changes.

Your latest edit may be missing. Use `files` and `show NAME` to check your
work, then `apply --preview` to see what would change. The next save
writes a fresh copy.

If the console cannot open your home, it leaves the disk alone. Only
then can you use `reset home`. If you confirm with `yes`, you lose all
saved edits and get the defaults. Old bytes can remain on disk.

## Limits

| Item | Limit |
|---|---|
| Files in the home | 32, including the four settings, definitions and live files |
| Home files from `files.vva` | 16 KiB in total, saved with the live settings |
| All saved edits together | 16 KiB |
| File name | 1 to 63 letters, digits, dots, dashes or underscores |
| File contents | Printable ASCII, tabs and line feeds |
| Typed line | 1,000 characters |
| History | The last 50 commands, until the virtual machine stops |
