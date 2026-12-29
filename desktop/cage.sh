for n in $(seq 100); do
    test ! -S /run/seatd.sock || break
    sleep .05
done
test -S /run/seatd.sock
export XDG_RUNTIME_DIR=/run/user/1000 XDG_SESSION_TYPE=wayland
export WLR_RENDERER=pixman LIBSEAT_BACKEND=seatd
if grep -qw valvalia.trace=1 /proc/cmdline; then export WAYLAND_DEBUG=client; fi
exec busybox su -s /bin/sh -c 'cd "$HOME" && id && exec cage -d -- foot -o csd.preferred=none -f monospace:size=12' "$1"
