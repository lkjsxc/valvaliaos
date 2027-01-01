---
title: Control disk use
description: Keep the newest builds, see how much space they need and restore an older ISO
---

# Control disk use

ValvaliaOS keeps your newest builds and removes older ones by itself. Files that several
builds have in common, such as the kernel, are stored once. You choose how many builds
to keep in your declaration.

## Which builds are kept

When you run `./check` with `--iso`, it writes the ISO and, after all tests have passed, also
keeps the build in `target/store`. A run without `--iso` keeps nothing.

The store holds the newest three different builds by default. If you build the same ISO again,
it moves to the first place and is not stored twice. When there are too many builds,
the oldest are removed together with all data that no other build needs.

## Choose the number

In `src/selection.vva`, replace the `select` function with this one.

```rust
pub fn select(mut defaults: System) -> System {
    defaults.keep_builds = 5;
    defaults
}
```

The value is 1 to 100. The [preview](declaration.html#preview-the-result) shows the change.

```text
Changes from the defaults
  saved builds  newest 3  -> newest 5
```

A smaller number takes effect at the next run with `--iso` or `--clean`. Only
`src/selection.vva` counts. The value in `src/previous.vva` has no effect.

## See the space

This command changes nothing. It lists every build, the newest first, and shows what
the store needs.

```sh
./check --space
```

```text
Saved builds in target/store
  limit  3, from keep_builds in src/selection.vva
  saved  3

  1   8.6 MiB   9029632 bytes  stays
     sha256 3905bfc7e0504002a9a64689fdbdc0f491adc33205ae856ad39ba6640407e5a3
  2  37.9 MiB  39766016 bytes  stays
     sha256 322c27032a8a87979d73ef770d7770de58ebe801fadb27ac2b0b4f843d8d2f58
  3  33.6 MiB  35244032 bytes  stays
     sha256 0f799ad4c8b4c70a4d7baa192d69fa2f6e461993093b9c9d459a3846ac25038e

Space
  3 separate ISO files  80.1 MiB  84039680 bytes
  this store            25.4 MiB  26730141 bytes
  saved by sharing      54.6 MiB  57309539 bytes
  file contents         25.4 MiB  26710790 bytes
  records                0.0 MiB     19351 bytes
  freed by --clean       0.0 MiB         0 bytes

Nothing to clean up.
```

`saved by sharing` compares the store with the same ISOs kept as separate files. The sizes
count the bytes in files. The space on your disk can differ a little, because file systems
use whole blocks.

## Clean up now

```sh
./check --clean
```

This applies the present number at once. It asks no question, so run `./check --space` first
to see which builds it will remove. A removed build cannot be restored. You can build it again
from the same selection, sources, kernel and programs.

## Restore an ISO

Give the number from the list and a new file name.

```sh
./check --restore 2 target/restored.iso
```

The file is identical to the original ISO, and the command checks its SHA-256 digest. It never
replaces a file. You can then [install it](install.html#install-on-a-fresh-disk) on a blank virtual disk.

## What else uses space

| Item | Size | Removal |
|---|---|---|
| Builds in `target/store` | Depends on the number that you keep | Automatic |
| Working files of the check | Up to several disk images during a run | Automatic, when the check ends |
| ISO files from `--iso`, `--live-iso` and `--restore` | One full ISO each | By you |
| Console disk from the standard ISO | 32 MiB | By you |
| Disk from the [live console ISO](console-iso.html) | 128 MiB | By you |
| [Live console disk](apply.html) from `--live` | 32 MiB plus settings, the compiler, a file reader and any cached programs | By you |
| The compiler in `target/valvalia` and downloaded programs | Fixed | By you |

An installed disk does not grow. It holds the current system, one
[previous system](rollback.html) and up to 16 KiB of saved edits for each. If both systems are
identical, the ISO and the disk hold their files only once.
New live disks keep [two copies of the edits](design.html#the-home)
for the current system. This does not increase the amount you can save.
The live disk also has room for the current and previous
[live settings](design.html#applying-a-live-edit). Keep a copy of the disk
to save these settings and your edits. `./check --restore` recreates a
stored ISO and leaves your virtual disks alone.

## Limits

- `target/store` belongs to one checkout. If you delete `target`, you also delete the builds.
- The builds contain your declared files and programs without encryption. Keep the folder private.
- Only one command can use the store at a time.
- If stored data is damaged or missing, nothing is removed. A power loss of the host during a change is untested.
