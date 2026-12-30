# Run in the same user session as the programs being tested.
pipewire=$1 documents=$2

# Login can still occupy the emulated CPU after the panel appears. Give it
# a minute to reach four consecutive seconds with at least 75% idle time.
wait_for_idle() {
    quiet=0
    for sample in $(seq 0 60); do
        read -r cpu user nice system idle iowait irq softirq steal rest < /proc/stat || return 1
        [ "$cpu" = cpu ] && [ -n "$steal" ] || return 1
        total=$((user + nice + system + idle + iowait + irq + softirq + steal))
        if [ "$sample" -gt 0 ] && [ "$total" -gt "$last" ] &&
            [ $((4 * (idle - last_idle))) -ge $((3 * (total - last))) ]; then
            quiet=$((quiet + 1))
            if [ "$quiet" -eq 4 ]; then
                echo "session idle after $sample seconds"
                return 0
            fi
        else
            quiet=0
        fi
        last=$total last_idle=$idle
        [ "$sample" -lt 60 ] && sleep 1 || return 1
    done
    return 1
}

# Generating samples during playback is too slow on the emulated CPU.
play_tone() (
    tone=$(mktemp "$XDG_RUNTIME_DIR/tone.XXXXXXXX") || exit 1
    trap 'rm -f "$tone"' EXIT
    LC_ALL=C awk 'BEGIN {
        for (i=0; i<48000; i++) {
            v = int(i/4000)%2 ? 0 : (i%48<24 ? 16 : 240)
            printf "%c%c%c%c",0,v,0,v
        }
    }' > "$tone" || exit 1
    [ "$(wc -c < "$tone")" -eq 192000 ] || exit 1
    wait_for_idle || exit 1
    pacat --playback --raw --format=s16le --rate=48000 --channels=2 < "$tone"
)

for n in $(seq 150); do
    if pidof plasmashell >/dev/null && pidof kwin_wayland >/dev/null && pidof ksmserver >/dev/null &&
        dbus-send --session --print-reply --dest=org.freedesktop.DBus /org/freedesktop/DBus \
            org.freedesktop.DBus.NameHasOwner string:org.kde.plasmashell | grep -q "boolean true"; then
        sleep 5
        for proc in kwin_wayland plasmashell ksmserver; do
            for pid in $(pidof "$proc"); do
                echo "session process $proc $pid uid=$(awk '/^Uid:/{print $2}' "/proc/$pid/status")"
            done
        done
        echo "session host $(hostname)"
        if pidof sshd >/dev/null; then echo 'session SSH server running'; else echo 'session SSH server off'; fi
        echo "session time zone $(date +%z)"
        awk '$2 == "/home" || $2 == "/tmp" || $2 == "/work" {print "session mount", $2, $3, $4}' /proc/mounts
        awk 'NR > 1 {print "session swap", $1, $3} END {if (NR == 1) print "session swap off"}' /proc/swaps
        echo "session shell $SHELL"
        echo "session font $(fc-match -f '%{family[0]}' sans-serif)"
        echo "session fixed $(fc-match -f '%{family[0]}' monospace)"
        echo "session KDE font $(kreadconfig6 --file kdeglobals --group General --key font --default default)"
        echo "session KDE fixed $(kreadconfig6 --file kdeglobals --group General --key fixed --default default)"
        if pidof fcitx5 >/dev/null; then
            echo "session input group $(fcitx5-remote --check -q)"
        else echo 'session input keyboard'; fi
        awk '$2 == "/usr" { print "session programs", $3, $4 }' /proc/mounts
        if [ -e /sys/class/net/eth0 ]; then
            ip -4 -o address show dev eth0 | awk '{print "session eth0", $4} END {if (NR == 0) print "session eth0 unconfigured"}'
        else echo 'session eth0 absent'; fi
        loginctl show-session "$XDG_SESSION_ID" -p Active -p State -p Type -p Name
        dbus-send --session --print-reply --dest=org.freedesktop.DBus \
            /org/freedesktop/DBus org.freedesktop.DBus.ListNames
        WAYLAND_DISPLAY=wayland-0 wayland-info | grep -E 'wl_output|xdg_wm_base|wl_seat|keyboard|pointer'
        dbus-send --session --print-reply --dest=org.kde.plasmashell /PlasmaShell \
            org.kde.PlasmaShell.evaluateScript 'string:print("panels=" + panels().length)'
        if [ "$pipewire" = yes ]; then
            pactl info | grep '^Server Name: PulseAudio (on PipeWire'
            wpctl status | grep -m1 'WirePlumber'
            sink=$(pactl get-default-sink)
            case $sink in
                alsa_output.*)
                    if ! play_tone; then
                        echo 'session probe failed during sound check'
                        exit 1
                    fi
                    echo "session audio $sink"
                    ;;
            esac
        elif [ ! -S "$XDG_RUNTIME_DIR/pipewire-0" ] && [ ! -S "$XDG_RUNTIME_DIR/pulse/native" ] &&
            ! pidof pipewire wireplumber pipewire-pulse >/dev/null; then
            echo 'session audio off'
        fi
        if [ "$documents" = yes ]; then
            documents_call() {
                method=$1
                shift
                gdbus call --session --timeout 8 --dest org.freedesktop.portal.Documents \
                    --object-path /org/freedesktop/portal/documents \
                    --method "org.freedesktop.portal.Documents.$method" "$@"
            }
            file=$(mktemp "$XDG_RUNTIME_DIR/portal-test.XXXXXXXX") || exit 1
            echo 'ValvaliaOS' > "$file"
            reply=$(documents_call Add 3 true false 3< "$file")
            id=$(printf "%s" "$reply" | cut -d "'" -f2)
            case $id in
                ''|*[!a-f0-9]*) ;;
                *)
                    exported="$XDG_RUNTIME_DIR/doc/$id/${file##*/}"
                    grep -q " $XDG_RUNTIME_DIR/doc fuse.portal " /proc/mounts &&
                        cmp "$file" "$exported" &&
                        documents_call Delete "$id" &&
                        [ ! -e "$exported" ] &&
                        echo 'session document portal read and removed'
                    ;;
            esac
            rm "$file"
        elif ! grep -q ' fuse.portal ' /proc/mounts &&
            dbus-send --session --print-reply --dest=org.freedesktop.DBus /org/freedesktop/DBus \
                org.freedesktop.DBus.NameHasOwner string:org.freedesktop.portal.Documents | grep -q "boolean false"; then
            echo 'session document portal off'
        fi
        echo 'session probe complete'
        for tick in $(seq 150); do
            for pid in $(pidof kcalc); do
                echo "session process kcalc $pid uid=$(awk '/^Uid:/{print $2}' "/proc/$pid/status")"
                # Keep sampling until the monitor has taken the last
                # screenshot, even if the original shell disappears.
                for sample in $(seq 90); do
                    echo "session sample plasmashell $(pidof plasmashell)"
                    sleep 1
                done
                exit
            done
            sleep 1
        done
        exit
    fi
    sleep 2
done
echo 'session probe failed'
