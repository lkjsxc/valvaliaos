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

# A missing network adapter must not prevent a local login.
ip link set lo up
if [ "$3" != off ]; then
    /sbin/modprobe virtio_net
    udevadm settle --timeout=10 || true
    if [ -e /sys/class/net/eth0 ]; then
        ip link set eth0 up
        if [ "$3" = dhcp ]; then
            /sbin/modprobe af_packet
            udhcpc -i eth0 -n -q -t 4 -T 2 || echo 'valvalia: no DHCP lease'
        else
            ip address add "$3" dev eth0
            ip route add default via "$4" dev eth0
        fi
        : >/etc/resolv.conf
        for server in $5; do printf 'nameserver %s\n' "$server" >>/etc/resolv.conf; done
        ip -4 address show dev eth0
        ip -4 route show
        cat /etc/resolv.conf
    else
        echo 'valvalia: missing eth0'
    fi
fi
