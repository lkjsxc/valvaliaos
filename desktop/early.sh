/bin/busybox mount -t sysfs sysfs /sys
/bin/busybox mount -t devtmpfs devtmpfs /dev
/sbin/modprobe virtio_blk
/sbin/modprobe squashfs
for n in $(/bin/busybox seq 100); do
    test ! -b /dev/vda || break
    /bin/busybox sleep .05
done
/bin/busybox mount -o ro -t squashfs /dev/vda /usr
