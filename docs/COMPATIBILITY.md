# Windows application compatibility

Status is a test target, not a guarantee. Validate each exact application version, installer, GPU and Wine build.

| Application/game | Method | Status | Notes |
|---|---|---|---|
| Small Win32 utilities | Wine | Partial | Many work; API edge cases remain |
| Common Win32 installers | Wine + Winetricks | Partial | Dependencies and installer behavior vary |
| 32-bit legacy applications | Wine i386 multiarch | Partial | Requires compatible WoW64 setup and dependencies |
| Microsoft Office desktop | Wine / VM | Partial / VM preferred | Version-dependent; modern Microsoft 365 support is limited |
| .NET desktop apps | Wine + Mono/.NET where appropriate | Partial | Framework and WPF/WinUI dependencies vary |
| DirectX 8/9/10/11 games | Wine + DXVK | Partial | Requires compatible 32/64-bit Vulkan driver |
| DirectX 12 games | Wine + VKD3D | Partial | GPU/driver and title dependent; VKD3D-Proton is not bundled |
| Steam Windows games | Steam + Proton | Partial | Proton is managed by Steam; per-title status varies |
| Bottles/Heroic/Lutris | Optional Flatpak | Installable | Flathub remote is configured when reachable during build |
| EAC-protected multiplayer games | Wine/Proton | Unsupported unless publisher enables it | Publisher/server configuration controls support |
| BattlEye-protected multiplayer games | Wine/Proton | Unsupported unless publisher enables it | Publisher/server configuration controls support |
| Fortnite | Wine/Proton | Unsupported | EAC integration does not provide supported Linux compatibility |
| Windows kernel drivers | Wine | Unsupported | Wine cannot load Windows kernel drivers |
| Microsoft Store/UWP apps | Wine | Unsupported / limited | Windows runtime and Store dependencies |
| Programs requiring Windows services | VM | Partial | A licensed Windows installation is required |

## Compatibility stack and practical guidance

- Keep Wine sourced from Debian's signed repositories by default. Debian warns that third-party Wine binaries increase supply-chain risk; do not silently add an external package repository to the ISO.
- The image enables i386 multiarch in a chroot hook and installs 32-bit Wine, Vulkan/Mesa, DXVK and VKD3D runtime libraries alongside the amd64 packages. This broadens 32-bit application support but does not guarantee all Win32 software will run.
- Wine 11.0 upstream completed the new WoW64 architecture, improving 32-bit Windows application support from a 64-bit prefix. The version actually installed by this image is controlled by Debian 13's package archive; check wine --version on the built ISO rather than assuming Wine 11 is installed.
- DXVK translates Direct3D 8/9/10/11 to Vulkan. Debian's VKD3D libraries provide Direct3D 12 translation components. VKD3D-Proton is a separate project and is not bundled by this build.
- Steam is installed from Debian's contrib archive; Steam downloads its own client/runtime and game files after first launch. Proton versions are managed through Steam.
- Discover includes the Flatpak backend. The build hook registers the official Flathub remote when the build network permits it; Bottles, Heroic and Lutris can then be installed as optional apps.
- Both 32-bit and 64-bit Vulkan/Mesa packages are installed for compatible GPUs. DXVK/VKD3D require working Vulkan drivers and do not guarantee game compatibility.
- Use separate Wine prefixes for unrelated applications. Treat unknown Windows installers as untrusted software and run them as a normal user, not with sudo.

A Windows VM can run software that Wine cannot, but a useful gaming VM needs hardware virtualization, a compatible IOMMU, a dedicated passthrough GPU and substantial RAM. That conflicts with the lightweight target and is not a Fortnite promise.

## Hardware diagnostics

The ISO includes the native C++ ps-hardware-check utility, also available from the System menu as **Hardware & Compatibility Report**. It reads kernel and sysfs information to report CPU, memory, firmware mode, graphics devices, network interfaces, Vulkan detection and Wine availability. It is read-only and does not install drivers or change system settings. For deeper diagnosis, collect lspci -nnk, lsusb, and journalctl -b -p warning alongside its output.
