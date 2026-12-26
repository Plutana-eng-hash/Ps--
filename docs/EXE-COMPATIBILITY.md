# Ps-◇ Windows EXE and game compatibility

Ps-◇ uses Wine as its Windows user-space compatibility layer. It does not contain a Windows kernel and does not promise that every EXE will work.

## Launching programs

Use **Ps-◇ Compatibility Center** from the application menu, or run:

```bash
ps-run-exe "$HOME/Downloads/setup.exe"
```

The launcher creates an isolated 64-bit WoW64 Wine prefix per executable under `~/.local/share/ps-geo/wine-prefixes/`. This keeps registries and installed dependencies separate. Prefixes can consume significant disk space. Back up data before removing one.

## Included compatibility and gaming stack

- Wine/Wine64 plus the i386 multiarch Wine runtime: broad 64-bit and 32-bit Windows user-space support.
- Winetricks, cabextract, 7-Zip and common fonts: runtime and installer helpers.
- DXVK (64-bit and 32-bit): Direct3D 8/9/10/11 translation to Vulkan.
- VKD3D libraries and compiler: Direct3D 12 translation components; this is not the same as VKD3D-Proton.
- Vulkan loader and Mesa Vulkan drivers for both amd64 and i386.
- Steam installer and Steam device rules, with 32-bit dependencies. Steam downloads its client/runtime and game files when first launched.
- GameMode and MangoHud for optional game performance controls and monitoring.
- KDE Discover with the Flatpak backend and the Flathub remote, where the remote registration succeeds. This gives access to optional applications such as Bottles, Heroic Games Launcher and Lutris without bundling their entire runtimes in the ISO.

## Prefix tips

- Keep one prefix per app/game; do not share prefixes unless the app specifically needs it.
- Use Compatibility Center/Winetricks to add only the runtime a program actually requires.
- For older 32-bit software, confirm that the i386 Wine and Vulkan libraries are installed.
- DXVK needs a working Vulkan driver. If Vulkan is unavailable, Wine may fall back to its OpenGL-based wined3d path.
- Use Steam's own Proton management for Steam games. Do not copy Proton files into random Wine prefixes.
- Back up important prefixes before changing Windows version settings or DLL overrides.

## Important limitations

- A 32-bit or 64-bit EXE is not guaranteed to run just because Wine can parse it.
- Microsoft Store/UWP applications, Windows kernel drivers, software requiring unsupported Windows services, and many DRM/anti-cheat systems are unsupported.
- EAC/BattlEye multiplayer compatibility depends on explicit publisher enablement. Fortnite is not supported.
- DirectX 12, Vulkan and DXVK performance depends on the installed GPU driver and hardware.
- ARM Windows binaries are not the target; this image is currently amd64 only.
- A Windows virtual machine is a separate solution requiring a licensed Windows installation and significantly more RAM/storage; GPU passthrough needs compatible hardware.

## Security

Run Windows software as a normal user, never with `sudo wine`. Treat downloaded EXEs as untrusted. Use separate prefixes for unknown programs, scan files before launching, and do not disable system protections to make an installer work. Wine prefixes are not a security sandbox; use a disposable VM for genuinely untrusted software.

## References

- [Wine 11.0 release notes](https://github.com/ValveSoftware/wine/blob/proton_11.0/ANNOUNCE.md)
- [Debian Wine guidance](https://wiki.debian.org/Wine)
- [DXVK](https://github.com/doitsujin/dxvk)
- [VKD3D-Proton](https://github.com/HansKristian-Work/vkd3d-proton)
- [Wine application database](https://appdb.winehq.org/)
