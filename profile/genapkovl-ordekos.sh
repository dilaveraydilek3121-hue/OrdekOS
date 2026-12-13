#!/bin/sh -e

HOSTNAME="${1:-ordekos}"
tmp="$(mktemp -d)"
trap 'rm -rf "$tmp"' EXIT

mkdir -p "$tmp/etc/apk/keys" \
  "$tmp/usr/share/backgrounds/OrdekOS" \
  "$tmp/etc/skel/.config/xfce4/xfconf/xfce-perchannel-xml" \
  "$tmp/root/.config/xfce4/xfconf/xfce-perchannel-xml" \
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
xfce4
xfce4-session
xfce4-panel
xfce4-settings
xfce4-terminal
xfwm4
xfdesktop
xfconf
thunar
thunar-volman
xinit
xterm
exo
xdg-utils
desktop-file-utils
shared-mime-info
hicolor-icon-theme
xorg-server
xf86-input-libinput
xf86-input-evdev
xf86-video-vesa
dbus
dbus-x11
elogind
polkit
networkmanager
networkmanager-wifi
firefox-esr
mousepad
ristretto
pavucontrol
alsa-utils
adwaita-icon-theme
papirus-icon-theme
font-noto
font-noto-emoji
doas
sudo
EOF

if [ -f "$PROFILE_DIR/profile/ordekos-signing.rsa.pub" ]; then
  cp "$PROFILE_DIR/profile/ordekos-signing.rsa.pub" "$tmp/etc/apk/keys/"
fi
if [ ! -s "$PROFILE_DIR/assets/OrdekOS.png" ]; then
  echo "ERROR: assets/OrdekOS.png is missing or empty" >&2
  exit 1
fi
install -m 0644 "$PROFILE_DIR/assets/OrdekOS.png" "$tmp/usr/share/backgrounds/OrdekOS/OrdekOS.png"

cat > "$tmp/etc/skel/.gtkrc-2.0" <<'EOF'
gtk-theme-name="Adwaita-dark"
gtk-icon-theme-name="Papirus-Dark"
gtk-font-name="Noto Sans 10"
EOF
cat > "$tmp/etc/skel/.config/xfce4/xfconf/xfce-perchannel-xml/xsettings.xml" <<'EOF'
<?xml version="1.0" encoding="UTF-8"?>
<channel name="xsettings" version="1.0">
  <property name="Net" type="empty">
    <property name="ThemeName" type="string" value="Adwaita-dark"/>
    <property name="IconThemeName" type="string" value="Papirus-Dark"/>
  </property>
</channel>
EOF
cat > "$tmp/etc/skel/.config/xfce4/xfconf/xfce-perchannel-xml/xfce4-desktop.xml" <<'EOF'
<?xml version="1.0" encoding="UTF-8"?>
<channel name="xfce4-desktop" version="1.0">
  <property name="backdrop" type="empty">
    <property name="screen0" type="empty">
      <property name="monitorVirtual-0" type="empty">
        <property name="workspace0" type="empty">
          <property name="last-image" type="string" value="/usr/share/backgrounds/OrdekOS/OrdekOS.png"/>
          <property name="image-style" type="int" value="5"/>
        </property>
      </property>
    </property>
  </property>
</channel>
EOF
cat > "$tmp/root/.config/xfce4/xfconf/xfce-perchannel-xml/xfce4-desktop.xml" <<'EOF'
<?xml version="1.0" encoding="UTF-8"?>
<channel name="xfce4-desktop" version="1.0">
  <property name="backdrop" type="empty">
    <property name="screen0" type="empty">
      <property name="monitorVirtual-0" type="empty">
        <property name="workspace0" type="empty">
          <property name="last-image" type="string" value="/usr/share/backgrounds/OrdekOS/OrdekOS.png"/>
          <property name="image-style" type="int" value="5"/>
        </property>
      </property>
    </property>
  </property>
</channel>
EOF

# Start XFCE only after Xorg is ready, with its own D-Bus session.
cat > "$tmp/root/.xinitrc" <<'EOF'
#!/bin/sh
exec dbus-run-session -- startxfce4
EOF
chmod 0755 "$tmp/root/.xinitrc"

# The live console starts X only after an interactive root login on tty1.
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
for svc in dbus elogind NetworkManager; do
  ln -sf "/etc/init.d/$svc" "$tmp/etc/runlevels/default/$svc"
done

tar -czf "$HOSTNAME.apkovl.tar.gz" -C "$tmp" .
