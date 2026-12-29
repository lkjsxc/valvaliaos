# eudev skips named groups in this minimal guest. Its sole desktop user is
# in input so KWin can open the keyboard and tablet on the active VT.
chgrp input /dev/input/event*
chmod 0660 /dev/input/event*
mkdir -p /run/dbus /run/lock /var/lib/dbus
printf 'messagebus:!:81:81::/var/lib/dbus:/sbin/nologin\n' >>/etc/passwd
printf 'messagebus:x:81:\n' >>/etc/group
mount -t cgroup2 cgroup2 /sys/fs/cgroup
dbus-uuidgen --ensure=/etc/machine-id
ln -sf /etc/machine-id /var/lib/dbus/machine-id
dbus-daemon --system --fork --nopidfile
touch /run/session.log
chown 1000:1000 /run/session.log
