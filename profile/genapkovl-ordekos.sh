#!/bin/sh -e

HOSTNAME="${1:-ordekos}"
tmp="$(mktemp -d)"
trap 'rm -rf "$tmp"' EXIT

mkdir -p "$tmp/etc/apk/keys" \
  "$tmp/usr/share/backgrounds/OrdekOS" \
  "$tmp/etc/skel/.config/openbox" \
  "$tmp/etc/skel/.config/tint2" \
  "$tmp/etc/runlevels/default" \
  "$tmp/etc/runlevels/sysinit" \
  "$tmp/etc/runlevels/boot" \
  "$tmp/root"

echo "$HOSTNAME" > "$tmp/etc/hostname"
cat > "$tmp/etc/hosts" <<EOF
127.0.0.1 localhost $HOSTNAME
::1 localhost $HOSTNAME
EOF

cat > "$tmp/etc/apk/world" <<'EOF'
alpine-base
openbox
tint2
pcmanfm
xterm
xinit
xorg-server
xf86-input-libinput
xf86-video-vesa
dbus
dbus-x11
networkmanager
networkmanager-wifi
wpa_supplicant
font-dejavu
feh
EOF

if [ -f "$PROFILE_DIR/profile/ordekos-signing.rsa.pub" ]; then
  cp "$PROFILE_DIR/profile/ordekos-signing.rsa.pub" "$tmp/etc/apk/keys/"
fi
if [ -f "$PROFILE_DIR/assets/OrdekOS-wallpaper.svg" ]; then
  cp "$PROFILE_DIR/assets/OrdekOS-wallpaper.svg" "$tmp/usr/share/backgrounds/OrdekOS/OrdekOS.svg"
fi

cat > "$tmp/etc/skel/.config/openbox/autostart" <<'EOF'
feh --bg-fill /usr/share/backgrounds/OrdekOS/OrdekOS.svg &
tint2 &
pcmanfm --desktop &
EOF
cat > "$tmp/etc/skel/.config/tint2/tint2rc" <<'EOF'
panel_monitor = all
panel_position = bottom center horizontal
panel_size = 100% 30
panel_margin = 0 0
panel_padding = 6 3 6
panel_background_id = 1
wm_menu = 1
panel_dock = 0
panel_layer = bottom
panel_items = TSC
rounded = 0
border_width = 0
background_color = #18202b 90
border_color = #18202b 0
EOF

cat > "$tmp/root/.xinitrc" <<'EOF'
#!/bin/sh
exec dbus-run-session -- openbox-session
EOF
chmod 0755 "$tmp/root/.xinitrc"

# Start the graphical live session after an interactive root login on tty1.
cat > "$tmp/root/.profile" <<'EOF'
if [ "$(tty 2>/dev/null)" = "/dev/tty1" ] && [ -z "$DISPLAY" ]; then
  exec startx
fi
EOF
chmod 0644 "$tmp/root/.profile"

for svc in devfs dmesg mdev hwdrivers modloop; do
  ln -sf "/etc/init.d/$svc" "$tmp/etc/runlevels/sysinit/$svc"
done
for svc in hwclock modules sysctl hostname bootmisc syslog; do
  ln -sf "/etc/init.d/$svc" "$tmp/etc/runlevels/boot/$svc"
done
for svc in dbus NetworkManager; do
  ln -sf "/etc/init.d/$svc" "$tmp/etc/runlevels/default/$svc"
done

tar -czf "$HOSTNAME.apkovl.tar.gz" -C "$tmp" .
