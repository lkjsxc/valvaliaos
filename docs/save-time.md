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
| Previous, two commands | 28.8 ms | 15.9 ms | 5.82 ms |
| Change to saving alone | 26.5 ms | 13.2 ms | 5.78 ms |
| Current, two commands | 31.8 ms | 15.8 ms | 6.57 ms |
| Current, `.apply` | 21.4 ms | 12.1 ms | 5.39 ms |

The table shows medians. Each row covers four runs of 15 changes.
The first change column uses only the four first changes. In each round
we varied the order so every row ran first, second, third and fourth once.
We used the [same QEMU setup on devmain](timing.html#how-we-measured)
as the other console tests.

## Where the time went

The [previous version](https://github.com/lkjsxc/valvaliaos/commit/28327b7acd7915ae9935140314221b5d797d8572)
computed the checksum of a 16 KiB home record twice when saving. The new version
keeps the checked edits in memory after a successful write. It still
checks the entire record when the disk starts. We also tried just the
change to saving before adding `.apply`.

| Version | Save | Apply |
| --- | ---: | ---: |
| Previous, two commands | 9.02 ms | 6.43 ms |
| Change to saving alone | 6.57 ms | 6.53 ms |
| Current, two commands | 7.90 ms | 7.58 ms |

We took each median separately, so the two columns may not add up to the
total. With `.apply` there is no prompt between the steps to time separately.
See [all 240 changes](https://github.com/lkjsxc/valvaliaos/blob/main/docs/assets/save-time.csv)
for the measurements in nanoseconds.

We checked the saved text and asked the running service for the new value
after every change. The saved records matched across all four tests.
Each run ended with a rollback and a restart. The previous value was
active and the last edit was still saved.

## If QEMU stops during a change

After restarting, use `show files.vva` to see your saved edit. Use
`query reader mode.conf` to check what the [running service](apply.html#start-a-file-reader)
sees. If the edit is still pending, use `apply --preview` before trying again.

We tested two file sizes. We stopped QEMU before each of the two
writes for the short file and the three writes for the longer one.
The previous settings stayed active on all five restarts. The two
stops before saving left the old text. The three later stops left
the new text. Each retry and rollback worked.

We stopped before whole writes to a virtual disk. A
[partly written home](limits.html) can still lose all saved edits.
