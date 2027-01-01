---
title: Starting Plasma again
description: First and second logins on one installed Plasma disk in QEMU
---

# Starting Plasma again

Use the default QEMU CPU setting, `Nehalem`. After Log Out,
[restart QEMU before logging in again](installed.html#second-login-after-log-out).
Even when we could use a second desktop, the first shell remained
in the process list. It had exited and was waiting for process 1 to
collect its status.

We started QEMU 8.2.2 on devmain with UEFI, TCG and 3 GiB of memory.
Each pair used the same [test installation](https://github.com/lkjsxc/valvaliaos/commit/701f630373949b853bbeea88f05b6eeccc05e047)
with logging enabled. The disk was read only. We tried both CPU settings
in each pair and changed which went first after every pair.

## First login

| QEMU CPU | Starts | All checks passed | Plasma shell restarted |
|---|---:|---:|---:|
| `Nehalem` | 20 | 20 | 0 |
| `max` | 20 | 16 | 4 |

A pass included the same running shell throughout our checks, 42 in
KCalc, sound on both channels and a document shared and removed.
A replacement shell counts as a restart even if the panel came back.
These 40 starts are separate from the [earlier 20 of 20 and 17 of 20](installed.html#what-was-tested).

## After Log Out

We ran two more sets of four pairs. First we compared the name prompt
about 54 seconds after choosing Log Out with the one at startup.
Twice the screens did not match, so we stopped before typing a name.
Those two trials tell us nothing about how a second desktop would run.

In the next set we also checked the serial log and allowed up to five
later screenshots. We typed the name only after the guest requested
another login and the screen matched the first prompt apart from the cursor.
All eight screens already matched at the first check.

| Prompt check | CPU | Starts | Name entered again | Second desktop reached with old shell still listed | Shell restarted |
|---|---|---:|---:|---:|---:|
| One capture | `Nehalem` | 4 | 2 | 2 | 0 |
| One capture | `max` | 4 | 4 | 3 | 1 |
| Allowed later captures | `Nehalem` | 4 | 4 | 4 | 0 |
| Allowed later captures | `max` | 4 | 4 | 4 | 0 |

We counted a second desktop when KCalc showed 42, the document check
passed and the same shell kept running during that session. Every one
of those desktops still had the earlier shell in the process list.

We checked sound separately. Both channels passed the timing check
on all five of those desktops in the first set and seven of the eight
in the next set. In the second pair with `Nehalem`, the recording
from the second login had seven bursts on each channel. We expected
six. The first tone had a gap of about 43 ms on both channels.
The other five tones each started about 43 ms late. We did not check audible sound.

Both sets used the same installed software. The change to the test
does not establish that logging out became more reliable.

[All 56 starts (CSV)](https://github.com/lkjsxc/valvaliaos/blob/main/docs/assets/desktop-starts.csv).
Order 1 ran first in its pair. A 1 in a check column means we confirmed it.
A 0 also covers missing evidence when a test ended early. A blank means
the check was outside that series or the test never reached that capture.
The signal column counts log entries. One exit can produce more than one.

## Three more checks

These [32 starts](https://github.com/lkjsxc/valvaliaos/blob/main/docs/assets/desktop-checks.csv)
used the same read-only disk. We changed which setting ran first in each pair.

* **Sound after Log Out.** We tried two logins on each of eight starts with
  `Nehalem`. We used the usual 10 ms QEMU audio timer for four starts and
  2 ms for four. Both channels passed the timing check in all 16 sessions.
  The first shell still appeared in the process list on every second login.
* **Waiting to open the launcher.** With `max`, KCalc showed 42 in eight of
  ten starts after a 35-second wait and all ten after a 95-second wait.
  In the two failures the log recorded signal 11 for KWin after we sent
  the key to open KCalc and before we entered the calculation. We cannot tell whether
  waiting longer helped.
* **Changing one CPU option.** In a separate test with `max`, one start
  passed and one logged a Plasma shell restart attempt. With `max,avx2=off`,
  both starts returned to the login prompt before the session check.
  We stopped that comparison after two pairs.

In the CSV, `probes` counts completed login checks and `kcalc` is 1 when we
verified 42. Only the sound test checked for an old shell. For the two
KWin signals, the last columns give the earliest and latest times the host
could have seen the log entry, in nanoseconds after the key to open KCalc.
