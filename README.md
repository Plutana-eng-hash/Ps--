# Ps-◇

Ps-◇ is an experimental Debian 13 (trixie) live desktop for x86_64 PCs. It combines KDE Plasma, a black-and-purple Windows-inspired layout, Firefox ESR, NetworkManager, local accounts, hardware diagnostics, a Calamares installer and a Windows application/gaming compatibility toolkit.

> **Compatibility is application-specific.** Wine runs supported Windows user-space software; it is not Windows and cannot load arbitrary Windows kernel drivers. Fortnite and games whose anti-cheat does not explicitly support Wine/Proton remain unsupported.

## Features

- KDE Plasma desktop with Ps-Obsidian dark styling and purple accents.
- Firefox ESR, NetworkManager, Wi-Fi firmware and wired networking.
- **Ps-◇ Compatibility Center** for launching EXE files, inspecting Wine/Vulkan components and managing per-app prefixes.
- EXE file association: open supported Windows executables from Dolphin with Ps-◇ Wine.
- **ps-run-exe** launcher with isolated per-application Wine prefixes.
- Wine/Wine64 and i386 multiarch Wine runtime for 64-bit and 32-bit Windows applications.
- Winetricks, cabextract, 7-Zip and common Windows-compatible fonts.
- DXVK for Direct3D 8/9/10/11, VKD3D libraries for Direct3D 12, and 32-bit/64-bit Vulkan/Mesa libraries.
- Steam installer and Steam device rules; Steam downloads its client/runtime and game files when first launched.
- GameMode and MangoHud.
- KDE Discover with Flatpak backend; Flathub is registered during the image build when network access permits. Bottles, Heroic and Lutris can be installed from Flathub after installation.
- Calamares graphical installer with Debian's Calamares settings package.
- Live boot system, local Linux account, hardware diagnostics and Plutana Minecraft 1.16.5 with bundled Java 8 runtime.

## Build the ISO

Open **Actions → Build Ps-◇ bootable ISO → Run workflow** and download the ps-geo-amd64-live-install-iso artifact. Pushes to main and version tags trigger builds. Version tags beginning with v also publish the ISO and checksum as a GitHub Release.

For a Debian 13/Ubuntu build host with root privileges and internet access:

~~~bash
sudo apt update
sudo apt install -y live-build debootstrap squashfs-tools xorriso grub-pc-bin grub-efi-amd64-bin mtools
sudo bash ./scripts/build-iso.sh
~~~

The ISO and SHA256 file are written to build/. A successful workflow artifact is not a substitute for testing the ISO on real hardware or in a VM.

## Run Windows programs

Open **Ps-◇ Compatibility Center** from the application menu, choose **Run a Windows .exe**, and select the file. You can also open an EXE from Dolphin using its Ps-◇ Wine association. Or use:

~~~bash
ps-run-exe "$HOME/Downloads/setup.exe"
~~~

The launcher stores isolated prefixes under ~/.local/share/ps-geo/wine-prefixes/. Use Winetricks per prefix to add required runtimes. See docs/EXE-COMPATIBILITY.md and docs/COMPATIBILITY.md.

### Compatibility components

| Technology | Purpose |
|---|---|
| Wine / WoW64 + i386 runtime | 32-bit and 64-bit Windows user-space apps |
| Winetricks | Per-prefix runtimes and DLL helpers |
| DXVK | Direct3D 8/9/10/11 over Vulkan |
| VKD3D libraries | Direct3D 12 translation components |
| Steam | Steam client installer; Proton is managed by Steam |
| Flatpak / Flathub | Optional Bottles, Heroic and Lutris installation |
| Vulkan / Mesa | 32-bit and 64-bit graphics drivers and diagnostics |
| GameMode / MangoHud | Optional gaming performance controls and overlay |

DXVK/VKD3D require compatible GPU drivers and Vulkan. Steam downloads additional client files and games after first launch. Bottles/Heroic/Lutris are optional Flathub apps, not bundled in the ISO. No compatibility layer guarantees a specific game or installer will work.

Unsupported or limited categories include Windows kernel drivers, many Microsoft Store/UWP applications, software requiring unavailable Windows services, and anti-cheat titles without publisher support. A Windows VM is separate, requires a licensed Windows installation and significantly more hardware resources.

## System requirements and scope

- Target architecture: amd64 / x86_64.
- Minimum target: 4 GiB RAM, dual-core x86_64 CPU and 25 GiB installation storage.
- Recommended: 8 GiB RAM, four CPU cores, SSD and Vulkan-capable GPU.
- Live USB and live HDD boot are intended. Persistence requires a separately configured writable persistence area.
- BIOS/UEFI hybrid boot is intended; Secure Boot signing is not configured.
- Calamares and Debian settings are included; complete installation still needs VM and physical-hardware validation before describing a release as production-ready.
- Idle RAM and boot-time figures are estimates, not measured guarantees.

## Live USB and installation

The hybrid ISO is intended to boot as a live system from USB or DVD, and includes Calamares plus Debian installer settings for installation to an internal SSD/HDD. Choose the live boot entry to try Ps-◇ without installing. Launch **Install Ps-◇ to Disk** from the application menu only when you intend to install. Carefully review every disk/partition change before confirming. See docs/RUFUS.md.

## Rufus

Select the ISO in Rufus and write it to the correct USB drive. If prompted, choose **DD Image mode** to preserve the hybrid image layout. **Writing erases the selected USB drive.** Back up important data first. Secure Boot is not yet signed or validated. Optional persistence is not automatically configured.

## Plutana Minecraft

The ISO build includes Plutana Minecraft 1.16.5, its matching JAR/JSON and a Temurin Java 8 runtime. Launch it from the application menu or run plutana. Game files, libraries, assets, worlds and settings are stored in ~/.local/share/plutana/.minecraft.

## License and branding

Repository scripts/configuration are provided under the MIT License. Individual packages and assets retain their own licenses. Ps-◇ is independent and is not affiliated with Microsoft; Windows-inspired describes the desktop layout only.
