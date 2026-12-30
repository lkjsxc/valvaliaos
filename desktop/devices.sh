mkdir -p /dev/pts /dev/shm /run/user/1000 /var/tmp /var/cache /var/log "/home/$1"
mount -t devpts -o gid=5,mode=620 devpts /dev/pts
mount -t tmpfs tmpfs /dev/shm
chmod 1777 /tmp /var/tmp /dev/shm
ln -s /proc/self/fd /dev/fd
test -e /var/run || ln -s /run /var/run
hostname "$2"
printf '127.0.0.1 localhost %s\n' "$2" >/etc/hosts
# Only the disposable VM's local desktop account may log in without a password.
field='!'
if [ "$installed" = yes ]; then field=''; fi
test -x "$6"
printf 'root:!:0:0:root:/root:/bin/sh\n%s:%s:1000:1000::/home/%s:%s\n' "$1" "$field" "$1" "$6" >/etc/passwd
printf 'root:x:0:\ntty:x:5:\nvideo:x:27:%s\ninput:x:28:%s\nrender:x:29:%s\n%s:x:1000:\n' "$1" "$1" "$1" "$1" >/etc/group
chown 1000:1000 /run/user/1000 "/home/$1"
chmod 700 /run/user/1000 "/home/$1"
for driver in virtio_rng virtio_gpu evdev virtio_input; do
    /sbin/modprobe "$driver"
done
udevd --daemon --resolve-names=never
udevadm trigger --action=add
udevadm settle --timeout=15
ls -l /dev/dri/card* /dev/input/event*
