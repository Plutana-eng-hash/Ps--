# Ps-◇ engineering and release plan

## Product boundary

"Full .exe compatibility" is not achievable on Linux. Ps-◇ targets broad Windows user-space compatibility through Wine/WoW64, Winetricks, DXVK and VKD3D. Steam/Proton is included for supported games; Bottles, Heroic and Lutris are optional Flathub apps. Compatibility is application- and version-specific. Windows kernel drivers, many Store/UWP apps and some protected games cannot run this way.

Fortnite is unsupported: its Easy Anti-Cheat deployment does not provide supported Wine/Proton compatibility. A Windows VM with GPU passthrough is the theoretical alternative, but requires compatible IOMMU hardware, a dedicated GPU and substantial resources; it is not a practical lightweight-PC promise.

This project uses Debian 13 amd64 assumptions. Do not redistribute Windows binaries/assets, proprietary fonts or codecs without rights. The UI is Windows-11-inspired, not Windows 11 and not affiliated with Microsoft.

## Base platform

Debian 13 + live-build is the selected base: mature signed packages, hybrid live media and a conventional Calamares installer. KDE Plasma provides the desktop shell without a custom compositor. An XFCE edition can be considered later for lower-RAM devices.

## Desktop and visual system

- KDE Plasma panel at the bottom; Kickoff launcher; system tray and clock.
- KWin window decorations; Breeze-derived icons and controls.
- Palette: background #09080D; surface #15121D; elevated #211A2D; accent #A970FF; secondary accent #7542C8; text #F5F1FA; muted text #A9A1B5; border #30263D.
- Noto Sans UI font; JetBrains Mono for terminal/code.
- Avoid duplicate panels, excessive animations and unnecessary desktop extensions.

## Live boot and installation

- live-build creates an ISO-hybrid image; live-boot supplies the live root and writable overlay.
- UEFI and legacy BIOS boot are intended on amd64. Secure Boot is not signed or validated.
- Calamares and Debian's calamares-settings-debian package are included, with a dedicated **Install Ps-◇ to Disk** launcher.
- Persistence is optional and must be separately configured/tested on a writable USB partition or file; it is not automatically enabled.
- Test partitioning, EFI bootloader installation, BIOS bootloader installation and first boot of the installed OS on disposable VM disks before claiming production readiness.

## Windows and game compatibility

- Debian Wine/Wine64 plus i386 multiarch Wine runtime for 32-bit and 64-bit EXEs.
- Winetricks, cabextract, 7-Zip and common fonts for runtime setup.
- DXVK 32/64-bit for Direct3D 8/9/10/11 and VKD3D runtime libraries for Direct3D 12.
- Steam installer and Steam device rules; Steam downloads its client/runtime and games on first launch.
- GameMode and MangoHud for game performance monitoring.
- Discover Flatpak backend and Flathub remote for optional Bottles, Heroic and Lutris. These are not bundled as complete runtimes to keep the base ISO smaller.
- Keep package sources signed and official; avoid downloading random DLL bundles or installing untrusted Wine repositories.

## CI and release

The workflow builds one hybrid ISO, checks its SHA256, inspects El Torito BIOS/EFI boot entries and uploads the ISO, checksum and logs. Pushes to main and version tags trigger builds; version tags publish GitHub Releases. Hosted runners do not guarantee KVM or nested virtualization, so a successful CI build is not a substitute for BIOS/UEFI boot and install testing.

## Release gates

Test on QEMU BIOS and UEFI, then on physical hardware. Verify networking, Firefox HTTPS, audio, display, theme, 32-bit and 64-bit Wine sample apps, DXVK detection, Steam startup, Calamares installation to disposable disks and first boot of the installed system. Record hardware, package versions, exact app version and results. An ISO build passing is not equivalent to a successful installation.

## Engineering targets (not measured results)

| Metric | Target |
|---|---|
| Minimum memory | 4 GiB |
| Recommended memory | 8 GiB |
| CPU | x86_64, dual-core minimum; four cores recommended |
| Idle RAM | 1.2–1.8 GiB after login, hardware/session dependent |
| Cold boot | 25–45 seconds from SSD, hardware dependent |
| ISO | Aim below 4.5 GiB |
| Boot | UEFI + legacy BIOS intended |
| Persistence | Optional; not enabled by default |
| Installed disk | 25 GiB minimum; 40 GiB recommended |
