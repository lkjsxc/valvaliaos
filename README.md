# ValvaliaOS

ValvaliaOS is a system declared in valvalia. It uses the Linux kernel
and its own init process written in valvalia. The guest contains no Nix,
NixOS, shell or systemd.

[The declaration](src/system.vva) names two packages, two users and the
access each service requests to a shared note. The viewer can read the
note. The editor can also replace it.

## What the check covers

The compiler rejects a missing package output, a string in a grant slot
and a request for write access that exceeds the viewer's grant. The same
request passes when the change explicitly allows it. Both the interpreter
and the native engine must produce the expected plans for the original
and the approved change.

The [builder](src/build.vva) compiles init, the viewer and the editor
in separate directories. It records each result in a [local store](src/store.vva)
under a digest of its name, mode and bytes. A generation records the plan
and the objects it uses, including the notice. The [packer](src/pack.vva)
writes the verified bytes to a cpio initramfs.

Two clean builds must produce identical stores and archives. An editor
change must reuse init and the viewer. The check then rebuilds the original
archive with the compiler's execute permission removed. It also checks
that a damaged executable, a damaged recipe reference and a missing
executable each stop the build before any archive is written.

The Python test checks the store and archive independently, then boots the
original plan in a diskless QEMU guest with one CPU, 512 MiB of memory
and no network. [Init](src/init.vva) runs as PID 1 and starts the
[viewer](src/viewer.vva) and [editor](src/editor.vva).
Each has standard input and output connected to init through its own pipes.
Init owns the data directory and identifies callers by their pipes.

1. The viewer reads `0`. Init denies its write and the value stays `0`.
2. Init kills the editor after its first read, reaps it and starts a
   replacement. The original viewer stays alive on the same pipes.
3. The replacement reads `0`, replaces it with `1` and reads back `1`.
4. The viewer sees `1`. Both remaining children exit successfully. Init
   reaps them and the host stops QEMU after checking the serial transcript.

This tests the supervisor's grant decisions for these two programs.
User names identify services within the supervisor. The test uses
neither Linux login accounts nor a read-only mount. The store assumes a
single writer and trusted local inputs. Its checks detect damage. Anyone
with write access can replace both objects and checksums. The test removes
its temporary stores on exit.

## Interrupted upgrades

The [recovery test](src/recovery.vva) uses the same editor, a 1 MiB
disposable virtual disk and two generations built from the declaration.
The builder refuses a new format without a way to replay writes in the
old format. The host chooses which initramfs to boot each time.

- Version 1 writes four records and waits for the editor to exit.
- Version 2 takes a snapshot and starts converting records in place.
  After two records the host kills QEMU. Version 1 boots on the same
  disk, restores the snapshot and checks all four records.
- The host repeats the conversion and allows it to finish. Before
  acknowledging the next write, init syncs a version 1 replay record,
  the version 2 update and the commit marker. The host kills QEMU again.
  Version 1 restores the snapshot with the new write applied. It boots
  once more to check that the recovered data persists.
- On a separate copy, version 1 refuses a damaged replay record and leaves
  the entire disk unchanged.

The host compares the complete disk image after each boot. This covers
two specific interruption points and a single new write. It does not
test torn sectors, host power loss, concurrent writers or automatic
selection of a boot generation.

## Reproduce the test

Use x86-64 Linux with Git, Bash, gzip, Python 3.10 or later and
`qemu-system-x86_64` with software emulation. Supply a readable x86-64
Linux kernel with initramfs, serial console, VirtIO PCI, VirtIO SCSI and
SCSI disk support built in. The test uses QEMU 8.2.2 and Linux
6.8.0-151-generic. See the [QEMU guide](https://lkjsxc.github.io/valvaliaos/).

From this checkout, build the [pinned compiler](https://github.com/lkjsxc/valvalia/tree/87425776e8f31e7b61490e3d5f399c068014e1be)
or set `VALVALIA_COMPILER` to an existing copy. The check verifies its digest.

```sh
git init target/valvalia
git -C target/valvalia fetch --depth=1 https://github.com/lkjsxc/valvalia.git 87425776e8f31e7b61490e3d5f399c068014e1be
git -C target/valvalia checkout --detach FETCH_HEAD
sh target/valvalia/tools/bootstrap.sh
export VALVALIA_COMPILER="$PWD/target/valvalia/target/valvalia"
```

Set `VALVALIA_KERNEL` to your kernel image. For a readable host kernel
in the usual Linux boot directory, run

```sh
export VALVALIA_KERNEL="/boot/vmlinuz-$(uname -r)"
./check
```

Set `VALVALIA_QEMU` to select another QEMU executable. The per-boot timeout
defaults to 180 seconds. Set `VALVALIA_BOOT_TIMEOUT` to allow more time.
A successful check ends with `2/2 recovery refusals, 2/2 power cuts, 8/8 boots`.

## Not yet

- Recipes for external packages or a shared store
- General rollback across multiple writes or arbitrary migrations
- Booting on real hardware and installation from an ISO image
- A graphical interface and a ready-made user environment
