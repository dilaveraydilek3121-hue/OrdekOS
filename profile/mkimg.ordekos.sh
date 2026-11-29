profile_ordekos() {
    profile_standard
    title="ÖrdekOS Linux"
    desc="ÖrdekOS lightweight desktop based on Alpine Linux"
    profile_abbrev="ordekos"
    image_name="OrdekOS-Linux"
    image_ext="iso"
    output_format="iso"
    modloop_sign="no"
    apkovl="genapkovl-ordekos.sh"
    hostname="ordekos"
    arch="x86_64"
    kernel_flavors="lts"
    apks="$apks
        xfce4 xfce4-session xfce4-panel xfce4-settings xfce4-terminal
        xfwm4 xfdesktop xfconf thunar thunar-volman
        xinit xterm exo xdg-utils desktop-file-utils shared-mime-info hicolor-icon-theme
        xorg-server xf86-input-libinput xf86-input-evdev xf86-video-vesa
        dbus dbus-x11 elogind polkit
        networkmanager networkmanager-wifi
        firefox-esr mousepad ristretto
        pavucontrol alsa-utils
        adwaita-icon-theme papirus-icon-theme
        font-noto font-noto-emoji
        doas sudo
        "
}
