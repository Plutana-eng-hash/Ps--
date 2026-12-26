# Ps-◇ Windows EXE compatibility

Ps-◇ uses Wine as its Windows user-space compatibility layer. It does not contain a Windows kernel and does not promise that every EXE will work.

## Launching programs

Use **Ps-◇ Compatibility Center** from the application menu, or run:

```bash
ps-run-exe "$HOME/Downloads/setup.exe"
```

The launcher creates an isolated 64-bit WoW64 Wine prefix per executable under `~/.local/share/ps-geo/wine-prefixes/`. This keeps registries and installed dependencies separate. Prefixes can consume significant disk space. Back up data before removing one.

## Included compatibility tools

- Wine / WoW64: runs supported 32-bit and 64-bit Windows user-space programs. Actual support depends on the installed Debian Wine build and application.
- Winetricks: installs selected redistributable runtimes and common DLL overrides into a chosen prefix.
- DXVK: translates Direct3D 9/10/11 to Vulkan. Install into a prefix from Compatibility Center when the Debian package and Vulkan driver are available.
- VKD3D: provides Direct3D 12 translation where supported. Winetricks' `vkd3d` verb installs the Wine vkd3d implementation; VKD3D-Proton is a separate upstream project and is not silently bundled.
- Vulkan tools, Mesa Vulkan drivers, GameMode and MangoHud: diagnostics and optional performance tooling.

## Important limitations

- A 32-bit or 64-bit EXE is not guaranteed to run just because Wine can parse it.
- Microsoft Store/UWP applications, Windows kernel drivers, software requiring unsupported Windows services, and many DRM/anti-cheat systems are unsupported.
- EAC/BattlEye multiplayer compatibility depends on explicit publisher enablement. Fortnite is not supported.
- DirectX 12, Vulkan and DXVK performance depends on the installed GPU driver and hardware.
- ARM Windows binaries are not the target; this image is currently amd64 only.
- A Windows virtual machine is a separate solution requiring a licensed Windows installation and significantly more RAM/storage; GPU passthrough needs compatible hardware.

## Security

Run Windows software as a normal user, never with `sudo wine`. Treat downloaded EXEs as untrusted. Use separate prefixes for unknown programs, scan files before launching, and do not disable system protections to make an installer work. Wine prefixes are not a security sandbox; use a disposable VM for genuinely untrusted software.

## Useful references

- [Wine 11.0 release notes](https://list.winehq.org/hyperkitty/list/wine-releases%40list.winehq.org/message/UL6L2GJ55VYUJ5KUMBZ3TZSXRFJ52QG6/)
- [Debian Wine guidance](https://wiki.debian.org/Wine)
- [DXVK](https://github.com/doitsujin/dxvk)
- [VKD3D-Proton](https://github.com/HansKristian-Work/vkd3d-proton)
- [Wine application database](https://appdb.winehq.org/)
