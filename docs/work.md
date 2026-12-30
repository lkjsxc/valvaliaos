---
title: Keep files in /work
description: Give the installed Plasma desktop a separate ext4 disk, then try the previous settings
---

# Keep files in /work

The [installed desktop](installed.html) starts with a fresh home directory.
You can keep files in `/work` on a second virtual disk. Use test files.
Anyone at the QEMU window can log in and change them.

## Choose the disk

In `src/selection.vva`, add this line in `select`, before it returns `defaults`.

```rust
defaults.plasma.work_disk = true;
```

Remove any temporary mount at `MountPoint::Work` from the same selection.
Run `./plasma --plan`. The work disk line should show `ext4 at /work`.
[Build the ISO and install it](installed.html#build-the-iso) on a blank system disk as usual.

## Start with the disk

The host needs `mkfs.ext4` from e2fsprogs. Choose a new file outside the build directory.
Create it **once**, after installation. The file can grow to 1 GiB. Choose an unused file name.

```sh
work="$HOME/valvalia-work.raw"
desktop/new-work "$work"
desktop/run-installed --work "$work" "$disk"
```

Open Konsole with **Ctrl+Alt+T**. Write a test file and shut down the guest.

```sh
echo hello > /work/note
poweroff
```

After QEMU closes, repeat only the `desktop/run-installed` command. Inside the guest,
`cat /work/note` should print `hello`. The system disk stays read-only.

Close files in `/work` and leave that directory before running `poweroff`.
If a program is using the disk, shutdown stops. Close the program, type `cd` in
any terminal still in `/work`, then try again. Closing QEMU directly may interrupt writes.

## If the disk fills up

If a copy stops with `No space left on device`, check the available space with `df /work`.
The new file may contain only the beginning of the original. Keep the original, free
space on the work disk, then copy the file again and check its contents.

## Try the previous settings

Use `--work` only when the selected settings need it. Stop QEMU between starts.

| Value in `src/previous.vva` | Command |
|---|---|
| Off, the default | `desktop/run-installed --previous "$disk"` |
| On | `desktop/run-installed --previous --work "$work" "$disk"` |

Both selections use user ID 1000, even with different login names.
Changing settings leaves saved files as they are. A temporary mount at `/work` has its own contents.
Keep the work disk file when replacing the system disk. Deleting the work disk deletes its files.
