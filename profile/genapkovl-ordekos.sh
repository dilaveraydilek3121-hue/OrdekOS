#!/bin/sh
set -eu

HOSTNAME="${1:-ordekos}"
ROOT="$(CDPATH= cd -- "$(dirname -- "$0")" && pwd)"
TMP="$(mktemp -d)"
trap 'rm -rf "$TMP"' EXIT HUP INT TERM

mkdir -p "$TMP/etc/apk/keys" "$TMP/usr/share/backgrounds/OrdekOS" \
  "$TMP/etc/lightdm" "$TMP/root/.config/openbox" "$TMP/root/Desktop" \
  "$TMP/etc/xdg/tint2" "$TMP/usr/share/applications" \
  "$TMP/usr/share/icons/hicolor/scalable/apps" \
  "$TMP/etc/runlevels/sysinit" "$TMP/etc/runlevels/boot" "$TMP/etc/runlevels/default"

printf '%s\n' "$HOSTNAME" > "$TMP/etc/hostname"
cat > "$TMP/etc/hosts" <<EOF
127.0.0.1 localhost $HOSTNAME
::1 localhost $HOSTNAME
EOF

if [ ! -s "$ROOT/OrdekOS.png" ]; then
  echo "ERROR: OrdekOS.png wallpaper missing from mkimage scripts directory" >&2
  exit 1
fi
install -m 0644 "$ROOT/OrdekOS.png" "$TMP/usr/share/backgrounds/OrdekOS/OrdekOS.png"
set -- "$ROOT"/*.rsa.pub
if [ "$#" -ne 1 ] || [ ! -s "$1" ]; then
  echo "ERROR: exactly one APK repository public key must be present" >&2
  exit 1
fi
key_name="$(basename "$1")"
install -m 0644 "$1" "$TMP/etc/apk/keys/$key_name"
install -m 0644 "$ROOT/icons/"*.svg "$TMP/usr/share/icons/hicolor/scalable/apps/"

cat > "$TMP/etc/lightdm/lightdm.conf" <<'EOF'
[LightDM]
minimum-display-number=0
[Seat:*]
greeter-session=lightdm-gtk-greeter
user-session=openbox
autologin-user=root
autologin-user-timeout=0
EOF

cat > "$TMP/etc/lightdm/lightdm-gtk-greeter.conf" <<'EOF'
[greeter]
background=/usr/share/backgrounds/OrdekOS/OrdekOS.png
EOF

cat > "$TMP/root/.config/openbox/autostart" <<'EOF'
#!/bin/sh
feh --no-fehbg --bg-fill /usr/share/backgrounds/OrdekOS/OrdekOS.png &
tint2 &
pcmanfm --desktop --profile=OrdekOS &
nm-applet &
EOF
chmod 0755 "$TMP/root/.config/openbox/autostart"

cat > "$TMP/etc/xdg/tint2/tint2rc" <<'EOF'
# OrdekOS dark orange panel
panel_items = LTSBC
panel_monitor = all
panel_position = bottom center horizontal
panel_size = 98% 42
panel_margin = 0 8
panel_padding = 8 5 8
panel_background_id = 1
wm_menu = 1
panel_dock = 0
panel_layer = top
panel_urgent_blink = 1
taskbar_mode = single_desktop
taskbar_padding = 4 2 4
taskbar_background_id = 0
taskbar_active_background_id = 2
taskbar_name = 0
task_icon = 1
task_text = 0
task_maximum_size = 38 38
systray_padding = 8 4 8
systray_sort = ascending
clock_format = %H:%M
clock_tooltip = %A %d %B %Y
clock_padding = 8 0
launcher_padding = 6 4 6
launcher_icon_size = 32
launcher_item_app = /usr/share/applications/ordekos-files.desktop
launcher_item_app = /usr/share/applications/ordekos-browser.desktop
launcher_item_app = /usr/share/applications/ordekos-terminal.desktop
launcher_item_app = /usr/share/applications/ordekos-editor.desktop
battery_padding = 4 0
separator = new
separator_background_id = 0
separator_color = #ff8500 35
separator_size = 1
rounded = 12
background_color = #111111 92
border_color = #ff8500 35
EOF

cat > "$TMP/root/.gtkrc-2.0" <<'EOF'
gtk-icon-theme-name="hicolor"
gtk-font-name="DejaVu Sans 10"
EOF
cat > "$TMP/root/.profile" <<'EOF'
export LANG=tr_TR.UTF-8
export LC_ALL=tr_TR.UTF-8
EOF

cat > "$TMP/usr/share/applications/ordekos-files.desktop" <<'EOF'
[Desktop Entry]
Type=Application
Name=Dosyalar
Exec=pcmanfm
Icon=ordekos-files
Terminal=false
Categories=System;FileManager;
EOF
cat > "$TMP/usr/share/applications/ordekos-browser.desktop" <<'EOF'
[Desktop Entry]
Type=Application
Name=Ordek Tarayıcı
Exec=firefox
Icon=ordekos-browser
Terminal=false
Categories=Network;WebBrowser;
EOF
cat > "$TMP/usr/share/applications/ordekos-terminal.desktop" <<'EOF'
[Desktop Entry]
Type=Application
Name=Terminal
Exec=xterm
Icon=ordekos-terminal
Terminal=false
Categories=System;TerminalEmulator;
EOF
cat > "$TMP/usr/share/applications/ordekos-editor.desktop" <<'EOF'
[Desktop Entry]
Type=Application
Name=Metin Düzenleyici
Exec=mousepad
Icon=ordekos-editor
Terminal=false
Categories=Utility;TextEditor;
EOF

cat > "$TMP/root/Desktop/Bilgisayar.desktop" <<'EOF'
[Desktop Entry]
Type=Application
Name=Bilgisayar
Comment=Dosya sistemi
Exec=pcmanfm /
Icon=ordekos-computer
Terminal=false
EOF
cat > "$TMP/root/Desktop/Dosyalar.desktop" <<'EOF'
[Desktop Entry]
Type=Application
Name=Dosyalar
Exec=pcmanfm
Icon=ordekos-files
Terminal=false
EOF
cat > "$TMP/root/Desktop/Cop.desktop" <<'EOF'
[Desktop Entry]
Type=Link
Name=Çöp Kutusu
URL=trash:///
Icon=ordekos-trash
EOF
cat > "$TMP/root/Desktop/Terminal.desktop" <<'EOF'
[Desktop Entry]
Type=Application
Name=Terminal
Exec=xterm
Icon=ordekos-terminal
Terminal=false
EOF
cat > "$TMP/root/Desktop/Ordek-Tarayici.desktop" <<'EOF'
[Desktop Entry]
Type=Application
Name=Ordek Tarayıcı
Exec=firefox
Icon=ordekos-browser
Terminal=false
EOF
cat > "$TMP/root/Desktop/Metin-Duzenleyici.desktop" <<'EOF'
[Desktop Entry]
Type=Application
Name=Metin Düzenleyici
Exec=mousepad
Icon=ordekos-editor
Terminal=false
EOF
chmod 0755 "$TMP/root/Desktop/"*.desktop

for svc in devfs dmesg mdev hwdrivers modloop; do
  ln -sf "/etc/init.d/$svc" "$TMP/etc/runlevels/sysinit/$svc"
done
for svc in hwclock modules sysctl hostname bootmisc syslog; do
  ln -sf "/etc/init.d/$svc" "$TMP/etc/runlevels/boot/$svc"
done
for svc in dbus elogind networkmanager lightdm; do
  ln -sf "/etc/init.d/$svc" "$TMP/etc/runlevels/default/$svc"
done

tar -czf "$HOSTNAME.apkovl.tar.gz" -C "$TMP" .
