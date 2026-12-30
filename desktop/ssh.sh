# Only the selected desktop user may log in. A fresh host key lives in RAM.
public=/sys/firmware/qemu_fw_cfg/by_name/opt/valvaliaos/public/raw
mkdir -m 755 /run/desktop-ssh
cd /run/desktop-ssh
if [ ! -f "$public" ] || ! desktop_public_key "$public" > authorized ||
   ! ssh-keygen -lf authorized >/dev/null; then
    echo 'valvalia: SSH off, supply a single Ed25519 public key'
    exit 0
fi
chmod 644 authorized
printf 'sshd:!:74:74::/var/empty:/sbin/nologin\n' >>/etc/passwd
printf 'sshd:x:74:\n' >>/etc/group
mkdir -p /var/empty
chmod 755 /var/empty
umask 077
ssh-keygen -q -t ed25519 -C valvaliaos -N '' -f host
cat > server <<CONFIG
AddressFamily inet
Port 22
HostKey /run/desktop-ssh/host
PidFile /run/desktop-ssh/pid
AuthorizedKeysFile /run/desktop-ssh/authorized
AllowUsers $1
AuthenticationMethods publickey
PubkeyAcceptedAlgorithms ssh-ed25519
PasswordAuthentication no
KbdInteractiveAuthentication no
PermitEmptyPasswords no
PermitRootLogin no
PermitUserRC no
DisableForwarding yes
PermitTunnel no
Subsystem sftp internal-sftp
CONFIG
config=/run/desktop-ssh/server
/usr/sbin/sshd -t -f "$config"
if grep -qw valvalia.trace=1 /proc/cmdline; then
    /usr/sbin/sshd -T -f "$config" |
        grep -E '^(port|allowusers|authenticationmethods|pubkeyacceptedalgorithms|passwordauthentication|kbdinteractiveauthentication|permitemptypasswords|permitrootlogin|disableforwarding|permittunnel) '
fi
/usr/sbin/sshd -f "$config"
echo "valvalia: SSH host key $(ssh-keygen -lf host.pub | awk '{print $2}')"
