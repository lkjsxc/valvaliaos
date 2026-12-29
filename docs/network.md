---
title: Connect a ValvaliaOS service to a test network
description: Give one service a connection to an isolated test server
---

# Connect a ValvaliaOS service to a test network

The network is off by default. A selection can give the guest an address and
let one service connect to a test server. QEMU provides the network and
isolates it. The guest cannot reach the internet or other services on the host.

## Prepare a kernel

The network needs a kernel with `CONFIG_INET`, `CONFIG_IP_PNP` and
`CONFIG_VIRTIO_NET` built in, in addition to the
[options for the other tests](setup.html#what-you-need). The Ubuntu kernel
6.8.0-151-generic lacks `CONFIG_IP_PNP`.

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

`allnoconfig` replaces any existing `.config` in that source directory.

## Declare the network

In `src/selection.vva`, replace the `select` function with this one.

```rust
pub fn select(mut defaults: System) -> System {
    defaults.network = Some(crate::system::Network {
        address: "10.0.2.15/24",
        service: "viewer",
        port: 7000,
    });
    defaults
}
```

`service` is the program name of the service that may connect. If your selection
renames it, use the new name. The address must be in `10.0.2.0/24`. The test server is always at `10.0.2.100`.

Run the [preview](declaration.html#preview-the-result). It shows this change.

```text
Changes from the defaults
  network  off  -> 10.0.2.15/24, viewer to 10.0.2.100 port 7000
```

## Build and boot it

Build an ISO and [install it](install.html#install-on-a-fresh-disk) on a blank
virtual disk, using this file name. The installer does not need the network.

```sh
./check --iso target/network.iso
```

In the same shell, define this function and use it to start the installed disk.
It differs from the installation guide only in the `-nic` option.

```sh
boot_network() {
    "${VALVALIA_QEMU:-qemu-system-x86_64}" \
        -no-user-config -nodefaults -accel tcg -cpu max -smp 1 -m 512M \
        -display none -serial mon:stdio -no-reboot \
        -nic user,model=virtio-net-pci,restrict=on,guestfwd=tcp:10.0.2.100:7000-cmd:/bin/cat \
        -device virtio-scsi-pci,id=scsi \
        -drive "if=none,id=system,format=raw,cache=writeback,file=$disk" \
        -device scsi-hd,bus=scsi.0,drive=system,bootindex=2 "$@"
}
boot_network
```

For each connection, QEMU starts `/bin/cat` on the host, which returns what it receives.
If you declare another port, change it in the `-nic` option too.

At each start, the viewer sends one fixed message through init and checks the
reply. Init refuses the same request from the editor. Look for these lines.

```text
valvalia: network declared 10.0.2.15/24
valvalia: viewer reached 10.0.2.100:7000
valvalia: editor network denied
```

In the console, `network` shows the address and the access of each service.

## If the server is not reached

The system still starts, and the console opens.

```text
valvalia: viewer could not reach 10.0.2.100:7000
```

Init cannot tell why. Check that the kernel has the options above, that you started
the disk with `boot_network` and that both ports match.

The test covers one outgoing connection and one fixed message. It does not
cover the internet, name lookup, incoming connections or encryption.
