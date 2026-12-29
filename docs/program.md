---
title: Run a Linux program in ValvaliaOS
description: Add one static Linux program that you trust and run it from the console
---

# Run a Linux program in ValvaliaOS

A selection can include one static x86-64 Linux program that you supply. The
declaration names its file, its SHA-256 digest and the home file that it
receives as standard input. For jq, `sort` and `wc` there is a [shorter way](tools.html). Both ways can be combined.

**Use only a program that you trust, on a disposable virtual disk.** The program
runs with full privileges in the guest. It can read and change other files,
including the installed disk. The declaration decides what init passes to the
program. It does not limit what the program can do.

## Get the program

This example uses jq 1.8.1, which formats JSON. ValvaliaOS does not include it.

```sh
curl -fL -o target/jq-linux-amd64 https://github.com/jqlang/jq/releases/download/jq-1.8.1/jq-linux-amd64
```

## Declare it

In `src/selection.vva`, replace the `select` function with this one.

```rust
pub fn select(mut defaults: System) -> System {
    defaults.home = Profile {
        extra: vec![Seed { name: "data.json", text: "{\"answer\":42}\n" }],
        ..defaults.home
    };
    defaults.program = Some(crate::system::Program {
        name: "jq",
        path: "target/jq-linux-amd64",
        sha256: "020468de7539ce70ef1bceaf7cde2e8c4f2ca6c3afb84642aabc5c97d9fc2a0d",
        input: "data.json",
    });
    defaults
}
```

The [preview](declaration.html#preview-the-result) lists the program and its privileges.

```text
Program
  jq  static Linux program  receives data.json  full guest privileges
  sha256 020468de7539ce70ef1bceaf7cde2e8c4f2ca6c3afb84642aabc5c97d9fc2a0d
```

Build an ISO and [install it](install.html#install-on-a-fresh-disk) on a blank
virtual disk, using this file name. The build stops if the program does not
match its digest or does not fit on the 32 MiB disk. The space left for it
depends on your kernel.

```sh
./check --iso target/program.iso
```

The ISO contains the program. Check its licence before you share the ISO.

## Run it

```text
valvaliaos> programs
jq  static Linux program  receives data.json  full guest privileges
valvaliaos> run jq
{
  "answer": 42
}
```

`run` passes the current contents of the file, including your saved edits. The
program gets no arguments and cannot ask for input. Programs that need shared
libraries, arguments or a terminal do not work. Only jq 1.8.1 was tested.
