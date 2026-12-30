# Apply the entire input policy before bringing up either interface.
if [ -f /etc/valvalia.nft ]; then
    /sbin/modprobe nf_tables
    /sbin/modprobe nft_ct
    nft -f /etc/valvalia.nft
    echo 'valvalia: firewall on'
    if grep -qw valvalia.trace=1 /proc/cmdline; then nft -n list table inet valvalia; fi
else
    echo 'valvalia: firewall off'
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
if [ -f /etc/valvalia-clock.conf ]; then
    printf 'chrony:!:101:101::/var/lib/chrony:/sbin/nologin\n' >>/etc/passwd
    printf 'chrony:x:101:\n' >>/etc/group
    mkdir -p /run/chrony /var/lib/chrony
    chown 101:101 /run/chrony /var/lib/chrony
    chmod 750 /run/chrony
    chronyd -u chrony -f /etc/valvalia-clock.conf
    echo 'valvalia: network time on'
    if grep -qw valvalia.trace=1 /proc/cmdline; then
        (
            if chronyc -h /run/chrony/chronyd.sock waitsync 40 0 0 2 >/dev/null; then
                echo 'valvalia: clock synchronized'
                chronyc -n -h /run/chrony/chronyd.sock sources
            else
                echo 'valvalia: clock still waiting for a server'
            fi
        ) &
    fi
else
    echo 'valvalia: network time off'
fi
