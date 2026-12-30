/sbin/modprobe virtio_blk
/sbin/modprobe squashfs
volume=/dev/vda
if [ "$installed" = yes ]; then volume=/dev/vda1; fi
for n in $(/bin/busybox seq 100); do
    test ! -b "$volume" || break
    /bin/busybox sleep .05
done
/bin/busybox mount -o "$options" -t squashfs "$volume" /usr
