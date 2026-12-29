---
title: Run ValvaliaOS in QEMU
---

# Run ValvaliaOS in QEMU

[ValvaliaOS](https://github.com/lkjsxc/valvaliaos) uses the Linux kernel.
The declaration, builder, local store, initramfs packer, init process and
two services are written in valvalia. The guest runs entirely in memory
and has no network or disk. It contains no Nix or shell.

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
        writer: service(editor.out, author, read_write(Notes), change.writer),
    }
}
```

The viewer can read. The editor can read and write. Init identifies them
by their pipes and owns the file. These user names are local to init.

## Boot a test guest

On x86-64 Linux, install Git, Bash, gzip, Python 3.10 or later and
`qemu-system-x86_64`. Use a readable x86-64 Linux kernel with initramfs
and serial console support. Adjust the kernel path below if needed.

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

The host boots the original archive and looks for these lines in order.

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

## Try a refused edit

Make a temporary copy in which only the viewer's request changes.

```sh
sed 's/read(Notes)/read_write(Notes)/' src/system.vva > target/request.vva
"$VALVALIA_COMPILER" check target/request.vva
```

The check fails at the reader declaration. The viewer requested
`ReadWrite`, while `keep_grants()` still requires `ReadOnly`. Approve
the same change in the copy and check it again.

```sh
sed 's/let change = keep_grants();/let change = allow_reader_write();/' target/request.vva > target/approved.vva
"$VALVALIA_COMPILER" check target/approved.vva
```

The second check passes. Neither command boots the edited system.
The test covers the declared pair of services. It does not provide
persistent storage, rollback, a hardware installer or a desktop.
