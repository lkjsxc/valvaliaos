---
title: From description to disk
description: How ValvaliaOS turns one description into programs, an ISO, a disk and a running system
---

# From description to disk

The builder, installer and init all compile the same description, so they agree on
the services, the home and the disk. This page follows it through the build, the
installed disk and the start of the system.

## The declaration

The [defaults function](https://github.com/lkjsxc/valvaliaos/blob/main/src/system.vva)
pairs each executable with a user and a request for access to the same note.

```rust
pub fn defaults() -> System {
    let viewer = package("viewer");
    let editor = package("editor");
    let guest = user("guest", 1001);
    let author = user("author", 1000);
    let change = keep_grants();

    System {
        reader: service(viewer.out, guest, read(Notes), change.reader),
        home: profile(),
        hostname: "valvaliaos",
        etc: Vec::new(),
        writer: service(editor.out, author, read_write(Notes), change.writer),
        storage: media_defaults().previous,
        network: Some(Network {
            interface: "eth0",
            address: Address::Static { address: "10.0.2.15/24", gateway: "10.0.2.2" },
            nameservers: vec!["10.0.2.3"],
            test: None,
        }),
        program: None,
        tools: Vec::new(),
        keep_builds: 3,
        users: Vec::new(),
        groups: vec![Group { name: "users", gid: 100, members: Vec::new() }],
        timezone: "UTC",
        locale: "C",
    }
}
```

The viewer can read. The editor can read and write. `keep_grants()` is the policy. A
request that differs from it has another type, so the compiler refuses it.
The [profile](https://github.com/lkjsxc/valvaliaos/blob/main/src/profile.vva)
supplies the console settings.

[Your selection](declaration.html) receives these defaults and returns the system
to build.

## The build

The [builder](https://github.com/lkjsxc/valvaliaos/blob/main/src/build.vva) compiles
init, the viewer and the editor in separate directories. It keeps each result in a
[local store](https://github.com/lkjsxc/valvaliaos/blob/main/src/store.vva) under a
digest of its name, mode and bytes. If only the editor changes, init and the viewer
are reused. A damaged or missing file in the store stops the build. This store is temporary. Finished
ISOs go to a second one, `target/store`, which [keeps your newest builds](storage.html).

The [packer](https://github.com/lkjsxc/valvaliaos/blob/main/src/pack.vva) writes the
programs and the declared `/etc` files to an initramfs. There is one for each version of the
current system and one for the [previous system](rollback.html). A previous system that is identical
to the current one is not packed again. The
[media builder](https://github.com/lkjsxc/valvaliaos/blob/main/src/media.vva) joins the
kernel and the archives in a disk image, adds the installer and writes a bootable ISO.

## The disk

The installation has its own part of the declaration.

```rust
pub fn media_defaults() -> Installation {
    Installation {
        boot: Boot { quiet: true, log_level: None, panic_seconds: 1 },
        bootloader: "bios.s",
        installer: "install.vva",
        disk: DiskLayout { device: "sda", sectors: 65536, data: 63488, home: 63504 },
        previous: Storage::V1,
        upgrade: Storage::V2(Some(Replay::V1)),
    }
}
```

The base system uses 65,536 sectors of 512 bytes, which is 32 MiB.

| Sectors | Contents |
|---|---|
| 0 to 3 | Boot loader. Sector 1 selects the system to start. |
| From 4 | EFI system partition with the kernel and initramfs archives. With a BIOS-only kernel, the kernel and archives start here without a partition. |
| 63488 to 63498 | Records of the storage test in the current system, with their snapshot and replay entry |
| 63504 to 63535 | Saved home edits of the current system, or a marker for two copies |
| 63552 to 63562 | Records of the previous system |
| 63568 to 63599 | Saved home edits of the previous system |
| 63616 to 63655 | First copy of edits on a new live disk |
| 63656 to 63695 | Second copy of edits on a new live disk |

The [installer](https://github.com/lkjsxc/valvaliaos/blob/main/src/install.vva) writes
only to a blank disk. If any byte is not zero, it stops before it opens the disk for writing.
It writes the boot sector last. The builder writes the kernel options from your
[selection](declaration.html#what-you-can-declare) into the boot loaders of the ISO and the disk.
The declared [network](network.html) adds an address option to the disk only. Linux applies it before init starts.

The [BIOS](https://github.com/lkjsxc/valvaliaos/blob/main/src/bios.s) and
[UEFI](https://github.com/lkjsxc/valvaliaos/blob/main/src/efi.s) loaders are x86 assembly.
Both read the same kernel and archives. The [FAT16 file system](https://github.com/lkjsxc/valvaliaos/blob/main/src/efi.vva)
and [ISO](https://github.com/lkjsxc/valvaliaos/blob/main/src/iso.vva) are built in valvalia.

## Applying a live edit

On a [live disk](apply.html), the console compares each edited function
with its saved source. It can reuse a result from a preview, the current
settings or the previous settings. For each file, it can also keep one
earlier result in memory. Only an exact match can use it. This extra
copy is lost on restart.

If a change fails after a function ran, the console can also keep its
result while you [correct a second file](live-costs.html#correcting-a-second-file).
It keeps at most one compiler result per definition for this purpose.
The file and its contents must match. An error message never counts
as a result. The console still checks how the settings work together.

When an account changes, the console checks
whether the readers can still run. It replaces the files and restarts
the readers affected by the edit. It checks the names of live home
files again after a preview so a new file in your home can stop a
conflicting change.

For [simple definitions](apply.html), the console can read the pairs
directly. This includes [line comments](lists.html#adding-a-comment)
before the function and around the pairs. A [local name](lists.html#naming-a-value)
can also stand for a string, a user ID or a row. For a literal value
you can [leave off its type](lists.html#leaving-off-the-local-type).
The console checks that it
can write the definition back exactly, including all the comments and
spacing. Otherwise it first runs the compiler without the language
library. After an error, it tries again with the library if the function
could use it. A [mistake in a simple list](live-costs.html#correcting-a-mistake)
can show the first error straight away. This also works for
[a mistyped name or a value of the wrong type](live-costs.html#a-mistake-in-a-local-name)
in a plain list after local definitions with the types written out.
The first message must give a line and column in the edited file
and report a syntax, name or type error. Other messages and more
general expressions still get a second check.

At startup the console checks cached programs and keeps the verified
bytes in memory.
See [the timings](timing.html) and [the cost at startup](live-costs.html).

Only account and service changes require checking which live readers to
restart. A [reader](lists.html#changing-one-of-20-files) opens a file on
each request, so it sees a change to the file without a restart.

The [settings area](https://github.com/lkjsxc/valvaliaos/blob/main/src/volume.vva)
starts at sector 65536. The console alternates between two 4 KiB
[revision pages](https://github.com/lkjsxc/valvaliaos/blob/main/src/generation.vva)
at sectors 65544 and 65552. Each has a 512-byte header and room for
the current and previous versions of [four definitions](fields.html#live-console-definitions).

Each new definition fits on that page if its source, result and lengths
take up to 448 bytes. Larger ones use three 64 KiB slots per file. One
slot is always free for a change while the other two can hold both
saved versions. The console writes any new slots and waits for them
to reach the disk before writing the page. It waits for that write too.
Rollback writes just the page. See [how this affects the time](edit-costs.html).

At startup the console checks both headers and the data on each new
page. It can also read the earlier format with all definitions in slots.
It checks the definitions named by the latest valid page. If a definition
fails or both pages are damaged, live settings stay off.

In the [interruption tests](limits.html#where-the-tests-stop), the last
accepted page still selected the old settings. We also damaged each page
separately, then both together, and checked damage to slots for the
current and previous versions. A damaged copy of jq failed its check
on both tries to enable it. The running reader continued to work.

## What init does at each start

[Init](https://github.com/lkjsxc/valvaliaos/blob/main/src/init.vva) is the first
process. It starts both services in the declared [order](services.html) and connects each one through
its own pair of pipes.
Init owns the shared note. It knows a service by its pipes, so a service cannot claim
another name. A short helper, `/launch`, sets the Linux user and groups that you
[declare](accounts.html) and checks them before the program of the service starts.

With the defaults, the services then go through these steps.

1. The viewer reads `0`. Init denies its write and the value stays `0`.
2. Init stops the editor after its first read and starts another one, because the
   declaration allows one [restart](services.html#restart). The viewer keeps running.
3. The new editor reads `0`, writes `1` and reads back `1`.
4. The viewer reads `1`. Both services end successfully.

Then init runs the storage test. Version 1 opens the [console](console.html) after it.

## The home

The declared files are the starting point at every boot. The
[home store](https://github.com/lkjsxc/valvaliaos/blob/main/src/home.vva) keeps only new
and changed files in one record with a checksum, and applies them over the declared files.
Removing an edit therefore restores the default.

On new live disks the current system [alternates between two copies](https://github.com/lkjsxc/valvaliaos/blob/main/src/edits.vva).
Each has a sequence number, the length of the edits and a checksum covering
both fields and the edits. The console writes the next copy and waits for
the disk to finish before reporting success. A shorter edit can leave old
bytes past the last sector it uses.

At startup the console checks both copies. If both pass, their numbers
must be consecutive and the newer one wins. If only one passes, the
console [warns you](commands.html#if-the-saved-edits-are-damaged) and
opens it. The previous system, the standard console and older disks keep
one record. See the [tests with interrupted writes](save-time.html#if-qemu-stops-during-a-change).
