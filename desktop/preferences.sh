# Create the user's settings once, before starting the first session.
cfg="/home/$1/.config"
mkdir -p "$cfg"
if [ "${10}" = yes ]; then touch /run/automatic-login; fi
if [ -n "$7$8" ]; then
    mkdir -p "$cfg/fontconfig"
    printf '[General]\n' > "$cfg/kdeglobals"
    printf '<fontconfig>\n' > "$cfg/fontconfig/fonts.conf"
    select_font() {
        [ -n "$3" ] || return 0
        printf '%s=%s,10,-1,5,400,0,0,0,0,0\n' "$1" "$3" >> "$cfg/kdeglobals"
        printf '<alias binding="strong"><family>%s</family><prefer><family>%s</family></prefer></alias>\n' \
            "$2" "$3" >> "$cfg/fontconfig/fonts.conf"
    }
    select_font font sans-serif "$7"
    select_font fixed monospace "$8"
    printf '</fontconfig>\n' >> "$cfg/fontconfig/fonts.conf"
fi
if [ "$9" = yes ]; then
    test -x /usr/bin/fcitx5
    test -f /usr/share/fcitx5/inputmethod/anthy.conf
    cat > "$cfg/kwinrc" <<'KEYBOARD'
[Wayland]
InputMethod[$e]=/usr/share/applications/org.fcitx.Fcitx5.desktop
VirtualKeyboardEnabled=true
KEYBOARD
    mkdir -p "$cfg/fcitx5"
    cat > "$cfg/fcitx5/profile" <<'GROUP'
[Groups/0]
Name=Default
Default Layout=us
DefaultIM=anthy

[Groups/0/Items/0]
Name=keyboard-us

[Groups/0/Items/1]
Name=anthy

[GroupOrder]
0=Default
GROUP
fi
