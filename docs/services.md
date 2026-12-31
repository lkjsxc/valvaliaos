---
title: Declare service order, restart and kernel messages
description: Choose which service starts first, whether init may start it again and which kernel messages appear
---

# Declare service order, restart and kernel messages

The system starts two services at boot, a reader and a writer. By default they run the programs `viewer` and
`editor`. A selection can set which one starts first and whether init may start it a second time. It can
also set which kernel messages appear on the serial port.

Both services are short. They check their access to a shared note at every start of the system and then end,
before the [console](console.html) opens.

On a [live console disk](apply.html), you can also start file readers that
stay running. The `services` command lists their accounts and process IDs.

## Set the values

In `src/selection.vva`, replace both functions with these.

```rust
pub fn select(mut defaults: System) -> System {
    defaults.reader.after = Some("editor");
    defaults.reader.restart = crate::system::Restart::Once;
    defaults.writer.restart = crate::system::Restart::Never;
    defaults
}

pub fn install(mut defaults: Installation) -> Installation {
    defaults.boot.quiet = false;
    defaults.boot.log_level = Some(4);
    defaults.boot.panic_seconds = 5;
    defaults
}
```

The editor now starts first. Init may start the viewer a second time, but not the editor. Linux shows its
errors on the serial port and restarts five seconds after a kernel panic.

## Preview the change

```sh
"$VALVALIA_COMPILER" run src/preview.vva --engine interpreter --grant out --grant status
```

The preview begins with these changes.

```text
Changes from the defaults
  reader restart    never           -> once
  writer restart    once            -> never
  start order       reader first    -> writer first
  kernel messages   quiet           -> level 4
  restart on panic  after 1 second  -> after 5 seconds
```

Further down, it lists the services in the order in which they start.

```text
Services, in start order
  editor  package editor  user author  can read and replace notes  restart never
  viewer  package viewer  user guest   can read notes              restart once
```

To use the selection, [build an ISO and install it](declaration.html#build-and-install-it)
on a blank virtual disk.

## See it at the start

Init reports both services on the serial port.

```text
valvalia: init pid 1
valvalia: editor started as author
valvalia: viewer started as guest
valvalia: reaped viewer 137, restarted viewer, editor still running
viewer guest notes ro
valvalia: read 0, write denied, still 0
editor author notes rw
valvalia: read 0, write accepted, now 1
valvalia: reader saw 1, both children exited 0
```

In the console, `services` shows the same settings.

```text
valvaliaos> services
editor  user author  can read and replace notes  starts first, restart never
viewer  user guest   can read notes              starts second, restart once
```

## Start order

`after` holds the program name of the service that must start first. Init waits until that service has sent
its first request, and then starts the other one. If you [rename a program](fields.html#services), use its new name.

If neither service has `after`, the reader starts first. Only one of the two can have it.

The order applies to the start only. Init always answers the reader's access check before the writer
replaces the note.

## Restart

| Value | Meaning |
|---|---|
| `Restart::Once` | Init may start the service one more time. This is the default for the writer. |
| `Restart::Never` | Init starts the service once. This is the default for the reader. |

A second start is possible only before the service has replaced the note. Init never repeats a
replacement, and it does not start a service again that has ended successfully.

To show that this works, init stops each service with `Once` on purpose after its first read and starts it again.
The number 137 in the line above records that stop. The new process has the same user and groups and reads the
original note.

If a service ends before its first read, init uses the second start for that.

```text
valvalia: viewer stopped before its first read, starting it again
```

If no start is left, the start of the system fails and the console does not open.

```text
valvalia: viewer could not start as guest
```

## Kernel messages

`log_level` is a number from 1 to 8. Linux shows the messages below that number, so a higher number shows more.

| Level | Shows |
|---|---|
| 1 to 3 | Emergencies, then also alerts, then also critical errors |
| 4 | Also errors |
| 5 | Also warnings |
| 6 | Also notices |
| 7 | Also information, such as the devices that Linux finds |
| 8 | Also debug messages |

Set `quiet` to `false` when you set a level. Without a level, `quiet` leaves the choice to your kernel. `true`
hides most messages and `false` shows its normal amount.

Kernel messages use the same serial port as the console, so they can appear between its lines. The ISO also
uses these settings while it installs. The [previous system](rollback.html) has its own.
