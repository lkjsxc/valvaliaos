#!/bin/sh
set -e
if [ "$(id -u)" != 0 ]; then
    # The desktop user can ask for one action. The worker accepts no arguments.
    printf p > /run/desktop-power
    sleep 5
    if grep -q ' /work ext4 ' /proc/mounts; then
        echo 'Close open files in /work, leave the directory and try again.' >&2
        exit 1
    fi
    exit 0
fi
if grep -q ' /work ext4 ' /proc/mounts; then
    sync
    if ! umount /work; then
        echo 'valvalia: work disk busy' >/dev/console
        exit 1
    fi
    echo 'valvalia: work disk unmounted' >/dev/console
fi
# PID 1 is written in valvalia. Power off without signalling it.
exec /bin/busybox poweroff -f
