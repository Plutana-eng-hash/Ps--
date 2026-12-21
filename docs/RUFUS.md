# USB creation and HDD installation

## Rufus

1. Download the `ps-geo-amd64.iso` artifact and verify its SHA256 checksum.
2. Insert a USB drive (8 GiB minimum; 16 GiB recommended). Back up its contents.
3. Open Rufus, select the correct USB device and the Ps-◇ ISO.
4. Start the write. If asked between ISO and DD mode, prefer **DD mode** for the raw hybrid image. ISO mode extracts files and may change boot layout/behavior; use it only if DD mode is unavailable or fails.
5. Reboot and select the USB in the firmware boot menu. Disable Secure Boot unless signed boot support has been added and tested.

## Linux raw-write alternative

Identify the USB device first. This destroys all data on the selected device.

```bash
lsblk -o NAME,SIZE,MODEL,TRAN,MOUNTPOINTS
sudo dd if=ps-geo-amd64.iso of=/dev/sdX bs=4M status=progress conv=fsync
sync
```

Replace `/dev/sdX` with the whole USB device, never a partition such as `/dev/sdX1`. Device names differ; verify twice.

## Install to internal HDD/SSD

Boot the live USB, back up the target disk, and use the installer only after its Calamares configuration has passed release testing. For a clean UEFI/GPT install, use a 512 MiB FAT32 EFI System Partition mounted at `/boot/efi`, plus an ext4 root partition of at least 30 GiB. Swap can be a swapfile or partition; a separate /home is optional. Install GRUB to the target disk and confirm the firmware boot entry.

The live ISO is not itself a disk installer. Do not use `dd` to write the ISO onto an internal disk as a substitute for installation; that overwrites the disk and does not create a normal writable installed system.
