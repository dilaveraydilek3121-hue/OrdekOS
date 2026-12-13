profile_ordekos() {
    profile_standard
    title="OrdekOS Duckling"
    desc="Lightweight LXDE desktop for low-memory computers"
    profile_abbrev="ordekos"
    image_name="OrdekOS-Duckling"
    image_ext="iso"
    output_format="iso"
    modloop_sign="no"
    apkovl="genapkovl-ordekos.sh"
    hostname="ordekos"
    arch="x86_64"
    kernel_flavors="lts"
    apks="$apks
        lxde lxsession lxpanel pcmanfm openbox lxterminal lxappearance
        lightdm lightdm-openrc lightdm-gtk-greeter
        xorg-server xf86-input-libinput xf86-input-evdev xf86-video-vesa mesa-dri-gallium
        dbus dbus-x11 elogind polkit
        networkmanager networkmanager-wifi network-manager-applet wpa_supplicant
        firefox-esr mousepad ristretto file-roller
        pavucontrol alsa-utils feh
        adwaita-gtk2-theme adwaita-gtk3-theme adwaita-icon-theme papirus-icon-theme
        font-dejavu font-noto font-noto-emoji
        gvfs gvfs-mtp gvfs-smb udisks2 dosfstools exfatprogs ntfs-3g
        bash coreutils util-linux e2fsprogs
        "
}
