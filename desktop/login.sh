ulimit -c 0
for n in $(seq 100); do
    if loginctl list-seats --no-legend 2>/dev/null | grep -q seat0; then break; fi
    sleep .1
done
loginctl list-seats
loginctl seat-status seat0 || true
cat > /etc/profile <<'PROFILE'
if [ -n "$SSH_CONNECTION" ]; then return 0; fi
if [ -f /etc/tty-login ]; then
    [ "$(tty)" = /dev/tty1 ] || return 0
    printf '\nStarting KDE Plasma. This can take a while in QEMU.\n'
fi
exec >>/run/session.log 2>&1
export PATH=/usr/bin:/bin:/usr/sbin:/sbin
export XDG_SESSION_TYPE=wayland XDG_CURRENT_DESKTOP=KDE XDG_SESSION_DESKTOP=KDE
export QT_QPA_PLATFORM=wayland QT_QUICK_BACKEND=software
export XCURSOR_THEME=breeze_cursors
mkdir -p "$HOME/.config"
printf '[Mouse]\ncursorTheme=breeze_cursors\n' > "$HOME/.config/kcminputrc"
export LIBGL_ALWAYS_SOFTWARE=1 KWIN_COMPOSE=Q KWIN_DRM_NO_AMS=1
id
echo "session=$XDG_SESSION_ID runtime=$XDG_RUNTIME_DIR type=$XDG_SESSION_TYPE"
loginctl list-sessions
PROFILE
case "$2" in
    kwin) cat >> /etc/profile <<'PROFILE'
if grep -qw valvalia.trace=1 /proc/cmdline; then
    export WAYLAND_DEBUG=client QT_LOGGING_RULES='kwin_libinput.debug=true'
    (
        for n in $(seq 180); do
            if pidof kcalc >/dev/null; then
                sleep 6
                loginctl show-session "$XDG_SESSION_ID" -p Active -p State -p Type -p Name
                for proc in kwin_wayland kcalc; do
                    for pid in $(pidof "$proc"); do
                        echo "session process $proc $pid uid=$(awk '/^Uid:/{print $2}' "/proc/$pid/status")"
                    done
                done
                exit
            fi
            sleep 1
        done
    ) &
fi
exec dbus-run-session -- kwin_wayland --drm --no-lockscreen kcalc
PROFILE
        ;;
    plasma)
        # The APKs supply data, but their installation triggers never run.
        # Generate the session caches in RAM since /usr is read-only.
        ln -s /proc/self/mounts /etc/mtab
        if [ "$installed" = no ]; then ln -s /usr/share/zoneinfo/UTC /etc/localtime; fi
        mkdir -p /tmp/.X11-unix /run/share/mime /run/share/glib-2.0/schemas
        chmod 1777 /tmp/.X11-unix
        glib-compile-schemas --targetdir=/run/share/glib-2.0/schemas /usr/share/glib-2.0/schemas
        cp -r /usr/share/mime/packages /run/share/mime/
        XDG_DATA_DIRS=/run/share:/usr/local/share:/usr/share update-mime-database /run/share/mime
        cat >> /etc/profile <<'PROFILE'
export XDG_DATA_DIRS=/run/share:/usr/local/share:/usr/share
printf '[General]\nsystemdBoot=false\n' > "$HOME/.config/startkderc"
exec dbus-run-session -- /bin/sh /etc/start-plasma
PROFILE
        ;;
    *) exit 1 ;;
esac
tail -f /run/session.log &
export XDG_SESSION_TYPE=wayland XDG_SESSION_CLASS=user XDG_SESSION_DESKTOP=KDE
if [ "$installed" = yes ]; then
    chown -R 1000:1000 "/home/$1"
    if [ -f /etc/start-ssh ]; then ( . /etc/start-ssh ); fi
    if [ -f /etc/greetd/valvalia.toml ]; then
        echo "valvalia: graphical login tty1 user=$1"
        exec /usr/sbin/greetd -c /etc/greetd/valvalia.toml
    fi
    # Return to the same prompt after a failed login, timeout or logout.
    printf '\nLOGIN_RETRIES 1\n' >>/etc/login.defs
    cat > /etc/tty-login <<'PROMPT'
printf '\033[2J\033[HValvaliaOS with KDE Plasma\n'
printf 'Type %s and press Enter. There is no password.\n\n' "$1"
exec /bin/login -p
PROMPT
    while :; do
        if [ -e /run/automatic-login ]; then
            rm /run/automatic-login
            echo "valvalia: automatic login tty1 user=$1"
            openvt -c 1 -f -s -w -- /bin/login -f -p "$1" || true
        else
            echo "valvalia: login tty1 user=$1"
            openvt -c 1 -f -s -w -- /usr/bin/dash /etc/tty-login "$1" || true
        fi
        sleep 2
        if grep -qw valvalia.trace=1 /proc/cmdline; then
            # A shell left in the process list may already have exited.
            for pid in $(pidof plasmashell); do
                awk -v pid="$pid" '
                    /^State:/ { state=$2 }
                    /^PPid:/ { print "session leftover plasmashell", pid, "state=" state, "parent=" $2 }
                ' "/proc/$pid/status" || true
            done
            echo 'session logout check complete'
        fi
    done
fi
exec openvt -c 1 -f -s -w -- /bin/login -f -p "$1"
