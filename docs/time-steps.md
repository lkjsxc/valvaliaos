---
title: Time by step
description: What took time inside apply and how the same definitions changed faster
---

# Time by step

These runs used the first two versions. See the [current comparison](timing.html)
and the [time for each step on the newer console](inside-apply.html).

The first version of `apply` started the valvalia compiler for every
changed function. Even a one-line file edit loaded the language library.
For each of the four [example edits](apply.html), we took the median
share of guest time spent in the compiler. It ranged from 98.03% to 99.83%.

The second version could read a list of literal pairs directly if it could
reproduce every byte of the definition. It checked the resulting
settings as before. [Other expressions](first-times.html) still went
through the compiler.

## Same edits, before and after

We timed the same commands on fresh copies of the [test disks](first-times.html).
Each cell shows the median of three runs on devmain. These runs used the
ordinary command without extra timers.

| Change | Before | After |
|---|---:|---:|
| No edits | 2.55 ms | 1.93 ms |
| Add a service account | 19.1 s | 35.8 ms |
| Change the account of a running service | 17.4 s | 32.1 ms |
| Enable cached jq | 17.9 s | 388 ms |
| Change one file in /etc | 18.3 s | 12.1 ms |
| Undo the file change | 10.4 ms | 7.36 ms |

## Inside the guest

In separate runs we timed each step. These two tables use the same
[example definitions](apply.html). Each cell shows the median for one
step, so columns need not add up to the median command time. A dash
means that the step did no work.

### Before

| Step | Add user | Switch reader | Enable jq | Edit file |
|---|---:|---:|---:|---:|
| Read definitions | 593 µs | 396 µs | 812 µs | 415 µs |
| Load and parse source | 5.22 s | 5.01 s | 5.59 s | 5.29 s |
| Resolve names | 3.46 s | 3.45 s | 3.44 s | 3.57 s |
| Check types and functions | 10.1 s | 9.62 s | 9.80 s | 9.09 s |
| Build the intermediate form | 2.00 s | 763 ms | 694 ms | 612 ms |
| Other compiler work | 261 ms | 255 ms | 170 ms | 192 ms |
| Check settings | 753 µs | 273 µs | 253 µs | 365 µs |
| Prepare files | 1.23 ms | 244 µs | 1.64 ms | 688 µs |
| Read, check and copy jq | – | – | 341 ms | – |
| Save settings | 68.7 ms | 30.4 ms | 26.4 ms | 29.3 ms |
| Put changes in place | 798 µs | 293 µs | 603 µs | 610 µs |
| Start and stop readers | – | 5.82 ms | – | – |

### After

| Step | Add user | Switch reader | Enable jq | Edit file |
|---|---:|---:|---:|---:|
| Read definitions | 685 µs | 409 µs | 651 µs | 473 µs |
| Read literal pairs | 2.04 ms | 407 µs | 214 µs | 255 µs |
| Check settings | 998 µs | 233 µs | 300 µs | 288 µs |
| Prepare files | 1.50 ms | 206 µs | 1.29 ms | 572 µs |
| Read, check and copy jq | – | – | 344 ms | – |
| Save settings | 15.8 ms | 24.4 ms | 61.0 ms | 30.3 ms |
| Put changes in place | 1.01 ms | 252 µs | 604 µs | 563 µs |
| Start and stop readers | – | 6.35 ms | – | – |

The compiler built an intermediate form for its interpreter. It produced
no new executable for the guest. Other compiler time includes starting
the process, running the function and returning the result. The next
check makes sure, for example, that the reader can use the chosen account.

The console prepared files and started a replacement reader before
saving the settings. Then it put the files in place and stopped the old
reader. The jq row includes checking the cached program against its digest.
That check took 298 ms after the change.

## What the virtual machine adds

The host timed the command through the serial console. The guest timed
the work inside `apply`. For the four edits before the change, the
difference between these clocks was 714 µs to 973 µs. The guest clock also
includes time spent emulating the processor.

We ran the same compiler with the same four functions directly on the
host. The compiler took 1.21 s to 1.58 s there and 19.0 s to 21.3 s inside QEMU. Both
used the interpreter and reported their own steps with `--stats`.
The difference includes emulation, scheduling and the two systems'
file access. These runs cannot separate those costs.

[Download the measurements in nanoseconds](https://github.com/lkjsxc/valvaliaos/blob/main/docs/assets/apply-steps.csv).
The command rows use the ordinary builds. The step rows add timers.
The compiler rows run outside the guest and cover just that process.
