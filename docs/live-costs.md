---
title: Time spent checking changes
description: See how using the compiler and checking programs at startup affected the results
---

# Time spent checking changes

Return to the [current comparison](timing.html) or see the
[earlier console](first-times.html) and its [time by step](time-steps.html).

## Running a function

Our first version loaded the valvalia library each time it evaluated
a changed definition. Loading and checking that code took much of the
time even when the function used none of it. Now we first try running
the function without that library. If the function could use it, the
compiler retries a failed attempt with the full library and a new output
file. This can still take much longer. A [simple mistake](#correcting-a-mistake)
can now produce the same error message after the first attempt.

| Change | Always load the library | Try without it first |
| --- | ---: | ---: |
| Add a service account | 19.6 s | 1.03 s |
| Change the account of a running service | 16.5 s | 276 ms |
| Enable cached jq | 17.2 s | 591 ms |
| Change one file in /etc | 17.5 s | 206 ms |

These are medians of three runs on devmain using a local variable in
each definition. Only the way we run the changed function differed
between those builds. The three times for adding a user without the
library ranged from 765 ms to 1.33 s. In both versions an unchanged definition can reuse
the result saved at preview, in the current state or in the previous one.

## Enabling a program

We also tried keeping the checked bytes of jq in memory from startup.
Previously the guest read and checked the bytes when we enabled it.
In these tests the disk held jq and no BusyBox commands.

| Step | Check on demand | Check at startup |
| --- | ---: | ---: |
| Enable jq | 246 ms | 11.1 ms |
| Start QEMU and reach the prompt | 19.3 s | 20.7 s |
| Check jq at startup | – | 221 ms |

We measured time to the prompt from the launch of QEMU on a disk that
had a running service configured and jq still disabled. That time
includes emulation and host scheduling. We also measured the check
inside the guest. Each column uses the middle result of three starts.

The guest now keeps 2,255,816 bytes for jq, plus space for bookkeeping.
Adding BusyBox takes more memory. Its two commands share one copy.
On each restart the guest checks the programs again.
A damaged copy of jq failed to start both when selected after boot
and when already enabled at boot.

These two experiments used separate builds so that only one change
varied in each comparison. See [the individual times](https://github.com/lkjsxc/valvaliaos/blob/main/docs/assets/live-costs.csv).

## Correcting a mistake

If a simple list has a missing bracket or a value of the wrong type,
you can correct it as soon as the console shows the error. We left
the last brace off `users.vva` and, in a separate edit, wrote `false`
in place of a user ID.

| Mistake | Retry with library | Report first error |
| --- | ---: | ---: |
| Missing closing brace | 4.18 s | 62.2 ms |
| Wrong type of user ID | 15.4 s | 513 ms |

We measured from sending `.apply` to the next prompt, including the
save and the error message. These are medians of four runs per version
on devmain. We varied which version started first and which mistake
came first. The [individual times](https://github.com/lkjsxc/valvaliaos/blob/main/docs/assets/mistakes.csv)
include both orders.

Both versions saved the edit and kept the previous account list.
The first error message was the same. We then fixed the list, previewed
and applied a function that needs the library, undid that change and
restarted. The reader kept running through both mistakes and the fix.

## A mistake in a local name

We tried the [example with a name for a row](timing.html#one-edit-at-a-time)
and two variations in `users.vva`. We wrote `rw` where we meant `row`,
used `"helper"` as both a name and a number, or gave only the user ID
where the list needed a pair.

| Mistake | Retry with library | Report first error |
| --- | ---: | ---: |
| Misspell a row name | 19.7 s | 141 ms |
| Use a name as the numeric ID | 19.1 s | 265 ms |
| Put just an ID in the list | 19.5 s | 121 ms |

Each time runs from sending `.apply` to the next prompt. It includes
saving the edit and printing the error. We used six runs per version
on devmain, changing which version went first and trying
[all six orders](https://github.com/lkjsxc/valvaliaos/blob/main/docs/assets/local-errors.csv)
of the three mistakes. The table shows the medians.

For a plain list with the types written out, the console can report
the compiler's first error without loading the library. Both versions
gave the same first error and kept the old settings active. We corrected
the list, previewed a change that needed the library, applied it and
undid it. We checked the settings and saved text again after a restart.
The console needs an error pointing to the edited file to skip the
second check. In another test, the compiler reached its stack limit
on a list that used a whole row in place of a name. Both attempts
stopped with the same message. Other expressions can still take
longer to check.

## Correcting a second file

We added an account in `users.vva` and told a reader to use it in
`services.vva`. The first function computed the ID, 1200. The second
file had a mistake. On the next try the console could reuse the
account result. It still checked that the reader had a valid account.

| User ID | First try before | First try now | Correction before | Correction now |
| --- | ---: | ---: | ---: | ---: |
| Sum | 589 ms | 630 ms | 127 ms | 17.1 ms |
| Loop | 15.5 s | 15.2 s | 14.0 s | 20.5 ms |

In the first test the ID was a sum and the reader named a missing
account. In the second a loop added two numbers and the reader file
lacked a closing brace. The loop still took seconds to check the first
time. Each correction changed only the reader file.

The first try used `apply` with both files already saved. The correction
used `.apply` from the editor, including the save. We timed each
command through the next prompt. Each cell is the median of four
runs on devmain, alternating which version went first. We checked
the first error, the saved text, which account ran the reader, undo
and restart. See the [individual readings](https://github.com/lkjsxc/valvaliaos/blob/main/docs/assets/retries.csv).

The console can keep one successful compiler result per file while
you fix a change. The file name and every byte must match. A successful
preview, apply or rollback clears these temporary results. A restart
also clears them. A successful preview has [its own saved results](design.html#applying-a-live-edit).
