---
title: Use SSH from the host
description: Open a terminal in the installed desktop from the computer running QEMU
---

# Use SSH from the host

SSH is off by default. You can let one Ed25519 public key open a shell as the desktop user.
QEMU listens on `127.0.0.1` on the host. Use a local test machine.
Anyone at the QEMU window can still log in without a password.

## Choose a port

In `src/selection.vva`, add this line in `select`, before it returns `defaults`.

```rust
defaults.plasma.ssh_port = Some(2222);
```

Choose a free host port from 1024 to 65535. Use the default network or DHCP.
If the [guest firewall](desktop-settings.html#time-and-incoming-connections) is on,
include `22` in its TCP list. Choose a desktop name other than `sshd`.

Run `./plasma --plan`. Check the SSH server line and the changes with `--previous`.
Then [build the ISO and install](installed.html#choose-the-settings).

## Start with a public key

Use the [OpenSSH client tools](https://man.openbsd.org/ssh) on the host. Make a key just for this test.
Keep the directory name printed by the second command.

```sh
keys=$(mktemp -d)
echo "$keys"
ssh-keygen -q -t ed25519 -f "$keys/client" -N ''
desktop/run-installed --ssh-public "$keys/client.pub" "$disk"
```

Give QEMU only the `.pub` file. Keep `client` private on the host.
For a [work disk](work.html), put `--work "$work"` before `--ssh-public`.
The terminal running QEMU prints `valvalia: SSH host key` and a fingerprint.

## Connect

In another terminal on the host, set `keys` to the directory printed above.
Use your chosen port and login name.

```sh
ssh -F /dev/null -o IdentitiesOnly=yes -o IdentityAgent=none \
    -o UserKnownHostsFile="$keys/hosts" -o StrictHostKeyChecking=ask \
    -i "$keys/client" -p 2222 author@127.0.0.1
```

Compare the fingerprint with the one in the QEMU terminal. Continue only if they match.
Run `id -u` in the guest. It should print `1000`. Use `exit` to disconnect.
The [server settings](https://man.openbsd.org/sshd_config) disable passwords, root login and forwarding.

The guest makes a new host key in RAM at every start. Use a fresh test directory
for the next boot. Remove the old test files after shutdown.

To start the previous settings, put `--previous` first. If SSH is off there,
leave out `--ssh-public`. To turn SSH off in the description, use `None`.
