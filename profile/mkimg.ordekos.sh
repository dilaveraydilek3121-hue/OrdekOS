profile_ordekos() {
    profile_standard
    title="OrdekOS"
    desc="Lightweight orange-and-black Openbox desktop"
    profile_abbrev="ordekos"
    image_name="OrdekOS-Alpine"
    output_filename="OrdekOS-Alpine-0.4-x86_64.iso"
    image_ext="iso"
    output_format="iso"
    modloop_sign="no"
    apkovl="genapkovl-ordekos.sh"
    hostname="ordekos"
    arch="x86_64"
    kernel_flavors="lts"
    apks="$apks
        openbox tint2 pcmanfm pcmanfm-gtk2
        lightdm lightdm-openrc lightdm-gtk-greeter
        xorg-server xf86-input-libinput xf86-video-vesa mesa-dri-gallium
        dbus dbus-x11 elogind polkit
        networkmanager networkmanager-wifi network-manager-applet wpa_supplicant
        firefox-esr xterm mousepad
        feh lxappearance
        adwaita-gtk2-theme adwaita-icon-theme papirus-icon-theme
        font-dejavu font-noto
        gvfs udisks2 dosfstools exfatprogs ntfs-3g
        bash coreutils util-linux e2fsprogs
        "
}
