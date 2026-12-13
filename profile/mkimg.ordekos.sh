profile_ordekos() {
    profile_standard
    title="OrdekOS Duckling"
    desc="Minimal Openbox live desktop based on Alpine Linux"
    profile_abbrev="ordekos"
    image_name="OrdekOS-Duckling"
    image_ext="iso"
    output_format="iso"
    modloop_sign="no"
    apkovl="genapkovl-ordekos.sh"
    hostname="ordekos"
    kernel_flavors="lts"
    apks="$apks
        openbox tint2 pcmanfm xterm feh
        xinit xorg-server xf86-input-libinput xf86-video-vesa
        dbus dbus-x11
        networkmanager networkmanager-wifi wpa_supplicant
        font-dejavu
    "
}
