# Release verification checklist

Do not label a release stable until these tests pass on the actual ISO.

- [ ] ISO exists and SHA256 verification succeeds.
- [ ] QEMU legacy BIOS boots to the live desktop.
- [ ] QEMU UEFI boots to the live desktop (OVMF).
- [ ] Live user reaches KDE Plasma without a login loop.
- [ ] NetworkManager starts; wired networking works in QEMU.
- [ ] Wi-Fi works on at least one physical Intel/Realtek adapter.
- [ ] Firefox ESR launches and reaches a HTTPS page.
- [ ] Ps-◇ dark color scheme is active; text remains readable.
- [ ] Audio output works through PipeWire.
- [ ] Wine reports its version and creates a clean prefix.
- [ ] A known redistributable test EXE (for example, 7-Zip installer downloaded by tester) launches; record exact version and result.
- [ ] Calamares opens and detects target disk; installation is tested on a disposable VM disk.
- [ ] Installed system boots from disk in BIOS and UEFI modes.
- [ ] Installed system has working networking, Firefox, theme and Wine.
- [ ] USB persistence is tested separately if advertised.
- [ ] Secure Boot is explicitly marked unsupported until signed boot artifacts are tested.

CI runner limitations: GitHub-hosted runners do not guarantee nested virtualization/KVM. CI should build and inspect the ISO; QEMU boot tests may use software emulation for a limited smoke test, or run on a dedicated self-hosted runner. Do not infer successful installation from a successful ISO build.
