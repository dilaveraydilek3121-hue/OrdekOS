#!/bin/sh -e

HOSTNAME="${1:-ordekos}"
tmp="$(mktemp -d)"
trap 'rm -rf "$tmp"' EXIT

mkdir -p "$tmp/etc/apk/keys" \
  "$tmp/usr/share/backgrounds/OrdekOS" \
  "$tmp/etc/skel/.config/xfce4/xfconf/xfce-perchannel-xml" \
  "$tmp/etc/runlevels/default" \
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

# Configure the default XFCE session for the unprivileged desktop account.
cat > "$tmp/etc/skel/.xinitrc" <<'EOF'
#!/bin/sh
exec dbus-run-session -- startxfce4
EOF
chmod 0755 "$tmp/etc/skel/.xinitrc"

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

# Create the desktop account on first graphical login, then start XFCE as that user.
cat > "$tmp/root/.profile" <<'EOF'
if [ "$(tty 2>/dev/null)" = "/dev/tty1" ] && [ -z "$DISPLAY" ]; then
  # The live root filesystem is a tmpfs; ensure the home path exists and is traversable.
  chmod 0755 /
  mkdir -p /home/ordek
  chmod 0755 /home
  if ! id ordek >/dev/null 2>&1; then
    adduser -D -u 1000 -h /home/ordek -s /bin/ash ordek
    cp -R /etc/skel/. /home/ordek/
  fi
  chown -R ordek:ordek /home/ordek
  chmod 0755 /home
  chmod 0700 /home/ordek
  cd /home/ordek
  exec su - ordek -c startx
fi
EOF

tar -czf "$HOSTNAME.apkovl.tar.gz" -C "$tmp" .
