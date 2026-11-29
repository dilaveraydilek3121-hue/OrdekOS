#!/bin/sh -e

HOSTNAME="${1:-ordekos}"
tmp="$(mktemp -d)"
trap 'rm -rf "$tmp"' EXIT

mkdir -p "$tmp/etc/apk/keys" \
  "$tmp/usr/share/backgrounds/OrdekOS" \
  "$tmp/etc/skel/.config/xfce4/xfconf/xfce-perchannel-xml" \
  "$tmp/etc/runlevels/default" \
  "$tmp/home/ordek/.config/xfce4/xfconf/xfce-perchannel-xml" \
  "$tmp/root"

echo "$HOSTNAME" > "$tmp/etc/hostname"
cat > "$tmp/etc/fstab" <<'EOF'
tmpfs / tmpfs rw,nosuid,nodev,mode=0755,size=2G 0 0
EOF

cat > "$tmp/etc/apk/world" <<'EOF'
alpine-base
xfce4
xfce4-session
xfce4-panel
xfce4-terminal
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
if [ -f "$PROFILE_DIR/assets/OrdekOS-wallpaper.svg" ]; then
  cp "$PROFILE_DIR/assets/OrdekOS-wallpaper.svg" "$tmp/usr/share/backgrounds/OrdekOS/OrdekOS.svg"
fi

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
          <property name="last-image" type="string" value="/usr/share/backgrounds/OrdekOS/OrdekOS.svg"/>
          <property name="image-style" type="int" value="5"/>
        </property>
      </property>
    </property>
  </property>
</channel>
EOF

# A regular desktop account keeps GUI applications and D-Bus out of the root session.
cat > "$tmp/etc/passwd" <<'EOF'
ordek:x:1000:1000:OrdekOS User:/home/ordek:/bin/ash
EOF
cat > "$tmp/etc/group" <<'EOF'
ordek:x:1000:
EOF
cat > "$tmp/etc/shadow" <<'EOF'
ordek:!:0:0:99999:7:::
EOF

cp "$tmp/etc/skel/.gtkrc-2.0" "$tmp/home/ordek/.gtkrc-2.0"
cp -R "$tmp/etc/skel/.config/." "$tmp/home/ordek/.config/"
cat > "$tmp/home/ordek/.xinitrc" <<'EOF'
#!/bin/sh
exec dbus-run-session -- startxfce4
EOF
chmod 0755 "$tmp/home/ordek/.xinitrc"
chown -R 1000:1000 "$tmp/home/ordek"

for svc in devfs dmesg mdev hwdrivers modloop; do
  mkdir -p "$tmp/etc/runlevels/sysinit"
  ln -sf "/etc/init.d/$svc" "$tmp/etc/runlevels/sysinit/$svc"
done
for svc in hwclock modules sysctl hostname bootmisc syslog; do
  mkdir -p "$tmp/etc/runlevels/boot"
  ln -sf "/etc/init.d/$svc" "$tmp/etc/runlevels/boot/$svc"
done
for svc in dbus elogind NetworkManager; do
  ln -sf "/etc/init.d/$svc" "$tmp/etc/runlevels/default/$svc"
done

# Root console login hands the graphical session to the unprivileged desktop user.
cat > "$tmp/root/.profile" <<'EOF'
if [ "$(tty 2>/dev/null)" = "/dev/tty1" ] && [ -z "$DISPLAY" ]; then
  exec su - ordek -c startx
fi
EOF

tar -czf "$HOSTNAME.apkovl.tar.gz" -C "$tmp" .
