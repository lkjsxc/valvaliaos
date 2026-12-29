# ValvaliaOS

ValvaliaOS describes a Linux system in valvalia. The first boot test
starts with [one declaration](src/system.vva). It names two packages,
two users and the access each service requests to a shared note.

The reader can see the note. The writer can replace it. Changing the
reader's request to `read_write(Notes)` requires an explicit change to
its grant. The check tries both edits, a missing package output and a
string in a grant slot before it builds the guest.

## Run the first boot test

Use x86-64 Linux, Python 3.10 or later, QEMU with x86-64 software emulation,
and an x86-64 Linux kernel with initramfs and serial console support.
Build the [pinned valvalia compiler](https://github.com/lkjsxc/valvalia/tree/87425776e8f31e7b61490e3d5f399c068014e1be)
with `sh tools/bootstrap.sh` in its checkout. The check verifies the compiler
digest. Supply your trusted kernel and compiler paths.

```sh
export VALVALIA_COMPILER=/path/to/valvalia/target/valvalia
export VALVALIA_KERNEL=/path/to/vmlinuz
./check
```

Set `VALVALIA_QEMU` to select another `qemu-system-x86_64` executable.
The boot timeout defaults to 180 seconds. Set `VALVALIA_BOOT_TIMEOUT`
to allow more time on a slower host.

## What the guest tests

Both valvalia engines must produce the expected declarations. The
[packer](src/pack.vva) writes a cpio initramfs containing static native
executables and one note. The host checks its contents, then boots it in
a diskless guest with one CPU, 512 MiB of memory and no network.

[Our init](src/init.vva) runs as PID 1. It starts [two services](src/services.vva)
with only standard input and output. Each has its own pair of pipes to
init, which owns the data directory. The pipe identifies the caller.
The supervisor denies the reader's attempted replacement, checks that the
note is unchanged and allows the writer's replacement. Both children must
confirm their results. The host checks the serial transcript and stops
QEMU after init has reaped both children.

The user names identify services within the supervisor. The check covers
these two checked programs and this supervisor's grant decisions. Linux
login accounts, a package store, upgrades, rollback and installation are
future work.
