# Windows application compatibility

Status is a test target, not a guarantee. Validate each exact application version, installer, GPU and Wine build.

| Application/game | Method | Status | Notes |
|---|---|---|---|
| Small Win32 utilities | Wine | Partial | Many work; API edge cases remain |
| Common Win32 installers | Wine + Winetricks | Partial | Dependencies and installer behavior vary |
| Microsoft Office desktop | Wine / VM | Partial / VM preferred | Version-dependent; modern Microsoft 365 support is limited |
| .NET desktop apps | Wine + Mono/.NET where appropriate | Partial | Framework and WPF/WinUI dependencies vary |
| DirectX 9/10/11 games | Wine + DXVK | Partial | Requires compatible Vulkan driver |
| DirectX 12 games | Wine + VKD3D-Proton | Partial | GPU/driver and title dependent |
| Steam Windows games | Steam + Proton | Partial | Per-title ProtonDB/anti-cheat status varies |
| EAC-protected multiplayer games | Wine/Proton | Unsupported unless publisher enables it | Publisher/server configuration controls support |
| BattlEye-protected multiplayer games | Wine/Proton | Unsupported unless publisher enables it | Publisher/server configuration controls support |
| Fortnite | Wine/Proton | Unsupported | EAC integration does not provide supported Linux compatibility |
| Windows kernel drivers | Wine | Unsupported | Wine cannot load Windows kernel drivers |
| Microsoft Store/UWP apps | Wine | Unsupported / limited | Windows runtime and Store dependencies |
| Programs requiring Windows services | VM | Partial | A licensed Windows installation is required |

## Compatibility stack and practical guidance

- Keep Wine sourced from Debian's signed repositories by default. Debian warns that third-party Wine binaries increase supply-chain risk; do not silently add an external package repository to the ISO.
- Wine 11.0 upstream completed the new WoW64 architecture, improving 32-bit Windows application support from a 64-bit prefix. The version actually installed by this image is controlled by Debian 13's package archive; do not assume the upstream version is present without checking `wine --version` on the built ISO.
- DXVK translates Direct3D 9/10/11 to Vulkan. VKD3D-Proton targets Direct3D 12. Both require a working Vulkan-capable GPU driver, and neither guarantees compatibility for a specific title.
- Linux kernel 6.14 and newer include the NTSYNC driver used by newer Wine builds when available. Its presence is kernel- and configuration-dependent; it is not a replacement for application testing.
- Use separate Wine prefixes for unrelated applications. Treat unknown Windows installers as untrusted software and run them as a normal user, not with `sudo`.

A Windows VM can run software that Wine cannot, but a useful gaming VM needs hardware virtualization, a compatible IOMMU, a dedicated passthrough GPU and substantial RAM. That conflicts with the lightweight target and is not a Fortnite promise.

## Hardware diagnostics

The ISO includes the native C++ `ps-hardware-check` utility, also available from the System menu as **Hardware & Compatibility Report**. It reads kernel and sysfs information to report CPU, memory, firmware mode, graphics devices, network interfaces, Vulkan detection and Wine availability. It is read-only and does not install drivers or change system settings. For deeper diagnosis, collect `lspci -nnk`, `lsusb`, and `journalctl -b -p warning` alongside its output.
