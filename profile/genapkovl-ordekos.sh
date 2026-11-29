#!/bin/sh -e

HOSTNAME="${1:-ordekos}"
tmp="$(mktemp -d)"
trap 'rm -rf "$tmp"' EXIT

mkdir -p "$tmp/etc/apk/keys" \
  "$tmp/usr/share/backgrounds/OrdekOS" \
  "$tmp/etc/skel/.config/xfce4/xfconf/xfce-perchannel-xml" \
  "$tmp/etc/runlevels/default" \
  "$tmp/etc/lightdm" \
  "$tmp/var/lib/lightdm" \
  "$tmp/var/lib/lightdm-data" \
  "$tmp/var/cache/lightdm" \
  "$tmp/root"

echo "$HOSTNAME" > "$tmp/etc/hostname"
# Give the diskless live root enough room for the XFCE desktop.
cat > "$tmp/etc/fstab" <<'EOF'
tmpfs / tmpfs rw,nosuid,nodev,mode=0755,size=2G 0 0
EOF
cat > "$tmp/etc/apk/world" <<'EOF'
alpine-base
xfce4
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
  cp "$PROFILE_DIR/assets/OrdekOS-wallpaper.svg" \
    "$tmp/usr/share/backgrounds/OrdekOS/OrdekOS.svg"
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

for svc in devfs dmesg mdev hwdrivers modloop; do
  mkdir -p "$tmp/etc/runlevels/sysinit"
  ln -sf "/etc/init.d/$svc" "$tmp/etc/runlevels/sysinit/$svc"
done
for svc in hwclock modules sysctl hostname bootmisc syslog; do
  mkdir -p "$tmp/etc/runlevels/boot"
  ln -sf "/etc/init.d/$svc" "$tmp/etc/runlevels/boot/$svc"
done
for svc in dbus elogind NetworkManager; do
  mkdir -p "$tmp/etc/runlevels/default"
  ln -sf "/etc/init.d/$svc" "$tmp/etc/runlevels/default/$svc"
done

# Start XFCE with a private D-Bus session after the live root logs in on tty1.
# This bypasses LightDM, whose greeter currently fails on the live image.
cat > "$tmp/root/.profile" <<'EOF'
if [ "$(tty 2>/dev/null)" = "/dev/tty1" ] && [ -z "$DISPLAY" ]; then
  exec dbus-run-session startx /usr/bin/startxfce4 -- -nolisten tcp
fi
EOF
cat > "$tmp/etc/lightdm/lightdm-gtk-greeter.conf" <<'EOF'
[greeter]
theme-name=Adwaita-dark
icon-theme-name=Papirus-Dark
background=/usr/share/backgrounds/OrdekOS/OrdekOS.svg
EOF

# greeter-user is a global LightDM option; session and greeter selection are seat options.
cat > "$tmp/etc/lightdm/lightdm.conf" <<'EOF'
[LightDM]
logind-check-graphical=false
greeter-user=lightdm

[Seat:*]
greeter-session=lightdm-gtk-greeter
user-session=xfce
EOF

tar -czf "$HOSTNAME.apkovl.tar.gz" -C "$tmp" .
