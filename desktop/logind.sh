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

# Trace images log the kernel's signal number and target. This records
# generated signals, including ones a program catches. Never request a dump.
if grep -qw valvalia.trace=1 /proc/cmdline; then
    traces=/sys/kernel/tracing
    mount -t tracefs tracefs "$traces"
    event=$traces/events/signal/signal_generate
    echo 'sig == 4 || sig == 6 || sig == 7 || sig == 8 || sig == 11' >"$event/filter"
    echo 1 >"$event/enable"
    awk '
        /signal_generate: sig=/ && $(NF-2) ~ /^pid=[0-9]+$/ {
            sub(/^.*signal_generate: /, "")
            if ($1 !~ /^sig=[0-9]+$/ || $3 !~ /^code=-?[0-9]+$/) next
            name = NF == 7 && $4 ~ /^comm=[a-zA-Z0-9_+.\-]+$/ ? substr($4,6) : "unknown"
            print "valvalia: signal", $1, $3, "program=" name, $(NF-2)
            fflush()
        }
    ' <"$traces/trace_pipe" &
    echo 'valvalia: signal logging enabled'
fi
