---
title: Use jq, sort and wc
description: Add up to three ready-made Linux programs by name and run them on your files from the console
---

# Use jq, sort and wc

A selection can add three Linux programs by name. ValvaliaOS already declares where each one comes from and its SHA-256
digest, so you only choose the home file that it receives.

To enable a program in a running console, [cache it before making a live disk](apply.html#make-a-live-disk).
A live console checks cached programs when it starts and keeps a copy
in memory. [See what this costs](live-costs.html#enabling-a-program).
You can then edit `programs.vva` and type `apply`.

| Program | What it does | Source |
|---|---|---|
| `jq` | Formats JSON | jq 1.8.1, from the [jq project](https://github.com/jqlang/jq/releases/tag/jq-1.8.1) |
| `sort` | Sorts lines | BusyBox 1.36.1, from the Ubuntu package `busybox-static` 1:1.36.1-6ubuntu3.1 |
| `wc` | Counts lines, words and bytes | The same BusyBox file |

ValvaliaOS did not write these programs, and its repository does not contain them. They have nothing to do with the packages of the
[graphical test image](desktop.html) or the [installed desktop](installed.html), which come from Alpine Linux.

**Use a disposable virtual disk.** The programs run with full privileges in the guest and could change other files, including the
installed disk. To add another program, see [Run a Linux program](program.html).

## Declare them

In `src/selection.vva`, replace the `select` function with this one.

```rust
pub fn select(mut defaults: System) -> System {
    use crate::system::Tool;
    defaults.home = Profile {
        extra: vec![Seed { name: "data.json", text: "{\"answer\":42}\n" },
                    Seed { name: "words", text: "pear\napple\n" }],
        ..defaults.home
    };
    defaults.tools = vec![Tool::Jq("data.json"), Tool::Sort("words"), Tool::Wc("words")];
    defaults
}
```

Each entry names one declared home file. Use each program at most once. Leave out the ones you do not need.

## Preview the change

```sh
"$VALVALIA_COMPILER" run src/preview.vva --engine interpreter --grant out --grant status
```

The preview lists the programs, then the files that the build needs. `sort` and `wc` share one file.

```text
Programs
  jq    static Linux program  receives data.json  full guest privileges
  sort  static Linux program  receives words      full guest privileges
  wc    static Linux program  receives words      full guest privileges

Program files
  target/jq-linux-amd64  sha256 020468de7539ce70ef1bceaf7cde2e8c4f2ca6c3afb84642aabc5c97d9fc2a0d
  target/busybox         sha256 dbac288c29ba568459550a2da9e7ae0ded6b1fc728ee9fad3044c44e62d6ac14
```

## Download the files

```sh
./check --fetch
```

This command downloads what the current and the previous selection need. It checks each digest before it saves a file in `target`.

```text
Downloaded target/jq-linux-amd64, digest matches
Downloaded target/busybox, digest matches
```

A file that is already there is kept if its digest matches. A different file with the same name is never replaced. No
other command downloads anything.

You need curl, `sha256sum` and, for BusyBox, `dpkg-deb` and tar. If a publisher has removed a file, the download fails. You can
then place a copy with the same digest at the path that the preview shows.

## Build and install it

```sh
./check --iso target/tools.iso
```

[Install the ISO](install.html#install-on-a-fresh-disk) on a blank virtual disk, using this file name. The disk has only 32 MiB
for the kernel and all systems. The kernel from the [example configuration](network.html#prepare-a-kernel) leaves more
space than a kernel from a distribution.
With the Ubuntu kernel 6.8.0-151-generic, all three programs should also fit, with about 2 MiB to spare. This is a calculation. We have
not started that combination.

The ISO contains the programs. BusyBox uses the GPL, version 2, and jq has its own licence. Read both before you share the ISO.

## Run them

```text
valvaliaos> programs
jq    static Linux program  receives data.json  full guest privileges
sort  static Linux program  receives words      full guest privileges
wc    static Linux program  receives words      full guest privileges
valvaliaos> run jq
{
  "answer": 42
}
valvaliaos> run sort
apple
pear
valvaliaos> run wc
        2         2        11
```

`run` passes the current contents of the file, including your saved edits. It prints the result and does not change the file. The
programs get no arguments. Each run may take 10 seconds and print 64 KiB.

## Return to a system without them

The [previous system](rollback.html) has its own list. With the default previous selection, it has no programs.

```text
valvaliaos> programs
No programs are declared.
```

After `boot current`, the next start has the three programs again.

## If the selection is refused

| Message | What to do |
|---|---|
| `There is no declared home file named words.` | Declare the file in `home.extra`, or name another one. |
| `sort is already declared.` | Remove the second entry. |
| `jq is also the name in program. Remove one of the two.` | You also supply [your own program](program.html) with this name. Keep one of them. |
| `wc is already the name of a service. Rename the service.` | Choose another [program name](fields.html#services) for the service. |
