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

## Simple run on Android

You can test the **amd64 Ps-◇ ISO on an Android phone** with Termux and QEMU. This is an emulator-based test, not a native Android installation. Because most Android phones use ARM processors while this ISO is built for x86_64, QEMU must emulate the PC CPU in software; booting and using KDE can therefore be very slow and may heat the phone or drain its battery. Use this mainly to check whether the ISO boots and to collect diagnostic logs.

### 1. Download the ISO

1. Open the repository's **Actions** page: https://github.com/Plutana-eng-hash/Ps--/actions
2. Open the latest successful **Build Ps-◇ bootable ISO** run.
3. Under **Artifacts**, download **ps-geo-amd64-live-install-iso** and extract it.
4. Make sure the extracted ISO is named `ps-geo-amd64.iso` and is in your Android **Download** folder.

Only use an artifact from a successful run. If the run failed or has no artifact, the ISO is not ready yet.

### 2. Install the Android apps

- Install **Termux** from [F-Droid](https://f-droid.org/packages/com.termux/). Avoid the outdated Play Store build.
- Install a VNC viewer such as [bVNC](https://play.google.com/store/apps/details?id=com.iiordanov.freebVNC).

Open Termux and run:

~~~bash
pkg update -y
pkg upgrade -y
pkg install qemu-system-x86-64-headless qemu-utils -y
termux-setup-storage
~~~

When Android asks for file access, allow it. If Termux cannot find the QEMU package, update Termux from F-Droid and retry.

### 3. Prepare the ISO

Run these commands in Termux:

~~~bash
mkdir -p ~/ps-iso-test
cp ~/storage/downloads/ps-geo-amd64.iso ~/ps-iso-test/
cd ~/ps-iso-test
ls -lh ps-geo-amd64.iso
~~~

If the copy command says the file does not exist, check the exact ISO filename in your Download folder and adjust the command.

### 4. Start the virtual PC

In Termux, run:

~~~bash
cd ~/ps-iso-test
qemu-system-x86_64 \
  -machine q35 \
  -accel tcg,thread=multi \
  -cpu max \
  -m 3072 \
  -smp 2 \
  -cdrom ps-geo-amd64.iso \
  -boot order=d \
  -vga std \
  -nic user,model=virtio-net-pci \
  -vnc 127.0.0.1:1 \
  -serial file:serial.log \
  -D qemu.log \
  -d guest_errors,unimp \
  -no-reboot
~~~

Keep this Termux session open while the virtual PC is running. The VM's display is available only locally on the phone.

### 5. View the screen with bVNC

Create a new VNC connection in bVNC with:

- **Address / Host:** `127.0.0.1`
- **Port:** `5901`
- **Username / Password:** leave blank unless you configured one

Connect to see the QEMU screen. Select the live boot option in the Ps-◇ boot menu. Do not choose the installer unless you are deliberately testing installation to a virtual disk; this command boots the ISO without creating an installation disk.

### 6. Copy the diagnostic logs

After the test, return to Termux. The QEMU process can be stopped with **Ctrl+C** in the session running it. Then run:

~~~bash
cd ~/ps-iso-test
ls -lh qemu.log serial.log
cat qemu.log
cat serial.log
termux-clipboard-set < qemu.log
~~~

Paste the clipboard contents into the GitHub issue or ChatGPT conversation. You can also share `serial.log` if it contains output. The QEMU log records guest errors and unimplemented emulation operations; it is **not** a complete Linux boot log. The serial log may be empty unless the booted kernel writes to the serial console. For a serial boot trace, open the GRUB boot entry for editing and append `console=ttyS0,115200` to its Linux kernel command line before booting. A screenshot of the last visible boot screen is also useful if startup stops.

**Important:** This Android method is only for basic boot diagnostics. Slow graphics, low frame rates, or a timeout in QEMU do not by themselves prove the ISO is broken. Final compatibility still needs testing on an x86_64 PC or a properly configured x86_64 virtual machine.

## Plutana Minecraft

The ISO build includes Plutana Minecraft 1.16.5, its matching JAR/JSON and a Temurin Java 8 runtime. Launch it from the application menu or run plutana. Game files, libraries, assets, worlds and settings are stored in ~/.local/share/plutana/.minecraft.

## License and branding

Repository scripts/configuration are provided under the MIT License. Individual packages and assets retain their own licenses. Ps-◇ is independent and is not affiliated with Microsoft; Windows-inspired describes the desktop layout only.
