---
title: Interrupted upgrades
description: How ValvaliaOS returns to version 1 after an upgrade is stopped halfway
---

# Interrupted upgrades

The installed disk holds two versions of the system. Version 2 stores the test records
in another format. The [check](setup.html) stops this upgrade twice and confirms that version 1
recovers the records each time.

## Why the builder asks for a replay path

The builder refuses `Storage::V2(None)`. The proposed format
has no replay path. With `Storage::V2(Some(Replay::V1))`, the builder
keeps the original generation and produces a new initramfs.

The replay record holds a new write in the old format. Version 1 needs it to return
without losing that write.

## The ten starts

The check starts the installed disk, or a copy of it, ten times for this test. The boot loader
chooses the version from the disk. Three more starts test the [previous system](rollback.html).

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

The host is the computer that runs QEMU.

## Try it yourself

In the console of an [installed system](install.html), type `upgrade` and restart the
virtual machine. Version 2 pauses halfway and shows `v2 converted 2/4`. Stop QEMU there to
interrupt the upgrade, or type `y` and press Enter to finish it. The next start returns
to version 1.

## Stop before each write

With the default services and home files, run the longer check.

```sh
./check --power
```

The host starts a fresh copy for each of the 14 upgrade writes. It makes QEMU pause
before that write, confirms the pause and kills QEMU. It compares the whole disk
before and after recovery and reads the saved to-do list.

The test checks that each write request covers the expected sector, in order.
Linux can write eight sectors together. In that case the trace identifies the
group of eight. QEMU needs the `vm_state_notify` and `scsi_disk_dma_command_WRITE`
trace events.

The first stop leaves version 2 selected. The next boot retries the upgrade and
version 1 later reads `1a1Z`. At the other 13 stops the next boot returns to
version 1 and reads `1a0Z`.

Nine cases need recovery writes. The test makes five copies of each and stops
QEMU again before writing each of the four records or the final state. After
another start, five copies replayed the acknowledged change and read `1a1Z`.
The other 40 kept `1a0Z`.

We saw these results with SeaBIOS and again with [OVMF](setup.html#use-uefi).

```text
Power check complete, 14/14 interrupted writes, 14/14 recoveries, 29/29 additional disk boots
Recovery check complete, 45/45 second stops, 45/45 recoveries, 90/90 additional disk boots
```

## What this does not show

These tests cover a single writer and one replay record. They do not cover a
power cut on the host or a sector written only in part.
