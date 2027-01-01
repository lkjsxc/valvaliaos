---
title: Small changes on the console
description: See how storage, line breaks and repeated edits affect the time to apply a change
---

# Small changes on the console

We compared two versions at a time on devmain. We ran each pair four times,
alternating which version went first. We used fresh disk copies and the
[same QEMU setup and host clock](timing.html#how-we-measured). We timed each
change from sending `apply` to receiving the first line of its reply.
For an even number of trials we report the mean of the two middle times.

## Saving a small edit

We changed `/etc/mode.conf` 15 times per run. One version wrote the new
definition and its result to one disk page, then selected them with a
second write. The other put both in a single 4 KiB page. We checked which
pages changed, undid the last edit and rebooted after each run.

| Run | Two pages | One page |
| --- | ---: | ---: |
| 1 | 10.5 ms | 7.88 ms |
| 2 | 10.2 ms | 13.8 ms |
| 3 | 13.3 ms | 5.92 ms |
| 4 | 12.4 ms | 5.61 ms |
| All 60 per version | 11.6 ms | 6.43 ms |

The single page took longer in run 2. If the text, its result and the
lengths together exceed 448 bytes, a separate write is still needed
for a new definition.

## Writing a pair on several lines

We wrote the [same kind of pair](fields.html#live-console-definitions)
over five lines with a trailing comma. The earlier version asked the
compiler to evaluate the whole function. Both versions saved the exact
text we typed.

| Five-line edit | Full evaluation | Read the pairs |
| --- | ---: | ---: |
| Add an account | 564 ms | 25.6 ms |
| Change the reader account | 136 ms | 14.1 ms |
| Enable jq | 129 ms | 23.4 ms |
| Change a file in /etc | 128 ms | 14.3 ms |

## Repeating an edit

For this test we used a [local variable](timing.html#one-edit-at-a-time)
in the file and reader definitions. These two older versions ran the
compiler on first use. [Typed names](lists.html#naming-a-value) can
now be read directly. Both older versions could reuse the current and previous
settings. We changed a file twice, added an account and entered the
first change again. By then it had left both saved revisions. The
second version keeps one earlier result for each definition until
another replaces it or the machine restarts.

| Operation | Two saved revisions | Also keep one result per file in memory |
| --- | ---: | ---: |
| First file change | 856 ms | 826 ms |
| Return to an earlier file | 151 ms | 6.28 ms |
| Return to an earlier reader | 193 ms | 12.1 ms |
| Return to a file after reboot | 994 ms | 853 ms |

We also switched the reader back to its old account and removed the
new account. Preview and apply both refused to use the reader that
needed it. We timed the successful return after adding the account
back. After reboot, both versions evaluated the file again.

[All 240 timed commands](https://github.com/lkjsxc/valvaliaos/blob/main/docs/assets/edit-costs.csv)
include both clocks in nanoseconds, plus counts of evaluated and
reused definitions. The write test also lists the number of changed pages.
See the [current comparison with NixOS](timing.html).
