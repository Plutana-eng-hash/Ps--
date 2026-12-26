# Ps-◇

Ps-◇ is an experimental Debian 13 (trixie) live desktop for x86_64 PCs. It combines KDE Plasma, a black-and-purple Windows-inspired layout, Firefox ESR, NetworkManager, local accounts, hardware diagnostics and a Windows application compatibility toolkit.

> **Compatibility is application-specific.** Wine runs supported Windows user-space software; it is not Windows and cannot load arbitrary Windows kernel drivers. Fortnite and games whose anti-cheat does not explicitly support Wine/Proton remain unsupported.

## Features

- KDE Plasma desktop with Ps-Obsidian dark styling and purple accents.
- Firefox ESR, NetworkManager and wireless networking.
- **Ps-◇ Compatibility Center** for launching EXE files, inspecting Wine/Vulkan components and managing per-app prefixes.
- EXE file association: open supported Windows executables from the file manager with Ps-◇ Wine.
- Expanded KDE utilities: Discover, System Monitor, Plasma widgets, Firewall, KDE Connect, archive tools, screenshot, document viewer, file manager and partition manager.
- **ps-run-exe** command-line launcher. Each executable gets a separate 64-bit WoW64 Wine prefix by default.
- Wine, Winetricks, cabextract, Vulkan tools, Mesa Vulkan drivers, GameMode and MangoHud from Debian packages.
- Native C++ Hardware & Compatibility Report.
- Local Linux account creation without a Microsoft account.
- Plutana Minecraft 1.16.5 Linux launcher with bundled Java 8 runtime.

## Build the ISO

The supported build is GitHub Actions: open **Actions → Build Ps-◇ bootable ISO → Run workflow** and download the `ps-geo-amd64-live-install-iso` artifact. Pushes to `main` and version tags trigger builds. Version tags beginning with `v` also publish the ISO and checksum as a GitHub Release.

For a Debian 13/Ubuntu build host with root privileges and internet access:

```bash
sudo apt update
sudo apt install -y live-build debootstrap squashfs-tools xorriso grub-pc-bin grub-efi-amd64-bin mtools
sudo bash ./scripts/build-iso.sh
```

The ISO and SHA256 file are written to `build/`. A successful workflow artifact is not a substitute for testing the ISO on real hardware or in a VM.

## Run Windows programs

Open **Ps-◇ Compatibility Center** from the application menu, choose **Run a Windows .exe**, and select the file. You can also open an EXE from Dolphin using its Ps-◇ Wine association. Or use:

```bash
ps-run-exe "$HOME/Downloads/setup.exe"
```

The launcher stores isolated prefixes under `~/.local/share/ps-geo/wine-prefixes/`. Use Winetricks per prefix to add required runtimes. See [EXE compatibility](docs/EXE-COMPATIBILITY.md) and [the compatibility matrix](docs/COMPATIBILITY.md).

### Compatibility components

| Technology | Purpose |
|---|---|
| Wine / WoW64 | 32-bit and 64-bit Windows user-space apps |
| Winetricks | Per-prefix runtimes and DLL helpers |
| DXVK | Direct3D 9/10/11 over Vulkan |
| VKD3D / VKD3D-Proton | Direct3D 12 translation; implementation/version dependent |
| Vulkan tools | Driver and device diagnostics |
| GameMode / MangoHud | Optional gaming performance controls and overlay |

DXVK/VKD3D require compatible GPU drivers and Vulkan. Steam/Proton and Bottles are not currently preinstalled in the base ISO; this avoids silently adding large third-party package sources and storage costs. No compatibility layer guarantees a specific game or installer will work.

Unsupported or limited categories include Windows kernel drivers, many Microsoft Store/UWP applications, software requiring unavailable Windows services, and anti-cheat titles without publisher support. A Windows VM is separate, requires a licensed Windows installation and significantly more hardware resources.

## System requirements and scope

- Target architecture: amd64 / x86_64.
- Minimum target: 4 GiB RAM, dual-core x86_64 CPU and 25 GiB installation storage.
- Recommended: 8 GiB RAM, four CPU cores, SSD and Vulkan-capable GPU.
- Live USB and live HDD boot are intended. Persistence requires a configured writable persistence area.
- BIOS/UEFI hybrid boot is intended; Secure Boot signing is not configured.
- Calamares is included, but its complete install flow must be validated before describing installation as production-ready.
- The target idle RAM and boot-time figures are estimates, not measured guarantees.

## Live USB and installation

The hybrid ISO is intended to boot as a live system from USB or DVD, and includes Calamares plus Debian installer settings for installation to an internal SSD/HDD. Choose the live boot entry to try Ps-◇ without installing. Launch **Install Ps-◇ to Disk** from the application menu only when you intend to install. Carefully review every disk/partition change before confirming. The installer still needs VM and physical-hardware validation before a release can be called production-ready.

## Rufus

Select the ISO in Rufus and write it to the correct USB drive. If prompted, choose **DD Image mode** to preserve the hybrid image layout. **Writing erases the selected USB drive.** Back up important data first. Secure Boot is not yet signed or validated. Optional persistence is not automatically configured; see [Rufus and installation guide](docs/RUFUS.md).

## Plutana Minecraft

The ISO build includes Plutana Minecraft 1.16.5, its matching JAR/JSON and a Temurin Java 8 runtime. Launch it from the application menu or run `plutana`. Game files, libraries, assets, worlds and settings are stored in `~/.local/share/plutana/.minecraft`.

## License and branding

Repository scripts/configuration are provided under the MIT License. Individual packages and assets retain their own licenses. Ps-◇ is independent and is not affiliated with Microsoft; Windows-inspired describes the desktop layout only.
