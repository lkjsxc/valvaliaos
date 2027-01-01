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
| No edits | 1.99 ms (0.00136%) | 1.97 ms (0.00135%) | 146 s |
| Add a service account | 18.1 ms (0.00891%) | 1.09 s (0.537%) | 203 s |
| Change the account of a running service | 19.7 ms (0.0124%) | 210 ms (0.132%) | 159 s |
| Enable cached jq | 10.6 ms (0.00569%) | 195 ms (0.104%) | 187 s |
| Change one file in /etc | 10.6 ms (0.00788%) | 155 ms (0.115%) | 135 s |
| Undo the file change | 7.76 ms (0.0138%) | 7.15 ms (0.0127%) | 56.3 s |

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
| No edits | 2.83 ms (0.00296%) | 95.3 s |
| Change the home file | 11.7 ms (0.0116%) | 101 s |
| Start a second service | 13.0 ms (0.00972%) | 134 s |
| Stop the second service | 8.28 ms (0.00884%) | 93.7 s |
| Apply five edits together | 20.7 ms (0.0132%) | 157 s |
| Remove jq | 7.46 ms (0.00465%) | 160 s |
| Restore jq | 34.4 ms (0.0695%) | 49.5 s |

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
| No edits | 2.12 ms (0.00164%) | 129 s |
| Add a service account | 21.6 ms (0.0140%) | 155 s |
| Change the account of a running service | 24.0 ms (0.0186%) | 129 s |
| Enable cached jq | 15.1 ms (0.00999%) | 151 s |
| Change one file in /etc | 13.7 ms (0.0123%) | 111 s |
| Undo the file change | 9.97 ms (0.0183%) | 54.6 s |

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
[previous comparison](https://github.com/lkjsxc/valvaliaos/blob/fc65ee04c1890dc630e5e28c479fb3b9af01824f/docs/timing.md).
Its [original data](https://github.com/lkjsxc/valvaliaos/blob/fc65ee04c1890dc630e5e28c479fb3b9af01824f/docs/assets/live-changes.csv)
remain available.

For a single editor command, see [the time from saving through the
reply](save-time.html#from-saving-to-the-reply). That clock includes the
time to save the file.

We also reused the NixOS runs for the third table. All three tables
use fresh ValvaliaOS runs. See [changes with longer lists and comments](lists.html)
for two separate ValvaliaOS tests.
