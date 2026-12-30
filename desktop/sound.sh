# This guest has a single local user. Give that user the emulated sound
# device, without requiring a sound server or an audio backend on the host.
if /sbin/modprobe snd-hda-intel; then
    udevadm settle --timeout=10 || true
    if [ -c /dev/snd/controlC0 ]; then
        chgrp 1000 /dev/snd/*
        chmod 0660 /dev/snd/*
        cat /proc/asound/cards /proc/asound/pcm
    fi
fi
