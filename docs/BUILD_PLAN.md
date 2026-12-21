# Ps-◇ engineering and release plan

## Corrections and product boundary

"Full .exe compatibility" is not achievable on Linux. Ps-◇ targets broad application compatibility through Wine, Winetricks and optional Bottles; Proton is intended for Steam games. Compatibility is application- and version-specific. Windows kernel drivers, many Store/UWP apps and some protected games cannot run this way.

Fortnite is unsupported: its Easy Anti-Cheat deployment does not provide supported Wine/Proton compatibility. A Windows VM with GPU passthrough is the theoretical alternative, but requires compatible IOMMU hardware, a dedicated GPU and substantial resources; it is not a practical lightweight-PC promise.

This project uses Debian 13 amd64 assumptions. Inspect the live-build configuration and test before release. Do not redistribute Windows binaries/assets, proprietary fonts or codecs without rights. The UI is Windows-11-inspired, not Windows 11 and not affiliated with Microsoft. Firefox is obtained from Debian's Firefox ESR package; retain Debian/Mozilla attribution and trademark requirements.

## Phase 1 — Base

| Option | Strength | Trade-off |
|---|---|---|
| Debian + live-build | Mature packages, reproducible live ISO, stable base | Some packages lag rolling releases |
| Ubuntu + live-build | Hardware support and broad ecosystem | More distribution services and customization |
| Arch + archiso | New software and flexible image recipes | Rolling-release maintenance burden |
| Alpine + mkosi | Small base | Desktop and binary compatibility integration work |
| Debian + mkosi | Flexible image assembly | More custom installer/boot integration |

Recommendation: Debian 13 + live-build. KDE Plasma provides a complete panel, launcher, system tray, settings and window manager without writing a compositor. An XFCE edition can be considered later for lower-RAM devices.

## Phase 2 — Shell and visual system

- KDE Plasma panel at the bottom; Kickoff launcher; system tray and clock.
- KWin window decorations; Breeze-derived icons and controls.
- Palette: background #09080D; surface #15121D; elevated #211A2D; accent #A970FF; secondary accent #7542C8; text #F5F1FA; muted text #A9A1B5; border #30263D.
- Spacing scale 4/8/12/16/24 px; 10–14 px corner radius.
- Noto Sans UI font; JetBrains Mono for terminal/code.
- GTK and Qt should use matching dark palettes. Wallpaper and any custom icon artwork must be original or appropriately licensed.
- Avoid multiple panels, duplicate launchers, animations that cost battery, and unnecessary desktop extensions.

## Phase 3 — Live/install

- live-build creates an ISO-hybrid image; live-boot provides the live root and writable overlay.
- Intended boot modes: UEFI and legacy BIOS on amd64. Secure Boot is not configured.
- Persistence is optional and must be separately tested/configured on a writable USB partition or persistence file.
- Calamares is included as the intended installer frontend. Its distro-specific module configuration, partitioning, bootloader installation and post-install behavior must be validated before a release is described as install-ready.
- Suggested installed layout: GPT; 512 MiB FAT32 EFI System Partition mounted at /boot/efi; ext4 root at least 30 GiB; optional swap and separate /home. Install GRUB to the target disk.

## Phase 4 — CI

The workflow builds one ISO, validates its checksum and uploads an artifact. It frees some runner storage and has a 330-minute timeout, below the six-hour ceiling. Keep the image under a 4.5 GiB target where practical. GitHub-hosted runners have limited free disk (often roughly 14 GiB available after image provisioning), and package extraction can exceed it. Do not build multiple images concurrently on one runner. Cache package archives only as an optimization, not as a correctness requirement.

Hosted runners do not guarantee KVM or nested virtualization. CI should not claim successful hardware boot/install tests. Use software-emulated smoke tests only if runtime permits, or a dedicated self-hosted QEMU/KVM runner for BIOS, OVMF and disk-install testing.

## Phase 5 — Windows compatibility

Default image: Wine/Wine64, Winetricks and Wine fonts. Add DXVK and VKD3D-Proton only after validating Vulkan driver coverage and packaging/licensing. Bottles and Steam/Proton are optional post-install choices to limit ISO size. Each prefix isolates dependencies. Do not bundle Microsoft DLLs or Windows runtime installers unless their licenses permit redistribution.

## Phase 6 — Release gates

Test on QEMU BIOS and UEFI, then on physical UEFI hardware. Verify networking, Firefox HTTPS, audio, display, theme, Wine sample application, Calamares installation to a disposable disk and first boot of the installed system. Record hardware, package versions, test app version and results. An ISO build passing is not equivalent to a boot or installation passing.

## Measurable targets (engineering goals, not measured results)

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

## Default app rationale

KDE Plasma provides the shell; Dolphin and Ark provide file management/archive support; Konsole provides terminal access; Firefox ESR provides the browser; NetworkManager provides wired/wireless networking; Calamares provides the intended installer; Wine/Winetricks provide Windows compatibility. Avoid shipping a full office suite, multiple browsers, multiple terminals, Steam, Bottles and development toolchains in the base ISO.
