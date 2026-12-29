---
title: Run the echo test
description: Let one service exchange a message with an isolated test server through init
---

# Run the echo test

This optional test needs no internet. One service asks init to send a fixed message to a
test server and checks the reply. Init refuses the same request from the other service.
The test shows a decision by init about one request. It does not limit
general [network](network.html) access.

[Prepare a kernel](network.html#prepare-a-kernel) first.

## Declare the test

In `src/selection.vva`, replace the `select` function with this one.

```rust
pub fn select(mut defaults: System) -> System {
    let mut net = defaults.network.unwrap();
    net.test = Some(crate::system::Echo { service: "viewer", port: 7000 });
    defaults.network = Some(net);
    defaults
}
```

`service` is the program name of the service that may send the message. If your selection
renames it, use the new name. The test needs a static address in `10.0.2.0/24`, as in the
defaults. The test server is always at `10.0.2.100`.

The [preview](declaration.html#preview-the-result) shows this change.

```text
Changes from the defaults
  echo test  none  -> viewer to port 7000
```

## Build and start it

Build an ISO and [install it](install.html#install-on-a-fresh-disk) on a blank
virtual disk, using this file name.

```sh
./check --iso target/echo.iso
```

Then start the installed disk with a closed network and the test server.

```sh
boot_valvalia -nic user,model=virtio-net-pci,restrict=on,guestfwd=tcp:10.0.2.100:7000-cmd:/bin/cat
```

For each connection, QEMU starts `/bin/cat` on the host, which returns what it receives.
If you declare another port, change it in this option too. Look for these lines.

```text
valvalia: echo test declared from 10.0.2.15/24
valvalia: viewer reached 10.0.2.100:7000
valvalia: editor echo request refused
```

In the console, `network` shows the result in its last row.

## If the server is not reached

The system still starts, and the console opens.

```text
valvalia: viewer could not reach 10.0.2.100:7000
```

Init cannot tell why. Check that the kernel has the network options, that you used the
`-nic` option above and that both ports match.
