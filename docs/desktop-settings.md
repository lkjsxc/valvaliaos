---
title: Choose the desktop settings
description: Choose fonts, Japanese input, login, a shell, home files, a firewall, time servers, swap and file systems
---

# Choose the desktop settings

The [Plasma installer](installed.html) puts two sets of settings on the same disk.
Both use the same kernel, boot options and installed packages. The desktop reads
the settings at startup. The home directory starts fresh. A separate [work disk](work.html) can keep files.

## Use the example

The [desktop example](https://github.com/lkjsxc/valvaliaos/blob/main/examples/desktop.vva)
starts Plasma automatically with Noto Sans, Hack and Japanese input.
After [preparing the installer kernel](installed.html#prepare-the-installer-kernel), run these commands.

```sh
./plasma --example --plan
./plasma --example --iso target/plasma-disk
```

[Install the ISO](installed.html#install-it) as usual. The example leaves
`src/selection.vva` alone. To change its settings, edit `examples/desktop.vva` before building.
The previous settings still come from `src/previous.vva`. In that file,
`include_str!("desktop/bashrc")` reads `src/desktop/bashrc`. The example
reads its own file under `examples/desktop`.

Press **Ctrl+Alt+T** to open Bash. The prompt shows the current directory.
Type `ll` for a long listing, `la` to include hidden files or `..` to go up a directory.
Tab completion ignores case. The [three home files](https://github.com/lkjsxc/valvaliaos/tree/main/examples/desktop)
also set `EDITOR` to `vi` and skip consecutive duplicates in the history.

### Choose in the installer

To put both choices on one ISO, use `--choose`. Start with a new output directory.

```sh
./plasma --choose --plan
./plasma --choose --iso target/plasma-disk
```

The preview shows both choices in order. [Start the installer](installed.html#install-it).
Type `install` for `src/selection.vva` or `example` for `examples/desktop.vva` and press Enter.
The installer copies only the choice you make. Either choice keeps `src/previous.vva`
as its previous settings.

## Change the desktop

In `src/selection.vva`, replace the imports and `select` with this example. Keep `install`.

```rust
use crate::system::{System, Installation, Login, Shell, Font, InputMethod, MountPoint, Tmpfs};
use crate::profile::Seed;

pub fn select(mut defaults: System) -> System {
    defaults.timezone = "UTC+09:00";
    defaults.plasma.login = Login::Automatic;
    defaults.plasma.shell = Shell::Bash;
    defaults.plasma.font = Font::IpaGothic;
    defaults.plasma.fixed_font = Font::Hack;
    defaults.plasma.input = InputMethod::Anthy;
    defaults.plasma.dotfiles = vec![Seed { name: ".bashrc", text: "export EDITOR=vi\n" }];
    defaults.plasma.zram_mib = 512;
    defaults.plasma.mounts = vec![Tmpfs { at: MountPoint::Work, mib: 256 }];
    defaults
}
```

KWin starts Fcitx when you select Japanese input. In Konsole, press **Ctrl+Space**.
Type **ka** and press **Enter** to enter **か**.
For **日本**, type **nihonn** to see **にほん**, then press **Space** and **Enter**.
Press **Ctrl+Space** again to return to the US keyboard.

## Try the previous settings

Put the settings you want to return to in `src/previous.vva`. The file starts with the defaults.
Run `./plasma --plan` to see the current settings and what changes with `--previous`.
The preview lists file names and sizes. Read the selection itself to check the contents.

[Build and install](installed.html#build-the-iso) once. Stop QEMU between these commands.

```sh
desktop/run-installed "$disk"
desktop/run-installed --previous "$disk"
desktop/run-installed "$disk"
```

This switches between the two selections you built into the disk. Changing either
source file later needs a new ISO and a new blank disk.

## Fields

Set these under `defaults.plasma`. Omitted fields keep their defaults.

| Field | Choices |
|---|---|
| `login` | `Login::Name` asks for the name on tty1. `Login::Greeter` shows a graphical login screen. `Login::Automatic` skips the first prompt. |
| `shell` | `Shell::Sh` by default, or `Shell::Dash` or `Shell::Bash`. |
| `font`, `fixed_font` | `Font::Default`, `Font::NotoSans`, `Font::DejaVuSans`, `Font::DejaVuSansMono`, `Font::Hack` or `Font::IpaGothic`. |
| `input` | `InputMethod::Keyboard` by default. `InputMethod::Anthy` adds Japanese input with Fcitx 5. |
| `dotfiles` | A list of `Seed` values. Each creates a text file directly in the home directory. Use names like `.bashrc` once each. Keep private data out of the ISO. |
| `zram_mib` | Compressed swap in RAM, up to 3072 MiB. The default is 0, off. |
| `work_disk` | Set to `true` to [keep files in `/work`](work.html) on a separate ext4 disk. The default is `false`. |
| `ssh_port` | `None` by default. `Some(2222)` enables [SSH from the host](ssh.html) on local port 2222. |
| `mounts` | Temporary file systems in RAM. Use `MountPoint::Home`, `MountPoint::Tmp` or `MountPoint::Work` once each for `/home`, `/tmp` or `/work`. Each limit is 1 to 3072 MiB. |
| `pipewire`, `document_portal` | [Sound and file sharing](installed.html#choose-the-settings) are on by default. |

To use a graphical login, set `defaults.plasma.login = Login::Greeter;` in `select`.
The screen runs as the user `greetd`, so choose a different name for the desktop.
Type your name in **Username**, leave **start-plasma** selected and press Enter.
All three login choices work without a password.

The desktop, swap and temporary file systems share the guest's 3 GiB of RAM.
A mount limit puts a ceiling on use. It does not set memory aside.

For a home file, start with a dot and a letter or digit. Use only English letters,
digits, dots, dashes and underscores. Leave directory names such as `.config` free.

## Time and incoming connections

By default the firewall is off and the clock uses no time servers.
Import `Firewall` and `TimeServer` from `crate::system` to use these lines in `select`.
Replace the example address and port with those of an NTP server you can reach.

```rust
defaults.plasma.time_servers = vec![TimeServer { address: "10.0.2.2", port: 51233 }];
defaults.plasma.firewall = Firewall::On { tcp: vec![8080, 8443], udp: vec![5050] };
```

The time service needs a [network](network.html) and one IPv4 address per server.
The [time zone](accounts.html#time-zone) sets the offset from UTC independently.

The firewall accepts local traffic, replies, related traffic and DHCP replies when using DHCP.
It drops other incoming traffic except on the listed ports. Empty lists allow no extra ports.
The lists do not start a server or forward ports from the host.
For [SSH](ssh.html), allow TCP port 22 and set `ssh_port` separately.
