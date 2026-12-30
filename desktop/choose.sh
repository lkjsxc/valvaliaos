# Read a single name supplied by QEMU. The two settings are already in
# this image. A requested switch never writes to the installed disk.
/bin/busybox mount -t proc proc /proc
/bin/busybox mount -t sysfs sysfs /sys
/bin/busybox mount -t devtmpfs devtmpfs /dev
/sbin/modprobe qemu_fw_cfg
file=/sys/firmware/qemu_fw_cfg/by_name/opt/valvaliaos/desktop/raw
if [ -f "$file" ]; then
    choice=$(/bin/busybox tr -d '\000' < "$file")
    case "$choice" in
        current) exit 0 ;;
        previous) exit 42 ;;
        *) echo 'valvalia: unknown desktop selection'; exit 1 ;;
    esac
fi
