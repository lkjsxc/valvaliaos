---
title: Time from saving to a working change
description: The time to save a file, check it, store the result and start or stop a service
---

# From the save command to a working change

We timed [the same four edits](timing.html#one-edit-at-a-time)
on the live console. We used the short form with each pair written
out in full. The console reads these definitions directly. For a
comparison with the first version, see [time by step](time-steps.html).

## Whole change

One disk used the [ordinary console](https://github.com/lkjsxc/valvaliaos/commit/48b7186316fc01dceb7824380ed38f95f3795507).
A second disk used the same code with extra clock readings. We ran
each four times on devmain, reversing the order for each pair of
runs. Each run began on a new copy of the disk.

The host clock started just before we sent `.apply` in the editor
and stopped at the first line confirming the change. This includes
saving the new text. With no edits or when undoing a change we timed
`apply` or `apply --rollback` at the console prompt. We checked
the user, service, program and file after each command. We also checked
the saved settings, undid the last change and restarted the machine.

Times are in milliseconds. Each cell shows the median of four runs.
The range gives the shortest and longest times on the ordinary disk.

| Action | Ordinary | Range | Extra readings |
| --- | ---: | ---: | ---: |
| No edits | 1.862 | 1.575 to 2.622 | 1.849 |
| Add user | 46.460 | 20.132 to 725.683 | 21.309 |
| Switch reader | 14.433 | 13.494 to 27.739 | 23.260 |
| Enable jq | 13.280 | 11.526 to 31.667 | 31.238 |
| Change file | 10.707 | 10.434 to 10.968 | 17.429 |
| Undo file change | 7.424 | 6.688 to 10.912 | 8.597 |

## Each step

These times come from the second disk. The extra clock readings can
change the results. The console printed the readings after confirming
the change. The figures are medians in milliseconds. A dash means the
step was skipped. The time for each step adds up within one run.
Medians are calculated separately and can add up to a different total.

| Step | Add user | Switch reader | Enable jq | Change file | Undo file change |
| --- | ---: | ---: | ---: | ---: | ---: |
| Assemble and save the edit | 9.651 | 13.266 | 4.701 | 4.372 | — |
| Show the save message and start apply | 0.347 | 0.072 | 0.078 | 0.134 | — |
| Choose definitions and read the changed pair | 2.415 | 0.349 | 0.491 | 0.565 | 0.289 |
| Check the results together | 0.666 | 0.166 | 0.241 | 0.262 | 0.282 |
| Prepare files and programs | 1.044 | 0.152 | 2.880 | 0.319 | 0.439 |
| Start the new reader | — | 3.102 | — | — | — |
| Store the active settings | 5.773 | 4.647 | 13.431 | 10.756 | 5.125 |
| Put files in place and finish | 0.657 | 0.179 | 0.329 | 0.391 | 0.424 |
| Stop the old reader | — | 0.729 | — | — | — |
| All timed steps in the guest | 20.475 | 22.503 | 30.652 | 16.873 | 6.546 |
| Time outside those steps | 0.843 | 0.653 | 0.599 | 0.556 | 1.203 |

The service change starts a replacement reader and stops the first
one. The program is an existing copy of jq [checked during startup](live-costs.html).
The last row subtracts the time inside the guest from the time on
the host in each run. It includes sending the command and receiving a
reply. Emulation and scheduling can affect every step. These clocks
cannot tell us how much time emulation alone took.

We used [the same QEMU settings](timing.html#how-we-measured).
The [individual readings](https://github.com/lkjsxc/valvaliaos/blob/main/docs/assets/inside-apply.csv)
are in nanoseconds. The guest time printed by `apply` starts after
the save and is rounded down to the nearest microsecond.

## One guest at a time

We repeated [the comparison that includes saving](timing.html#including-the-save)
on devmain. These are four new pairs of runs. We started with
ValvaliaOS in the first and third pairs and NixOS in the second and
fourth. We ran one guest at a time and reserved the same host CPU
for the job. Each guest used one virtual CPU. Other jobs could
still share the host's memory and disks.

Each cell shows the median host time for four runs. The percentage is
the ValvaliaOS median as a share of the NixOS median. The save command
writes the draft and applies the change. With no edits or when
undoing a change we timed just the command. We checked the saved files,
the running services and the state after rollback and restart.

| Change | ValvaliaOS | NixOS |
| --- | ---: | ---: |
| No edits | 2.31 ms (0.00180%) | 129 s |
| Add a service account | 26.4 ms (0.0147%) | 180 s |
| Change the account of a running service | 19.9 ms (0.0152%) | 132 s |
| Enable cached jq | 15.4 ms (0.00971%) | 158 s |
| Change one file in /etc | 12.6 ms (0.0110%) | 115 s |
| Undo the file change | 8.34 ms (0.0175%) | 47.8 s |

Both guests were offline with jq already available. ValvaliaOS
manages a small set of settings and NixOS switches a general system.
This compares the effects listed above. It cannot predict the time
for different software, a desktop or a physical machine.
[Individual times and run order](https://github.com/lkjsxc/valvaliaos/blob/main/docs/assets/one-at-a-time.csv)
also give the guest times after saving.

## A home file and a second service

We repeated the [other changes](timing.html#a-home-file-and-a-second-service)
in a separate set of four pairs, again reserving one CPU for the job
and reversing the order each time. These medians include saving the
edits. For each change to one file, we started with the text ready
in the editor or shell.

| Change | ValvaliaOS | NixOS |
| --- | ---: | ---: |
| No edits | 1.99 ms (0.00244%) | 81.6 s |
| Change a home file | 18.2 ms (0.0207%) | 88.3 s |
| Start a second service | 14.3 ms (0.0130%) | 110 s |
| Stop the second service | 11.2 ms (0.0133%) | 84.4 s |
| Apply five edits together | 38.5 ms (0.0284%) | 136 s |
| Remove jq | 12.3 ms (0.00929%) | 132 s |
| Restore jq | 28.3 ms (0.0735%) | 38.4 s |

For the five edits, ValvaliaOS used four definitions. One definition
sets both files. We timed from saving the first through applying the
last. That includes sending the other three prepared lines to the
editor. On NixOS we timed saving one file with all five edits and
switching to those settings.

To remove jq we timed removing its definition and running `apply` on
ValvaliaOS. On NixOS we timed replacing the settings file and running
the switch. Undoing this change restored the program. The ValvaliaOS
definition stayed deleted and the NixOS settings file still left jq
out. We checked that jq worked again after a restart.

[Individual times and run order](https://github.com/lkjsxc/valvaliaos/blob/main/docs/assets/extra-save.csv)
include the command times after the last save.
