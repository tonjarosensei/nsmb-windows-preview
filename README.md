# New Super Mario Bros. DS for Windows | TJS
Standalone Windows x64 recompilation investigation led by Tonjaro (TJS), with AI assistance. **Early source-only developer preview.** This ships our Windows build and start scripts, not a game download or universal DS launcher. The target is the unmodified single-player game. Follow the [Windows build guide](WINDOWS.md) to build locally; you need your own supported cartridge dump.

## Status
- Local cartridge dump verified: USA/Australia revision 0, game code A2DE, 32 MiB, SHA-1 `A22713711B5CD58DFBAFC9688DADEA66C59888CE`.
- ARM7 and ARM9 code banks generated locally from the stock dump.
- A standalone Windows x64 executable linked locally. Headless boot passed, and the graphical runner reached the title screen and file selection with audio. Automated input entered World 1-1; local screenshots show Mario moving and collecting coins.
- Completing World 1-1, save/reload, physical controller input, and setup on another PC remain unverified.
- [Trial Windows build instructions](WINDOWS.md), [verification checklist](TESTING.md), and [tester feedback](https://github.com/tonjarosensei/nsmb-windows-preview/issues/new/choose).
- The executable uses the game-specific static recompilation and bundled DS runtime. It does not launch a separate emulator.

## Check your dump
From PowerShell in this repository, run:
```powershell
.\Test-MarioRom.ps1 -RomPath 'C:\path\to\your-copy.nds'
```
This reads the ROM locally; it does not install, build, launch, or upload anything.

## Upstream references
- [guimaraf/newm-ds-recomp](https://github.com/guimaraf/newm-ds-recomp/tree/d6199db8ff47dcb1889be00ca27c8b7dbd5ac2ed): experimental A2DE rev0 static recompilation; consult upstream before redistributing any of its source.
- [RetroPortingToolKit/ndsrecomp](https://github.com/RetroPortingToolKit/ndsrecomp): Nintendo DS recompiler/runtime.
- [NSMB-Decomp/nsmb](https://github.com/NSMB-Decomp/nsmb): matching-decompilation research and title metadata.

Do not commit ROMs, BIOS/firmware, saves, extracted assets, generated game code, or builds containing that code. New Super Mario Bros. belongs to Nintendo; this project is unofficial.
