---
title: Set up the network
description: Connect the installed system through QEMU, change its address and fetch a page
---

# Set up the network

The network is configured by default. The services, the console and a declared
[program](program.html) share it, and none of them needs a separate permission.
You supply two things, a kernel with network support and a QEMU network option.
Without them the system still starts, but it is offline.

## Prepare a kernel

The kernel needs `CONFIG_INET`, `CONFIG_IP_PNP`, `CONFIG_IP_PNP_DHCP` and
`CONFIG_VIRTIO_NET` built in, in addition to the
[options for the check](setup.html#what-you-need). The Ubuntu kernel
6.8.0-151-generic lacks `CONFIG_IP_PNP`, so a system with it is offline.

The test used the source from the Ubuntu package `linux-source-6.8.0`, version
6.8.0-151.151, with this
[minimal configuration](https://github.com/lkjsxc/valvaliaos/blob/main/examples/network.config).
The source reports its version as 6.8.12. To build the same kernel, install the
tools that Linux needs for a build, unpack the source archive from the package and
set `LINUX` to the absolute path of the unpacked directory. Run these commands in
the ValvaliaOS repository.

```sh
CONFIG="$PWD/examples/network.config"
KCONFIG_ALLCONFIG="$CONFIG" make -C "$LINUX" ARCH=x86_64 allnoconfig
make -C "$LINUX" ARCH=x86_64 bzImage
export VALVALIA_KERNEL="$LINUX/arch/x86/boot/bzImage"
```

`allnoconfig` replaces any existing `.config` in that source directory. The kernel is
part of the ISO, so [build a new ISO and install it](install.html) after this step.

## Start with a network

[The installation guide](install.html#boot-without-the-cd) starts the installed disk with this option.

```sh
boot_valvalia -nic user,model=virtio-net-pci
```

QEMU then connects the guest through the host. The guest can open connections to
the internet and to services on the host, which it sees at `10.0.2.2`. No port of the
guest is open to the outside.

## Try the connection

In the console, `network` shows the declared settings. It does not test them.

```text
valvaliaos> network
interface     eth0
address       10.0.2.15/24, static
gateway       10.0.2.2
name servers  10.0.2.3
```

`lookup` asks the name servers for an IPv4 address. `fetch` saves a text page as a
new file in your home. `show page` then prints it.

```text
valvaliaos> fetch http://example.com/ page
Saved page, 1 line.
```

`fetch` uses HTTP without encryption, so others on the network path can read or change what
you load. It cannot open `https://` pages and does not follow redirects. It saves
up to 16 KiB of printable ASCII and never replaces a file.
[Console commands](commands.html#network-commands) has all the rules.

## Change the settings

The defaults match QEMU's user network. This selection asks a DHCP server for the
address and the gateway instead.

```rust
pub fn select(mut defaults: System) -> System {
    let mut net = defaults.network.unwrap();
    net.address = crate::system::Address::Dhcp;
    defaults.network = Some(net);
    defaults
}
```

The [preview](declaration.html#preview-the-result) shows both changes.

```text
Changes from the defaults
  network address  10.0.2.15/24  -> DHCP
  network gateway  10.0.2.2      -> DHCP
```

The name servers always come from the declaration. For another fixed address, use this value.

```rust
    net.address = crate::system::Address::Static {
        address: "10.0.2.20/24",
        gateway: "10.0.2.2",
    };
```

[Declaration fields](fields.html#network) lists every setting with its rules.

## Leave the network unconfigured

```rust
pub fn select(mut defaults: System) -> System {
    defaults.network = None;
    defaults
}
```

The system then sets no address, gateway or name server at the start. This is not a block.
A program with full privileges could still configure the network itself. To keep a guest
offline, start it with `-nic none`.

If the network stays declared and QEMU provides no card, Linux waits for one at each start. The console
then opens about 12 seconds later. With `defaults.network = None` there is no such wait.

## If there is no connection

| What you see | What to check |
|---|---|
| The console opens about 12 seconds late | Whether QEMU has a network card. See the `-nic` option above. |
| `No name server answered.` | The kernel options above and the `-nic` option |
| `did not accept a connection on port 80` | Whether the site offers HTTP without encryption |
| `a redirect` | The site probably serves the page over `https://` only |

The [check](setup.html) keeps its guests off the internet. The console has no IPv6,
incoming connections or firewall. The [echo test](echo.html) is a separate, closed test of
one service. The installed desktop has its own [firewall setting](desktop-settings.html#time-and-incoming-connections).
