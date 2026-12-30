# The desktop and its services share one user bus. Stop the services
# and any unfinished test when this session ends.
services=
stop_services() {
    for pid in $services; do kill "$pid" 2>/dev/null || true; done
    for pid in $services; do wait "$pid" 2>/dev/null || true; done
}
trap stop_services EXIT
if [ "$pipewire" = yes ]; then
    pipewire &
    services="$!"
    for n in $(seq 100); do
        [ ! -S "$XDG_RUNTIME_DIR/pipewire-0" ] || break
        sleep .1
    done
    wireplumber &
    services="$! $services"
    pipewire-pulse &
    services="$! $services"
fi
if [ "$documents" = yes ]; then
    /usr/libexec/xdg-document-portal &
    services="$! $services"
fi
if [ -f /etc/trace-plasma ]; then
    /bin/sh /etc/trace-plasma "$pipewire" "$documents" &
    services="$! $services"
fi
startplasma-wayland
