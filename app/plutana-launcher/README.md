# Plutana on Ps-◇

The Plutana Minecraft 1.16.5 client from https://github.com/Plutana-eng-hash/1.16.5-Cli is installed as a native Ps-◇ application.

- Application: **Plutana Minecraft 1.16.5** in the Start menu.
- Version files: `/opt/plutana/versions/Plutana-1.16.5/` (matching JAR + JSON).
- Runtime: `/opt/plutana/runtime/` (Temurin Java 8).
- User game data, libraries, assets, worlds and settings: `~/.local/share/plutana/.minecraft/`.
- Offline player name is requested at launch. No Microsoft account is required.
- First launch downloads Minecraft libraries and assets; later launches reuse the cached files.
- Default heap is 2 GiB. Override with `PLUTANA_MEMORY=3` or a different integer in GiB.
- Launch log: `~/.local/share/plutana/plutana-launch.log`.

This is a Linux-native build of the repository's Go launch engine, not the Windows Forms EXE. The client itself is the standalone JAR from the upstream repository release.
