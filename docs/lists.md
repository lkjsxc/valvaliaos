---
title: Changes with longer lists and comments
description: See the time to change a file with 24 services running and to apply the examples with comments
---

# Changes with longer lists and comments

We used [the same QEMU machine](timing.html#how-we-measured) for four
ValvaliaOS comparisons on devmain. Each had four runs per version.
We alternated which version went first. Each table shows medians of
the time on the host, ending at the first line of the reply.

## Changing one of 20 files

We added 10 accounts, 24 [file readers](apply.html#start-a-file-reader)
and 20 files in `/etc`. Each reader opens a file when you ask for it.
We changed one file and undid the change 12 times per run. The clock
started when we sent `apply` or `apply --rollback` after saving the edit.

| Run | File before | File now | Undo before | Undo now |
| --- | ---: | ---: | ---: | ---: |
| Run 1 | 21.8 ms | 13.8 ms | 8.13 ms | 7.25 ms |
| Run 2 | 13.9 ms | 16.0 ms | 7.64 ms | 7.25 ms |
| Run 3 | 13.1 ms | 16.4 ms | 7.01 ms | 7.70 ms |
| Run 4 | 13.2 ms | 13.0 ms | 7.53 ms | 7.71 ms |
| All runs | 14.0 ms | 13.9 ms | 7.60 ms | 7.48 ms |

The earlier version checked each running reader against the proposed
settings. The new version skips those checks when both the accounts
and the services are unchanged. The console still compares the list
of files and prepares each change.

We checked the process numbers of all 24 readers after each command.
They stayed the same for file changes and when we enabled jq.
Changing one account's UID restarted both readers that used it.
Assigning one reader to another account restarted just that reader.
The console refused to remove an account that a reader still needed.

## Adding a comment

We wrote each [definition](fields.html#live-console-definitions)
on five lines with a comment after the pair. For example, we used
this account for a reader.

```rust
pub fn users() -> Vec<(&'static str, u32)> {
    vec![
        ("helper", 1200), // Read this entry
    ]
}
```

We started the clock when we sent [`.apply`](save-time.html)
in the editor. This includes the time to save each definition.
The earlier version asked the compiler to evaluate the function.

| Save and apply | Compiler | Read the pairs |
| --- | ---: | ---: |
| Add an account | 774 ms | 34.0 ms |
| Change the reader account | 187 ms | 21.1 ms |
| Enable jq | 190 ms | 22.3 ms |
| Change a file in /etc | 168 ms | 20.6 ms |

The console can now read simple lists with ordinary `//` comments
before the function or between entries. It keeps the original text,
including the comments. Two slashes inside a string stay in the value.
Block comments still use the compiler. We undid the last file change
and checked the active settings and saved text again after restarting.

The [individual times](https://github.com/lkjsxc/valvaliaos/blob/main/docs/assets/lists.csv)
include the guest's time inside `apply`, which starts after saving.
See [the NixOS comparison](timing.html) for smaller lists.

## Naming a value

Here we gave each value and each pair a name. The console can read
these typed definitions directly. It still checks the resulting
accounts, services, programs and files together.

```rust
pub fn users() -> Vec<(&'static str, u32)> {
    let uid: u32 = 1200;
    let helper: (&'static str, u32) = ("helper", uid);
    vec![helper]
}
```

We used the same clock as for comments. Each cell is the median of
four runs. We alternated which version went first. After each change
we checked the effect and exact saved definition. We undid the file
change and restarted the machine in each run.

| Change | Run the compiler | Read the names directly |
| --- | ---: | ---: |
| Add an account | 816 ms | 32.8 ms |
| Change the reader account | 206 ms | 17.9 ms |
| Enable jq | 190 ms | 19.2 ms |
| Change a file in /etc | 159 ms | 11.5 ms |

Use a lowercase name for a string, a user ID or a row. Use the spaces
shown here. More general expressions and repeated declarations of a
name still go to the compiler.
[Individual times for named values](https://github.com/lkjsxc/valvaliaos/blob/main/docs/assets/names.csv)
include the time inside `apply`. The [main comparison](timing.html)
uses a single name for the pair.

## Leaving off the local type

You can leave the types off the two `let` lines in the example above.
Keep the return type on the first line.

```rust
pub fn users() -> Vec<(&'static str, u32)> {
    let uid = 1200;
    let helper = ("helper", uid);
    vec![helper]
}
```

| Change | Run the compiler | Read the names directly |
| --- | ---: | ---: |
| Add an account | 657 ms | 22.4 ms |
| Change the reader account | 145 ms | 13.7 ms |
| Enable jq | 113 ms | 12.9 ms |
| Change a file in /etc | 120 ms | 10.3 ms |

Each time includes saving with `.apply` and waiting for the next prompt.
We took the median of four runs per version on devmain and alternated
which went first. We checked the active settings and the saved files
after each change, undid the file edit and restarted the guest.
[Individual times](https://github.com/lkjsxc/valvaliaos/blob/main/docs/assets/inferred.csv)
include both clocks. Arithmetic and calls still run through the compiler.
For a number above 2,147,483,647 in a local declaration without a type,
the compiler checks which integer type fits. A mistake in a definition
without the local types can take longer to check.
