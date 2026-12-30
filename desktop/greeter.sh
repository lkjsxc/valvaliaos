# Start the login screen as its own user. Run the desktop as the selected user.
mkdir -p /etc/greetd /var/lib/greetd /run/user/102
printf 'greetd:!:102:102::/var/lib/greetd:/bin/sh\n' >>/etc/passwd
printf 'greetd:x:102:\n' >>/etc/group
chown 102:102 /var/lib/greetd /run/user/102
chmod 700 /var/lib/greetd /run/user/102
cat > /etc/greetd/valvalia.toml <<'CONFIG'
[terminal]
vt = 1

[general]
source_profile = false

[default_session]
command = "/usr/bin/dash /etc/greetd/start"
user = "greetd"
CONFIG
# The greeter shows the name of the command it starts.
printf '#!/usr/bin/dash\n. /etc/profile\n' > /bin/start-plasma
chmod 755 /bin/start-plasma
cat > /etc/greetd/start <<'GREETER'
export XDG_DATA_DIRS=/run/share:/usr/local/share:/usr/share
export WLR_RENDERER=pixman LIBSEAT_BACKEND=logind GDK_BACKEND=wayland
exec dbus-run-session -- cage -- gtkgreet -c start-plasma
GREETER
