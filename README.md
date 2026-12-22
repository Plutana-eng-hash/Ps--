# Ps-◇

Ps-◇ is an experimental Debian 13 (trixie) live desktop image for x86_64 PCs. It uses KDE Plasma, a purple/black theme, NetworkManager, Firefox ESR, and an optional Wine compatibility stack.

> **Compatibility notice:** Linux does not provide full Windows compatibility. Wine/Proton support is application-specific. Fortnite and other anti-cheat titles that do not permit Wine/Proton are unsupported. A Windows VM with GPU passthrough is a separate, hardware-intensive option.

## Build

The supported CI build is GitHub Actions: **Actions → Build Ps-◇ ISO → Run workflow**. Download the `ps-iso` artifact. The build targets Debian 13 amd64 and creates a hybrid ISO. The first build may take a while and needs several GB of free runner storage.

For a local Debian 13/Ubuntu build host with root/sudo and internet:

```bash
sudo apt update
sudo apt install -y live-build debootstrap squashfs-tools xorriso grub-pc-bin grub-efi-amd64-bin mtools
sudo bash ./scripts/build-iso.sh
```

The ISO is written to `build/`. Review the build log and test the image before distributing it.

## Current scope and limitations

- x86_64 / amd64 only; UEFI and legacy BIOS hybrid boot are intended.
- Live USB and live HDD boot; optional persistence requires a writable persistence partition or file configured by the user.
- Calamares is included as an installer package, but its module configuration and end-to-end disk installation must be validated on target hardware before calling the installer production-ready.
- Secure Boot signing is not configured.
- Firefox ESR is supplied from Debian packages; this is not Mozilla's branded Firefox distribution unless Debian's applicable branding terms permit it.
- A native C++ **Hardware & Compatibility Report** is available from the System menu (`ps-hardware-check`) to help diagnose detected CPU, RAM, firmware, graphics, Vulkan and network devices.
- Proprietary Windows assets and unlicensed codecs are not redistributed.

## Compatibility

Wine and Winetricks are included in the default image. Bottles and Steam/Proton are better installed by users as needed because they add substantial dependencies and storage. DXVK/VKD3D support depends on GPU drivers and Vulkan availability. See `docs/COMPATIBILITY.md`. Wine's upstream release cadence and Debian's packaged version are different; check `wine --version` on the actual ISO rather than assuming the newest upstream build is bundled.

## Ps-◇ desktop, terminal and local accounts

- The interactive Bash prompt uses the short purple `Ps-◇# Ps-◇

Ps-◇ is an experimental Debian 13 (trixie) live desktop image for x86_64 PCs. It uses KDE Plasma, a purple/black theme, NetworkManager, Firefox ESR, and an optional Wine compatibility stack.

> **Compatibility notice:** Linux does not provide full Windows compatibility. Wine/Proton support is application-specific. Fortnite and other anti-cheat titles that do not permit Wine/Proton are unsupported. A Windows VM with GPU passthrough is a separate, hardware-intensive option.

## Build

The supported CI build is GitHub Actions: **Actions → Build Ps-◇ ISO → Run workflow**. Download the `ps-iso` artifact. The build targets Debian 13 amd64 and creates a hybrid ISO. The first build may take a while and needs several GB of free runner storage.

For a local Debian 13/Ubuntu build host with root/sudo and internet:

```bash
sudo apt update
sudo apt install -y live-build debootstrap squashfs-tools xorriso grub-pc-bin grub-efi-amd64-bin mtools
sudo bash ./scripts/build-iso.sh
```

The ISO is written to `build/`. Review the build log and test the image before distributing it.

## Current scope and limitations

- x86_64 / amd64 only; UEFI and legacy BIOS hybrid boot are intended.
- Live USB and live HDD boot; optional persistence requires a writable persistence partition or file configured by the user.
- Calamares is included as an installer package, but its module configuration and end-to-end disk installation must be validated on target hardware before calling the installer production-ready.
- Secure Boot signing is not configured.
- Firefox ESR is supplied from Debian packages; this is not Mozilla's branded Firefox distribution unless Debian's applicable branding terms permit it.
- A native C++ **Hardware & Compatibility Report** is available from the System menu (`ps-hardware-check`) to help diagnose detected CPU, RAM, firmware, graphics, Vulkan and network devices.
- Proprietary Windows assets and unlicensed codecs are not redistributed.

## Compatibility

Wine and Winetricks are included in the default image. Bottles and Steam/Proton are better installed by users as needed because they add substantial dependencies and storage. DXVK/VKD3D support depends on GPU drivers and Vulkan availability. See `docs/COMPATIBILITY.md`. Wine's upstream release cadence and Debian's packaged version are different; check `wine --version` on the actual ISO rather than assuming the newest upstream build is bundled.

 identity (root uses `Ps-◇#`).
- Konsole uses the near-black **Ps-Obsidian** palette with purple accents.
- **Create Local Account** is available from the System application menu. It creates a normal local Linux user with a password, Bash login shell, home directory, and available desktop/device groups. It does not require a Microsoft account or network connection.
- The live session account is for trying the USB image. For a permanent installation, create the personal account in the installer when its user-creation page is presented; the menu utility can create additional accounts after login.
- The account utility is deliberately user-invoked rather than an automatic first-boot popup. It requests administrator approval only when opened.

The Calamares installer and its full disk-install flow still require end-to-end validation on real or virtual hardware before this project can claim a production-ready installer.

## Minimum target

- Minimum: 4 GiB RAM, dual-core x86_64 CPU, 25 GiB disk for installation.
- Recommended: 8 GiB RAM, four CPU cores, SSD, Vulkan-capable GPU.
- Target idle RAM: 1.2–1.8 GiB after login (hardware, services, display server and Plasma version affect this).
- Target cold boot: 25–45 seconds on a typical SSD; USB and older hardware will be slower.
- ISO budget: 4.5 GiB maximum target; Wine and KDE can push the actual image higher.

## Rufus

Select the downloaded ISO in Rufus, choose the USB device, and start. If Rufus asks, use **DD mode** for the most faithful raw image write. ISO mode may extract/reconstruct the filesystem and can alter boot behavior; use it only if DD mode is unavailable or fails. Writing erases the selected USB.

Linux raw-write example (verify the device carefully; this destroys its contents):

```bash
lsblk
sudo dd if=ps-*.iso of=/dev/sdX bs=4M status=progress conv=fsync
sync
```

Replace `/dev/sdX` with the whole USB device, not a partition such as `/dev/sdX1`.

To install to an internal HDD/SSD, boot the live USB and launch the installer if configured. For manual partitioning use a GPT disk, a 512 MiB FAT32 EFI System Partition mounted at `/boot/efi`, and an ext4 root partition of at least 30 GiB. Install GRUB to the target disk. Back up data first.

## License and branding

This repository's scripts/configuration are provided under the MIT License. Individual packages and assets retain their own licenses. Do not add proprietary Windows fonts, icons, wallpapers, DLLs, or codecs without redistribution rights. Ps-◇ is independent and is not affiliated with Microsoft. "Windows-11-inspired" describes layout only.

## Included Plutana Minecraft application

Ps-◇ includes **Plutana Minecraft 1.16.5** as a Start-menu application. The ISO build downloads the standalone JAR and matching JSON from the `Plutana-eng-hash/1.16.5-Cli` release, verifies both, bundles an Eclipse Temurin Java 8 runtime, and compiles the repository's Go launcher engine for Linux. The Windows Forms EXE is not used on Linux.

Launch **Plutana Minecraft 1.16.5** from the Start menu or run `plutana`. The first launch asks for an offline player name and downloads the required game libraries/assets; later launches reuse the local cache. Game files, libraries, assets, worlds and settings are stored in `~/.local/share/plutana/.minecraft`. The installed client files live under `/opt/plutana/versions/Plutana-1.16.5`.

The launcher defaults to a 2 GiB Java heap to reduce memory pressure on low-end PCs. Set `PLUTANA_MEMORY=3` before launching to allocate 3 GiB. Minecraft performance still depends heavily on the PC's CPU, GPU, RAM and drivers.
