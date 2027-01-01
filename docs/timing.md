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
| No edits | 1.83 ms (0.00126%) | 1.92 ms (0.00131%) | 146 s |
| Add a service account | 21.4 ms (0.0105%) | 100 ms (0.0492%) | 203 s |
| Change the account of a running service | 18.4 ms (0.0115%) | 11.9 ms (0.00746%) | 159 s |
| Enable cached jq | 8.46 ms (0.00453%) | 8.67 ms (0.00464%) | 187 s |
| Change one file in /etc | 5.81 ms (0.00431%) | 6.86 ms (0.00509%) | 135 s |
| Undo the file change | 7.27 ms (0.0129%) | 6.83 ms (0.0121%) | 56.3 s |

A pair written out in full uses the short form shown in the guide. For the
other ValvaliaOS column, we put each pair in a typed local variable.
The console can read both forms directly. For example, the user definition becomes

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
| No edits | 1.93 ms (0.00202%) | 95.3 s |
| Change the home file | 10.6 ms (0.0105%) | 101 s |
| Start a second service | 9.55 ms (0.00713%) | 134 s |
| Stop the second service | 6.27 ms (0.00669%) | 93.7 s |
| Apply five edits together | 14.6 ms (0.00931%) | 157 s |
| Remove jq | 6.93 ms (0.00432%) | 160 s |
| Restore jq | 33.2 ms (0.0671%) | 49.5 s |

First we changed `/home/author/.style` from `auto` to `dark`. On NixOS,
an activation script in the configuration wrote the file. Then we started
and stopped a second service. One command applied the user, service,
program and file changes above together with a change to `light`. Finally
we disabled jq, restored the previous settings and checked them on restart.
See [the same changes including the saves](inside-apply.html#a-home-file-and-a-second-service).

## Including the save

Here the edited text was ready in memory. We started the host clock
when we sent the command to save and apply it. We stopped at the first
result line on ValvaliaOS and at the message after the switch on NixOS.

| Change | ValvaliaOS | NixOS |
| --- | ---: | ---: |
| No edits | 1.66 ms (0.00129%) | 129 s |
| Add a service account | 38.7 ms (0.0250%) | 155 s |
| Change the account of a running service | 19.1 ms (0.0148%) | 129 s |
| Enable cached jq | 33.0 ms (0.0218%) | 151 s |
| Change one file in /etc | 10.9 ms (0.00975%) | 111 s |
| Undo the file change | 22.8 ms (0.0417%) | 54.6 s |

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
We also [ran one guest at a time](inside-apply.html#one-guest-at-a-time)
and measured [the steps from saving to activation](inside-apply.html).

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
[previous comparison](https://github.com/lkjsxc/valvaliaos/blob/ea545ba6c9bcafe78c499ed4cf1d8a982f4f9c89/docs/timing.md).
Its [original data](https://github.com/lkjsxc/valvaliaos/blob/ea545ba6c9bcafe78c499ed4cf1d8a982f4f9c89/docs/assets/live-changes.csv)
remain available.

For a single editor command, see [the time from saving through the
reply](save-time.html#from-saving-to-the-reply). That clock includes the
time to save the file.

We also reused the NixOS runs for the third table. All three tables
use fresh ValvaliaOS runs. See [changes with longer lists and comments](lists.html)
for separate ValvaliaOS tests.

See [how long it took to report two mistakes](live-costs.html#correcting-a-mistake).

See [what changed when we gave a value a name](lists.html#naming-a-value).

See [how long it took to report a mistake in a local name](live-costs.html#a-mistake-in-a-local-name).

If one file is wrong, see [how long it took to fix the change](live-costs.html#correcting-a-second-file).
