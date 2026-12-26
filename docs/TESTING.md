# Release verification checklist

A GitHub Actions green build means the image was created and passed structural checks. It does not certify every PC or prove that the installer works. Do not label a release stable until the manual tests below pass.

## Automated build gates

- [ ] ISO exists and SHA256 verification succeeds.
- [ ] ISO is recognized as an ISO 9660 hybrid image.
- [ ] El Torito report contains BIOS and EFI boot entries.
- [ ] Required live boot files and SquashFS filesystem are present.
- [ ] Build logs are retained with the artifact.

## Live-session tests

- [ ] QEMU legacy BIOS boots to the live desktop.
- [ ] QEMU UEFI boots to the live desktop (OVMF).
- [ ] Live session reaches KDE Plasma without a login loop.
- [ ] NetworkManager starts; wired networking works in QEMU.
- [ ] Wi-Fi works on at least one physical Intel/Realtek adapter.
- [ ] Firefox ESR launches and reaches a HTTPS page.
- [ ] Ps-◇ dark color scheme is active; text remains readable.
- [ ] Audio output works through PipeWire.
- [ ] Hardware report launches and does not require root.

## EXE compatibility tests

- [ ] Wine reports its version and creates a clean prefix.
- [ ] A known small 64-bit Windows application launches.
- [ ] A known 32-bit Windows application launches on supported WoW64 configuration.
- [ ] Winetricks installs a permitted runtime into a disposable prefix.
- [ ] DXVK is detected when a supported Vulkan driver is available.
- [ ] Record exact app version, Wine version, GPU and result; never claim universal compatibility.

## Installer tests

- [ ] Calamares opens from the Ps-◇ installer launcher.
- [ ] Calamares detects target disk and correct EFI state.
- [ ] Installation is tested on a disposable UEFI VM disk.
- [ ] Installation is tested on a disposable BIOS VM disk.
- [ ] Installed system boots from disk in both tested firmware modes.
- [ ] Installed system has networking, Firefox, theme and Wine.
- [ ] Installer failure leaves the original test disk recoverable.

## USB and hardware tests

- [ ] Rufus DD-mode USB boots on a physical UEFI PC.
- [ ] Legacy BIOS USB boot is tested on physical hardware where available.
- [ ] Wi-Fi, audio, suspend/resume and graphics are checked on representative hardware.
- [ ] USB persistence is tested separately if advertised.
- [ ] Secure Boot remains explicitly unsupported until signed boot artifacts are tested.

GitHub-hosted runners do not guarantee nested virtualization/KVM. CI performs build and structural validation; BIOS/UEFI boot and disk-install tests require software-emulated smoke tests with sufficient runtime or a dedicated self-hosted QEMU/KVM runner. Do not infer successful boot/install from a successful ISO build.
