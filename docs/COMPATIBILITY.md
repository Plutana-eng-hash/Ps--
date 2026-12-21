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

A Windows VM can run software that Wine cannot, but a useful gaming VM needs hardware virtualization, a compatible IOMMU, a dedicated passthrough GPU and substantial RAM. That conflicts with the lightweight target and is not a Fortnite promise.
