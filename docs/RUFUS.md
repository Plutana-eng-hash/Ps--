# Ps-◇ USB creation and installation

## Create a live USB with Rufus

1. Download `ps-geo-amd64.iso` from the GitHub Actions artifact or a tagged GitHub Release.
2. Verify the image with the supplied `SHA256SUMS` file.
3. Insert a USB drive (16 GiB or larger recommended). Back up its contents first.
4. Open Rufus, select the correct USB device and choose the Ps-◇ ISO.
5. Start writing. If Rufus asks for a write mode, choose **DD Image mode**. Debian hybrid live images are intended to be written as raw images; DD mode preserves the boot layout.
6. Reboot and select the USB device in the firmware boot menu. Secure Boot is not currently signed or validated; disable it if firmware blocks booting.

**Warning:** writing the image erases the selected USB drive. Double-check the selected device before confirming.

## Live mode

Choose the normal Ps-◇ live boot entry. The operating system runs from the USB using a compressed, read-only SquashFS image with a temporary writable overlay. The computer's internal disks are not modified just by booting the live environment. Do not open the installer unless you intend to install.

Live mode is useful for checking display, Wi-Fi, audio, peripherals and general compatibility before installation. Changes are normally discarded at shutdown.

## Optional USB persistence

Persistence is not enabled automatically by the ISO. A persistence-capable USB needs a writable partition or file labelled/configured for Debian Live persistence and a matching `persistence.conf`. Rufus persistence controls are not guaranteed to apply to every custom hybrid ISO. The repository's persistence documentation must be followed and the result tested separately before relying on it.

## Install to an internal SSD/HDD

1. Boot the live USB and confirm the desktop and network work.
2. Back up all important data on the target computer.
3. Open **Install Ps-◇ to Disk** from the application launcher or desktop.
4. Follow Calamares. Read the disk/partition summary carefully before confirming any erase or format operation.
5. For a typical UEFI/GPT installation, use a FAT32 EFI System Partition (about 512 MiB, mounted at `/boot/efi`) and an ext4 root partition (at least 30 GiB). Swap and a separate `/home` are optional.
6. When installation finishes, shut down, remove the USB and boot from the installed drive.

Calamares and Debian's Calamares settings package are included. A successful ISO build does not prove the full installation works on every machine; the project still requires VM and physical-hardware installation testing before calling a release production-ready.

## Linux raw-write alternative

Identify the USB device first. This destroys all data on the selected device.

```bash
lsblk -o NAME,SIZE,MODEL,TRAN,MOUNTPOINTS
sudo dd if=ps-geo-amd64.iso of=/dev/sdX bs=4M status=progress conv=fsync
sync
```

Replace `/dev/sdX` with the whole USB device, never a partition such as `/dev/sdX1`. Device names differ; verify twice.

## Important

- The ISO targets x86_64/amd64 PCs. It is not an ARM image.
- UEFI and legacy BIOS boot are intended; verify both on the target hardware.
- Secure Boot is not currently signed/validated.
- Do not write the ISO directly to an internal HDD/SSD as a substitute for installation. Use Calamares.
