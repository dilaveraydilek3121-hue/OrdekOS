# OrdekOS Duckling

OrdekOS Duckling is a minimal live Linux desktop based on Alpine Linux.

## Goals for 0.1

- Alpine Linux 3.25
- Separate x86 (32-bit) and x86_64 (64-bit) ISO builds
- Openbox window manager
- Tint2 panel and PCManFM desktop/file manager
- Xorg with lightweight input/video drivers
- NetworkManager for wired and wireless networking
- Turkish-first project; localization is being developed
- GitHub Actions builds the ISO in the cloud

The first prototype intentionally omits a web browser, office suite, display manager, and installer to keep the image small.

## Build an ISO

1. Open the repository's **Actions** tab.
2. Select **Build OrdekOS Duckling ISO**.
3. Select **Run workflow** and choose the `duckling-0.1-openbox` branch.
4. Wait for both architecture jobs to finish.
5. Download the `OrdekOS-Duckling-0.1-x86` and/or `OrdekOS-Duckling-0.1-x86_64` artifact.

Each artifact contains the ISO and a SHA-256 checksum file. Artifacts are retained for 7 days.

## Test

Test the ISO in a virtual machine before trying it on physical hardware. Start with 1 GB RAM and 1 CPU core; increase RAM if the graphical session is unstable. The live prototype starts Openbox after an interactive root login on tty1.

## Current limitations

- This is a live prototype, not an installer.
- The live session currently uses the root account; do not treat it as a hardened daily-driver system.
- Wi-Fi availability depends on the hardware's firmware support.
- ISO build success does not prove that graphics, networking, audio, or input work on every computer.
- Actual minimum RAM and storage requirements must be measured on tested hardware.
