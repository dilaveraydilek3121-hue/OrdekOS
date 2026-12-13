#!/bin/sh -e
HOSTNAME="${1:-ordekos}"
tmp="$(mktemp -d)"
trap 'rm -rf "$tmp"' EXIT
mkdir -p "$tmp/etc/apk/keys" "$tmp/usr/share/backgrounds/OrdekOS" "$tmp/etc/lightdm" "$tmp/etc/runlevels/default" "$tmp/etc/runlevels/sysinit" "$tmp/etc/runlevels/boot" "$tmp/root/.config/openbox" "$tmp/root/.config/lxsession/LXDE" "$tmp/root"
echo "$HOSTNAME" > "$tmp/etc/hostname"
cat > "$tmp/etc/hosts" <<EOF
127.0.0.1 localhost $HOSTNAME
::1 localhost $HOSTNAME
EOF
cat > "$tmp/etc/apk/world" <<'EOF'
alpine-base
lxde
lxsession
lxpanel
pcmanfm
openbox
lxterminal
lxappearance
lightdm
lightdm-openrc
lightdm-gtk-greeter
xorg-server
xf86-input-libinput
xf86-input-evdev
xf86-video-vesa
mesa-dri-gallium
dbus
dbus-x11
elogind
polkit
networkmanager
networkmanager-wifi
network-manager-applet
wpa_supplicant
firefox-esr
mousepad
ristretto
file-roller
pavucontrol
alsa-utils
feh
adwaita-gtk2-theme
adwaita-gtk3-theme
adwaita-icon-theme
papirus-icon-theme
font-dejavu
font-noto
font-noto-emoji
gvfs
gvfs-mtp
gvfs-smb
udisks2
dosfstools
exfatprogs
ntfs-3g
bash
coreutils
util-linux
e2fsprogs
EOF
if [ -f "$PROFILE_DIR/profile/ordekos-signing.rsa.pub" ]; then
  cp "$PROFILE_DIR/profile/ordekos-signing.rsa.pub" "$tmp/etc/apk/keys/"
fi
if [ ! -s "$PROFILE_DIR/assets/OrdekOS.png" ]; then
  echo "ERROR: assets/OrdekOS.png is missing or empty" >&2
  exit 1
fi
install -m 0644 "$PROFILE_DIR/assets/OrdekOS.png" "$tmp/usr/share/backgrounds/OrdekOS/OrdekOS.png"
cat > "$tmp/etc/lightdm/lightdm.conf" <<'EOF'
[LightDM]
minimum-display-number=0
[Seat:*]
greeter-session=lightdm-gtk-greeter
user-session=LXDE
autologin-user=root
autologin-user-timeout=0
EOF
cat > "$tmp/etc/lightdm/lightdm-gtk-greeter.conf" <<'EOF'
[greeter]
theme-name=Adwaita-dark
icon-theme-name=Papirus-Dark
background=/usr/share/backgrounds/OrdekOS/OrdekOS.png
indicators=~host;~spacer;~clock;~spacer;~session;~power
EOF
cat > "$tmp/root/.config/openbox/autostart" <<'EOF'
feh --bg-fill /usr/share/backgrounds/OrdekOS/OrdekOS.png &
lxpanel --profile LXDE &
pcmanfm --desktop --profile LXDE &
EOF
cat > "$tmp/root/.config/lxsession/LXDE/autostart" <<'EOF'
@lxpanel --profile LXDE
@pcmanfm --desktop --profile LXDE
@feh --bg-fill /usr/share/backgrounds/OrdekOS/OrdekOS.png
EOF
cat > "$tmp/root/.gtkrc-2.0" <<'EOF'
gtk-theme-name="Adwaita-dark"
gtk-icon-theme-name="Papirus-Dark"
gtk-font-name="Noto Sans 10"
EOF
cat > "$tmp/root/.profile" <<'EOF'
export LANG=tr_TR.UTF-8
EOF
for svc in devfs dmesg mdev hwdrivers modloop; do
  ln -sf "/etc/init.d/$svc" "$tmp/etc/runlevels/sysinit/$svc"
done
for svc in hwclock modules sysctl hostname bootmisc syslog; do
  ln -sf "/etc/init.d/$svc" "$tmp/etc/runlevels/boot/$svc"
done
for svc in dbus elogind NetworkManager lightdm; do
  ln -sf "/etc/init.d/$svc" "$tmp/etc/runlevels/default/$svc"
done
tar -czf "$HOSTNAME.apkovl.tar.gz" -C "$tmp" .
