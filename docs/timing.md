---
title: Time to apply a change
description: Change a user, two services, a program and files in a running virtual machine
---

# Time to apply a change

The first two tables start with the edit already saved. The
[third table](#including-the-save) includes saving it.
The tables give the middle time of three runs per system on the same host,
devmain. Each run used a new copy of an installed disk. Percentages give the share of the NixOS time used for the same change.
[Try the changes](apply.html) on a live ValvaliaOS console.

## One edit at a time

| Change | ValvaliaOS, pair | ValvaliaOS, variable | NixOS |
| --- | ---: | ---: | ---: |
| No edits | 2.51 ms (0.00172%) | 2.77 ms (0.00190%) | 146 s |
| Add a service account | 13.4 ms (0.00659%) | 968 ms (0.477%) | 203 s |
| Change the account of a running service | 11.9 ms (0.00749%) | 201 ms (0.126%) | 159 s |
| Enable cached jq | 12.2 ms (0.00654%) | 194 ms (0.104%) | 187 s |
| Change one file in /etc | 7.44 ms (0.00552%) | 178 ms (0.132%) | 135 s |
| Undo the file change | 7.97 ms (0.0142%) | 7.91 ms (0.0140%) | 56.3 s |

A pair written out in full uses the short form shown in the guide. For the
other ValvaliaOS column, we put each pair in a local variable. That asks
the compiler to run a function. For example, the user definition becomes

```rust
pub fn users() -> Vec<(&'static str, u32)> { let row: (&'static str, u32) = ("helper", 1200); vec![row] }
```

We added `helper` with UID 1200, switched the running service from UID
1001 to 1200, enabled jq, changed `/etc/mode.conf` and restored it. We
checked the account, running process, program output and file, then
started each disk again and checked the restored state.

## A home file and a second service

| Change | ValvaliaOS | NixOS |
| --- | ---: | ---: |
| No edits | 2.73 ms (0.00286%) | 95.3 s |
| Change the home file | 17.9 ms (0.0177%) | 101 s |
| Start a second service | 15.2 ms (0.0114%) | 134 s |
| Stop the second service | 6.88 ms (0.00734%) | 93.7 s |
| Apply five edits together | 21.1 ms (0.0134%) | 157 s |
| Remove jq | 7.76 ms (0.00484%) | 160 s |
| Restore jq | 63.4 ms (0.128%) | 49.5 s |

First we changed `/home/author/.style` from `auto` to `dark`. On NixOS,
an activation script in the configuration wrote the file. Then we started
and stopped a second service. One command applied the user, service,
program and file changes above together with a change to `light`. Finally
we disabled jq, restored the previous settings and checked them on restart.

## Including the save

Here the edited text was ready in memory. We started the host clock
when we sent the command to save and apply it. We stopped at the first
result line on ValvaliaOS and at the message after the switch on NixOS.

| Change | ValvaliaOS | NixOS |
| --- | ---: | ---: |
| No edits | 2.04 ms (0.00159%) | 129 s |
| Add a service account | 26.1 ms (0.0169%) | 155 s |
| Change the account of a running service | 16.6 ms (0.0129%) | 129 s |
| Enable cached jq | 14.9 ms (0.00981%) | 151 s |
| Change one file in /etc | 10.0 ms (0.00901%) | 111 s |
| Undo the file change | 8.27 ms (0.0151%) | 54.6 s |

On ValvaliaOS we sent `.apply` to the [editor](save-time.html).
On NixOS a waiting shell wrote the new text to a file, renamed it over
`selection.nix` and ran `nixos-rebuild switch`. We used ordinary writes
on each system. The ValvaliaOS editor waits for a disk flush. Our NixOS
script did not request one before the switch. The unchanged and undo
commands had no file to save.

The guest clocks in the [data](https://github.com/lkjsxc/valvaliaos/blob/main/docs/assets/live-changes.csv)
start after saving. We also checked the saved text, the running service
and the state after rollback and restart.

These runs shared the host with other work. Some runs overlapped.
The guests had the same virtual hardware. Neither system had
exclusive use of a host CPU. Loads on the host can change the times.

## How we measured

Both guests used QEMU 8.2.2 with software emulation, one Nehalem CPU,
4096 MiB of memory and a 12 GiB raw disk on virtio SCSI with writeback caching.
Both ran offline with the packages already present. ValvaliaOS used jq
1.8.1 and NixOS 26.11.3996.02a9f7a576ed used jq 1.8.2. For the first two tables on ValvaliaOS
the host clock started when we sent the command and stopped at its first
result line. On NixOS we timed the interval between guest messages
just before and after the switch. We excluded typing, preview, boot
and the checks that followed.

We ran `apply` on ValvaliaOS and `nixos-rebuild switch` on NixOS 26.11.
To restore the previous settings we added `--rollback` to each command.
We used the same three NixOS results for both ValvaliaOS columns in the
first table. The second and third tables each use a separate set of three runs.
See the [measurements for each run](https://github.com/lkjsxc/valvaliaos/blob/main/docs/assets/live-changes.csv), which
also include the time measured by each guest.

These settings do less work on ValvaliaOS. The console manages service
accounts, file readers and a few cached programs. NixOS maintains a
general system. This comparison covers the listed effects on the
console. It does not predict desktop, network or hardware times.
[Where the time went](live-costs.html) shows the earlier measurements
and the cost of checking programs at startup.

See [time spent on small edits](edit-costs.html) for the effects of
storage, line breaks and repeating an edit. The first two tables use
fresh ValvaliaOS runs and the same NixOS runs as the
[previous comparison](https://github.com/lkjsxc/valvaliaos/blob/3009ac78e7c442f5eb841e226c11b07a415f3ec6/docs/timing.md).
Its [original data](https://github.com/lkjsxc/valvaliaos/blob/3009ac78e7c442f5eb841e226c11b07a415f3ec6/docs/assets/live-changes.csv)
remain available.

For a single editor command, see [the time from saving through the
reply](save-time.html#from-saving-to-the-reply). That clock includes the
time to save the file.

We also reused the NixOS runs for the third table. All three tables
use fresh ValvaliaOS runs. See [changes with longer lists and comments](lists.html)
for two separate ValvaliaOS tests.

See [how long it took to report two mistakes](live-costs.html#correcting-a-mistake).
