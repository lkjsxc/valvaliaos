---
title: The first timing comparison
description: Five changes on running ValvaliaOS and NixOS consoles in QEMU
---

# The first timing comparison

These runs used an earlier console. See the [current comparison](timing.html)
for more changes and the [startup costs](live-costs.html) for cached programs.

Start the clock just after saving an edit. Stop when the change takes
effect. We compared `apply` on a [live ValvaliaOS disk](apply.html)
with `nixos-rebuild switch` on NixOS 26.11.

## Time per change on devmain

Each figure is the middle time from three runs on fresh copies of the
installed disks. The percentages show how much of the NixOS time each
ValvaliaOS change took. Both ValvaliaOS columns use the same three NixOS runs.

| Change | ValvaliaOS example | ValvaliaOS with a variable | NixOS |
|---|---:|---:|---:|
| No edits | 1.93 ms (0.00132%) | 2.22 ms (0.00152%) | 146 s |
| Add a service account | 35.8 ms (0.0176%) | 19.6 s (9.63%) | 203 s |
| Change the account of a running service | 32.1 ms (0.0202%) | 16.5 s (10.3%) | 159 s |
| Enable cached jq | 388 ms (0.208%) | 17.2 s (9.18%) | 187 s |
| Change one file in /etc | 12.1 ms (0.00895%) | 17.5 s (13.0%) | 135 s |
| Undo the file change | 7.36 ms (0.0131%) | 8.82 ms (0.0157%) | 56.3 s |

Across the three runs of the ValvaliaOS example, adding a user took
16.2 ms to 104 ms. Enabling jq took 211 ms to 513 ms.

The [console example](apply.html#start-a-file-reader) uses a list of
literal pairs. The console reads that form directly when it can reproduce
the entire definition exactly. In the next column the same function puts
the pair in a local variable. That calls the regular valvalia compiler.
We skipped preview in both cases. Here is the user definition with a variable.

```rust
pub fn users() -> Vec<(&'static str, u32)> { let row: (&'static str, u32) = ("helper", 1200); vec![row] }
```

In the first run, the console sent every changed definition to the
compiler. It took 16.5 s to add a user, 15.2 s to switch the service account,
14.5 s to enable jq, 14.1 s to edit the file and 6.43 ms to restore it.
[Time by step](time-steps.html) shows three runs before and after the
change and which part of the command took longest.
[See the individual times and both clocks](https://github.com/lkjsxc/valvaliaos/blob/main/docs/assets/change-times.csv).

## Preview and reuse

In one separate run with the user definition above, `apply --preview`
took 22.7 s. It checked the change and left the account list alone.
The following `apply` took 17.0 ms. After rollback and a restart, the
console reused the saved result and applied the same edit in 11.9 ms.
Both uses kept the reader running. The table above starts with fresh
edits and includes the time to evaluate them.

## What changed

Both guests started with one reader running as `guest` and `mode=one`
in `/etc/mode.conf`. Each step kept the earlier changes. The checks ran
after each timed command.

1. Apply the same description to warm up.
2. Add `helper`. Check UID 1200 and group `users`.
3. Run the service as `helper`. Check for a new process using UID 1200.
4. Enable `jq`. Give it JSON and check the result.
5. Write `mode=two` to `/etc/mode.conf` and read it back.
6. Use `--rollback` with each command. Check for `mode=one`, then restart
   and check the file, user, service and program again.

## What the clock includes

The host timed the command over the serial console. For ValvaliaOS it
started on sending `apply` and stopped on the first result line. NixOS
printed markers just before and after the switch. The time printed by
`apply` itself leaves out console traffic. The table leaves out typing,
installation, downloads, startup and the checks after each change.

QEMU 8.2.2 used software emulation, one Nehalem CPU, 4 GiB of RAM and a
12 GiB raw disk on virtio SCSI with writeback caching for each guest.
Neither had a network connection. The packages were already on disk.
ValvaliaOS used jq 1.8.1 and NixOS 26.11.3996.02a9f7a576ed used jq 1.8.2.

In an earlier NixOS run, remote cache lookups failed and the program
change stopped because some jq files were missing. We kept that incomplete
run separate. We cached all five outputs of the same package on a copy
of the original disk and disabled remote lookups for the comparison.

## What each system does

ValvaliaOS checks four small definitions. It reuses results from a preview
or either of the last two saved versions when the source matches. A user
change also checks which accounts the services need. The console saves
changed definitions and their results, then replaces only the files and
readers affected by the change.

The ValvaliaOS reader answers requests for files. The NixOS service runs
`sleep infinity` under systemd. Both tests switch the account of an active
process. NixOS builds and activates a complete system configuration.
The console handles fewer settings and uses a small part of its disk.
The [test limits](limits.html) leave desktop changes and hardware unmeasured.
