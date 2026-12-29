---
title: Run ValvaliaOS in QEMU
---

# Run ValvaliaOS in QEMU

[ValvaliaOS](https://github.com/lkjsxc/valvaliaos) uses the Linux kernel.
The declaration, builder, local store, initramfs packer, init process,
services, console and editor are written in valvalia. The system boots
from a temporary disk after installation from an ISO. No guest has
network access or Nix.

[Install ValvaliaOS in QEMU](install.html) to keep the ISO and try
the installer and [serial console](install.html#use-the-console) yourself.
The check below runs the whole sequence for you.

## Read the declaration

The [system function](https://github.com/lkjsxc/valvaliaos/blob/main/src/system.vva)
pairs each executable with a user and a request for access to the same note.

```rust
pub fn system() -> System {
    let viewer = package("viewer");
    let editor = package("editor");
    let guest = user("guest");
    let author = user("author");
    let change = keep_grants();

    System {
        reader: service(viewer.out, guest, read(Notes), change.reader),
        home: profile(),
        writer: service(editor.out, author, read_write(Notes), change.writer),
        storage: installation().previous,
    }
}
```

The viewer can read. The editor can read and write. Init identifies them
by their pipes and owns the file. These user names are local to init.
The [profile](https://github.com/lkjsxc/valvaliaos/blob/main/src/profile.vva)
supplies the console settings for the author.

## Boot a test guest

On x86-64 Linux, install Git, Bash, gzip, GNU binutils, Python 3.10 or
later and `qemu-system-x86_64` with SeaBIOS. Use a readable x86-64
Linux bzImage with initramfs, serial console, VirtIO PCI, VirtIO SCSI
and SCSI disk support built in.
The test uses QEMU 8.2.2 and Linux 6.8.0-151-generic. Adjust the kernel
path below if needed.

```sh
git clone https://github.com/lkjsxc/valvaliaos.git
cd valvaliaos
git init target/valvalia
git -C target/valvalia fetch --depth=1 https://github.com/lkjsxc/valvalia.git 87425776e8f31e7b61490e3d5f399c068014e1be
git -C target/valvalia checkout --detach FETCH_HEAD
sh target/valvalia/tools/bootstrap.sh
export VALVALIA_COMPILER="$PWD/target/valvalia/target/valvalia"
export VALVALIA_KERNEL="/boot/vmlinuz-$(uname -r)"
./check
```

The check compares both compiler engines and two independent builds.
It changes only the editor and checks that init and the viewer are
reused. Then it restores the original plan from the store. In another
copy it checks that damaged or missing files stop the build.

The installer rejects a nonempty disk, then installs the system on an
empty 32 MiB virtual disk. The check removes the CD image. On every
disk boot it looks for these lines in order.

```text
valvalia: init pid 1
viewer guest notes ro
valvalia: read 0, write denied, still 0
valvalia: reaped editor 137, restarted editor, viewer still running
editor author notes rw
valvalia: read 0, write accepted, now 1
valvalia: reader saw 1, both children exited 0
```

Init kills the first editor after its initial read and waits for it.
The status 137 records that termination. The replacement editor and the
original viewer both exit successfully. The test stops QEMU automatically.

## Follow the two interrupted upgrades

The check runs ten disk boots with one CPU and 512 MiB of memory
per guest. It removes the temporary disks when the test ends. The BIOS
loader uses the selector on the installed disk to choose a generation.
The host supplies no kernel or archive at boot.

The builder first refuses `Storage::V2(None)`. The proposed format
has no replay path. With `Storage::V2(Some(Replay::V1))`, the builder
keeps the original generation and produces a new initramfs.

1. The original editor writes to the disk, reads back its change and
   exits. The four single-byte records now read `1a0Z`. The test saves
   a to-do list, an alias and a prompt on the serial console. Init receives
   `upgrade` on the serial console and selects version 2 for the next boot.
2. Version 2 resets the selector to version 1, saves a snapshot and
   converts two of the four records in place. The host kills QEMU at
   that point.
3. The original generation boots on the same disk. It restores the
   snapshot and reads back `1a0Z`.
4. A second upgrade request boots version 2 again. The conversion
   finishes. Init syncs an old-format replay record, the new data and a commit marker
   before replying to the editor. The editor verifies the reply and
   the updated value. The host kills QEMU again.
5. On a copy of the disk with a damaged replay record, the original
   generation refuses recovery without changing the disk.
6. On the intact disk the original generation restores the snapshot
   with the acknowledged write applied. Look for these two lines.

```text
valvalia: v1 restored snapshot and replayed write
valvalia: v1 records 1a1Z
```

7. The next boot reads `1a1Z`, the saved settings and the to-do list.
   Cancelling an edit preserves the list.
8. On a copy with a damaged home, declining a reset leaves the disk
   unchanged.
9. Confirming the reset on that copy clears only the saved home edits.
10. On the original disk the test removes the list and restores both
    settings. The host compares all disk bytes against an independent
    expectation after every boot.

A successful check ends with `2/2 interruptions, 10/10 disk boots`.
These two QEMU process interruptions cover a single writer and one
replay record. Host power loss, torn sectors and failure before version 2
resets the selector remain untested.

## Try a refused edit

Make a temporary copy in which only the viewer's request changes.

```sh
mkdir -p target/request
cp src/plan.vva src/profile.vva target/request/
sed 's/read(Notes)/read_write(Notes)/' src/system.vva > target/request/system.vva
"$VALVALIA_COMPILER" check target/request/plan.vva
```

The check fails at the reader declaration. The viewer requested
`ReadWrite`, while `keep_grants()` still requires `ReadOnly`. Approve
the same change in the copy and check it again.

```sh
sed 's/let change = keep_grants();/let change = allow_reader_write();/' target/request/system.vva > target/approved.vva
cp target/approved.vva target/request/system.vva
"$VALVALIA_COMPILER" check target/request/plan.vva
```

The second check passes. Neither command boots the edited system.
The test covers the declared pair of services. A general rollback
mechanism, hardware installation and a graphical interface are still future work.
