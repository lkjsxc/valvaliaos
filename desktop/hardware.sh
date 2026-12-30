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
