---
title: Save and apply together
description: How to apply a setting from the editor and how long the whole change takes
---

# Save and apply together

At the `edit>` prompt, type `.apply` to save and apply **all pending
settings**. You can use this when editing `users.vva`, `services.vva`,
`programs.vva` or `files.vva` on a [live disk](apply.html).
If you want to see the changes first, use `.save` and then `apply --preview`.

If there is no room to save, the editor stays open. You can shorten
the file and try again. If a setting fails its checks after saving,
the older settings stay active and your saved edits remain. Fix the
definition and try again.

## From saving to the reply

We [changed a file](apply.html#change-one-file-and-go-back) in `/etc`
15 times per run. We timed from sending `.save` or `.apply` to receiving
the first `Applied` line. With two commands we sent `apply` as soon as
the prompt returned. This includes console traffic and saving the edit.
The time printed by the guest starts after saving.

| Version | First change | All changes | Guest time for apply |
| --- | ---: | ---: | ---: |
| One copy, two commands | 29.7 ms | 15.8 ms | 6.63 ms |
| One copy, `.apply` | 36.1 ms | 16.1 ms | 7.00 ms |
| Two copies, two commands | 34.4 ms | 13.8 ms | 6.55 ms |
| Two copies, `.apply` | 27.9 ms | 13.6 ms | 6.80 ms |

The table shows medians. Each row covers eight runs of 15 changes.
The first column of times uses only the first edit of each run. In
each set of four runs we varied the order so every version ran first,
second, third and fourth once.
We used the [same QEMU setup on devmain](timing.html#how-we-measured)
as the other console tests.

For one copy with `.apply`, the second run had a median of **348 ms**.
The other three were between 12 and 16 ms. The guest clock also
showed a delay. We could not tell what caused it. We repeated the
four rounds and included every result. Here are the medians of both
sets and the range of the eight individual run medians.

| Version | Runs 1 to 4 | Runs 5 to 8 | Fastest run | Slowest run |
| --- | ---: | ---: | ---: | ---: |
| One copy, two commands | 15.1 ms | 16.1 ms | 14.1 ms | 20.1 ms |
| One copy, `.apply` | 15.9 ms | 16.3 ms | 12.7 ms | 348 ms |
| Two copies, two commands | 12.7 ms | 15.7 ms | 10.6 ms | 23.4 ms |
| Two copies, `.apply` | 12.7 ms | 14.7 ms | 11.5 ms | 23.9 ms |

With two copies, the median for `.apply` fell in both sets of runs.
For separate commands, the first change took longer with two copies
even though the median across all changes fell. Individual runs varied.

## Where the time went

The [previous version](https://github.com/lkjsxc/valvaliaos/commit/0f58b3f4f6c76faee4f89e8ef754d9cb132941b7)
saved all 16 KiB even for one line. New live disks alternate between
[two copies](design.html#the-home). Each save writes the used part
and a checksum to the older copy, rounded up to 512 bytes. The short
edit fit in one sector. The virtual disk can receive a larger write.

| Version | Save | Apply |
| --- | ---: | ---: |
| One copy, two commands | 8.02 ms | 7.50 ms |
| Two copies, two commands | 5.58 ms | 7.48 ms |

We took each median separately, so the two columns may not add up to the
total. With `.apply` there is no prompt between the steps to time separately.
See [all 480 changes](https://github.com/lkjsxc/valvaliaos/blob/main/docs/assets/save-time.csv)
for the measurements in nanoseconds. The
[previous measurements](https://github.com/lkjsxc/valvaliaos/blob/0f58b3f4f6c76faee4f89e8ef754d9cb132941b7/docs/save-time.md)
covered a separate change to saving.

We checked the saved text and asked the running service for the new value
after every change. Each run ended with a rollback and a restart. The
previous value was active and the last edit was still saved.

## If QEMU stops during a change

After restarting, use `show files.vva` to see your saved edit. Use
`query reader mode.conf` to check what the [running service](apply.html#start-a-file-reader)
sees. If the edit is still pending, use `apply --preview` before trying again.

We stopped QEMU before each write for a short edit and a longer one.
The previous settings stayed active on all five restarts. Two stops left
the old text and three left the new text. Each retry and rollback worked.

We also prepared 11 disks, including five with a mix of old and new
sectors from a full home. On those five the console opened the previous
edits. With one damaged copy it used the other and
[warned us](commands.html#if-the-saved-edits-are-damaged). With both
damaged it needed `reset home`. These tests do not show what a physical
disk will keep if it loses power.
