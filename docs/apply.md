---
title: Apply a change in the console
description: Add a user, change a running service, enable a program, edit a file and undo a change
---

# Apply a change in the console

On a live console disk, edit a definition in your home and type `apply`.
The new settings take effect in the running guest and survive a restart.
You can also [install this console from a CD](console-iso.html).
The [small console](install.html) and [Plasma](installed.html) have separate installation steps.

## Make a live disk

[Set up the build tools](setup.html) and start with the default selection.
The first command downloads [jq](tools.html). Skip it if you want to try just the other changes.

```sh
./check --fetch jq
./check --live target/live.raw
```

Choose a new file name. The build installs the system, adds the valvalia
compiler and any cached tools, and tests a copy of the disk. Start the saved
disk in QEMU.

```sh
"${VALVALIA_QEMU:-qemu-system-x86_64}" \
    -no-user-config -nodefaults -accel tcg -cpu Nehalem -smp 1 -m 4096M \
    -display none -serial mon:stdio -no-reboot -nic none \
    -device virtio-scsi-pci,id=scsi -device virtio-rng-pci \
    -drive if=none,id=system,format=raw,cache=writeback,file=target/live.raw \
    -device scsi-hd,bus=scsi.0,drive=system,bootindex=2
```

Wait for `Live settings, revision 0.` and the console prompt.
Use **Ctrl+A**, then **X** to close QEMU. Start the same disk to continue later.

## Start a file reader

Type each `add` command on one line. Each file defines one valvalia function.
A preview checks the definitions and lists changes without starting a service.

```text
add files.vva pub fn files() -> Vec<(&'static str, &'static str)> { vec![("mode.conf", "mode=one\n")] }
add services.vva pub fn services() -> Vec<(&'static str, &'static str)> { vec![("reader", "guest")] }
apply --preview
apply
services
query reader mode.conf
```

The reader runs as `guest`. Its reply shows the process ID and the contents of `/etc/mode.conf`.

## Change the account

```text
add users.vva pub fn users() -> Vec<(&'static str, u32)> { vec![("helper", 1200)] }
apply
etc passwd
edit services.vva
.change 1 pub fn services() -> Vec<(&'static str, &'static str)> { vec![("reader", "helper")] }
.save
apply
services
```

Adding `helper` keeps the reader running. Switching its account starts a new
process with UID 1200 and the group `users`. These are service accounts without a login.

## Enable a cached program

Programs run with full privileges inside the guest. Use a disposable disk.
The name after `jq` selects its input file in your home.

```text
add data.json {"value":42}
add programs.vva pub fn programs() -> Vec<(&'static str, &'static str)> { vec![("jq", "data.json")] }
apply
run jq
```

`./check --fetch sort` caches BusyBox, which supplies both `sort` and `wc`.
Cache tools on the host before making the live disk.

## Change one file and go back

You can replace the two lines `.save` and `apply` below with
[`.apply`](save-time.html). It saves this file and tries **all** pending
settings. If a setting fails its checks, the edits stay saved and the
previous settings keep running. Use `.save` and `apply --preview` to
check the changes first.

```text
edit files.vva
.change 1 pub fn files() -> Vec<(&'static str, &'static str)> { vec![("mode.conf", "mode=two\n")] }
.save
apply
query reader mode.conf
apply --rollback
query reader mode.conf
```

The same process reads `mode=two`, then `mode=one`. Rollback keeps your edits.
`show files.vva` still shows `mode=two`. A new `apply` uses those edits again.
Removing a definition file removes its entries on the next successful `apply`.

## Add a file to your home

Continue from the rollback above. Keep the current contents of
`/etc/mode.conf` and add `.style` to your home. Use `home/` before the
name in `files.vva`. Choose a name that you haven't used for another file.

```text
edit files.vva
.change 1 pub fn files() -> Vec<(&'static str, &'static str)> { vec![("mode.conf", "mode=one\n"), ("home/.style", "style=auto\n")] }
.save
apply --preview
apply
show .style
query reader mode.conf
apply --rollback
show .style
apply
show .style
```

The first `show` prints `style=auto`. The reader still sees `mode=one`.
Rollback removes `.style` and `apply` brings it back. To change the file,
edit `files.vva` again. An existing file with the same name stops the
change, even if you created it after the preview.

Each successful `apply` command reports elapsed time and how many definitions it
evaluated or reused. See [how long a change takes](timing.html) and
[how to switch the whole system at boot](rollback.html).
