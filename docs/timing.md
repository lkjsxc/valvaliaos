---
title: Time to apply a change
description: Change a user, two services, a program and files in a running virtual machine
---

# Time to apply a change

We saved a definition and timed the command that made it take effect.
The tables give the middle time of three runs per system on the same host,
devmain. Each run used a new copy of an installed disk. Percentages give the share of the NixOS time used for the same change.
[Try the changes](apply.html) on a live ValvaliaOS console.

## One edit at a time

| Change | ValvaliaOS, pair | ValvaliaOS, variable | NixOS |
| --- | ---: | ---: | ---: |
| No edits | 1.71 ms (0.00117%) | 1.65 ms (0.00113%) | 146 s |
| Add a service account | 9.61 ms (0.00473%) | 509 ms (0.251%) | 203 s |
| Change the account of a running service | 9.99 ms (0.00628%) | 117 ms (0.0734%) | 159 s |
| Enable cached jq | 8.81 ms (0.00472%) | 109 ms (0.0586%) | 187 s |
| Change one file in /etc | 6.27 ms (0.00465%) | 113 ms (0.0835%) | 135 s |
| Undo the file change | 7.63 ms (0.0135%) | 6.36 ms (0.0113%) | 56.3 s |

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
| No edits | 1.78 ms (0.00187%) | 95.3 s |
| Change the home file | 10.0 ms (0.00992%) | 101 s |
| Start a second service | 9.52 ms (0.00710%) | 134 s |
| Stop the second service | 9.74 ms (0.0104%) | 93.7 s |
| Apply five edits together | 13.2 ms (0.00840%) | 157 s |
| Remove jq | 6.91 ms (0.00431%) | 160 s |
| Restore jq | 31.3 ms (0.0631%) | 49.5 s |

First we changed `/home/author/.style` from `auto` to `dark`. On NixOS,
an activation script in the configuration wrote the file. Then we started
and stopped a second service. One command applied the user, service,
program and file changes above together with a change to `light`. Finally
we disabled jq, restored the previous settings and checked them on restart.

## How we measured

Both guests used QEMU 8.2.2 with software emulation, one Nehalem CPU,
4096 MiB of memory and a 12 GiB raw disk on virtio SCSI with writeback caching.
Both ran offline with the packages already present. ValvaliaOS used jq
1.8.1 and NixOS 26.11.3996.02a9f7a576ed used jq 1.8.2. On ValvaliaOS
the host clock started when we sent the command and stopped at its first
result line. On NixOS we timed the interval between guest messages
just before and after the switch. We excluded typing, preview, boot
and the checks that followed.

We ran `apply` on ValvaliaOS and `nixos-rebuild switch` on NixOS 26.11.
To restore the previous settings we added `--rollback` to each command.
We used the same three NixOS results for both ValvaliaOS columns in the
first table. The second table uses a separate set of three runs.
See the [measurements for each run](https://github.com/lkjsxc/valvaliaos/blob/main/docs/assets/live-changes.csv), which
also include the time measured by each guest.

These settings do less work on ValvaliaOS. The console manages service
accounts, file readers and a few cached programs. NixOS maintains a
general system. This comparison covers the listed effects on the
console. It does not predict desktop, network or hardware times.
[Where the time went](live-costs.html) shows the earlier measurements
and the cost of checking programs at startup.

See [time spent on small edits](edit-costs.html) for the effects of
storage, line breaks and repeating an edit. The two tables above use
fresh ValvaliaOS runs and the same NixOS runs as the
[previous comparison](https://github.com/lkjsxc/valvaliaos/blob/28327b7acd7915ae9935140314221b5d797d8572/docs/timing.md).
Its [original data](https://github.com/lkjsxc/valvaliaos/blob/28327b7acd7915ae9935140314221b5d797d8572/docs/assets/live-changes.csv)
remain available.

For a single editor command, see [the time from saving through the
reply](save-time.html#from-saving-to-the-reply). That clock includes the
time to save the file.
