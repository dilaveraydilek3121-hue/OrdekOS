#!/bin/sh
set -eu

mkdir -p "$ROOT/etc/apk/keys" "$ROOT/usr/share/backgrounds/OrdekOS" \
  "$ROOT/etc/skel/.config/xfce4/xfconf/xfce-perchannel-xml" \
  "$ROOT/etc/runlevels/default"

echo "OrdekOS" > "$ROOT/etc/hostname"

if [ -f "$PROFILE_DIR/profile/ordekos-signing.rsa.pub" ]; then
  cp "$PROFILE_DIR/profile/ordekos-signing.rsa.pub" "$ROOT/etc/apk/keys/"
fi

if [ -f "$PROFILE_DIR/assets/OrdekOS-wallpaper.svg" ]; then
  cp "$PROFILE_DIR/assets/OrdekOS-wallpaper.svg" \
    "$ROOT/usr/share/backgrounds/OrdekOS/OrdekOS.svg"
fi

cat > "$ROOT/etc/skel/.gtkrc-2.0" <<'EOF'
gtk-theme-name="Adwaita-dark"
gtk-icon-theme-name="Papirus-Dark"
gtk-font-name="Noto Sans 10"
EOF

cat > "$ROOT/etc/skel/.config/xfce4/xfconf/xfce-perchannel-xml/xsettings.xml" <<'EOF'
<?xml version="1.0" encoding="UTF-8"?>
<channel name="xsettings" version="1.0">
  <property name="Net" type="empty">
    <property name="ThemeName" type="string" value="Adwaita-dark"/>
    <property name="IconThemeName" type="string" value="Papirus-Dark"/>
  </property>
</channel>
EOF

cat > "$ROOT/etc/skel/.config/xfce4/xfconf/xfce-perchannel-xml/xfce4-desktop.xml" <<'EOF'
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

ln -sf /etc/init.d/dbus "$ROOT/etc/runlevels/default/dbus" || true
ln -sf /etc/init.d/lightdm "$ROOT/etc/runlevels/default/lightdm" || true
ln -sf /etc/init.d/NetworkManager "$ROOT/etc/runlevels/default/NetworkManager" || true

cat > "$ROOT/etc/lightdm/lightdm-gtk-greeter.conf" <<'EOF'
[greeter]
theme-name=Adwaita-dark
icon-theme-name=Papirus-Dark
background=/usr/share/backgrounds/OrdekOS/OrdekOS.svg
EOF
