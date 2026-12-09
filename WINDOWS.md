# Local Windows x64 build (trial)

This standalone workflow uses your own unmodified New Super Mario Bros. DS USA/Australia revision 0 cartridge dump. The package here includes no ROM or compiled game. The individual build commands have compiled and linked on one Windows PC; the wrapper has not yet been rerun from an empty directory.

## Inputs

- The [pinned experimental upstream source ZIP](https://codeload.github.com/guimaraf/newm-ds-recomp/zip/d6199db8ff47dcb1889be00ca27c8b7dbd5ac2ed).
- [w64devkit x64 2.11.0](https://github.com/skeeto/w64devkit/releases/tag/v2.11.0), [Ninja](https://github.com/ninja-build/ninja/releases), and Python 3.12 with `ndspy==4.2.0`.
- [SDL3 3.4.20 MinGW development archive](https://github.com/libsdl-org/SDL/releases/tag/release-3.4.20), extracted to its x86_64-w64-mingw32 directory.
- The [toml++ 3.4.0 single header](https://raw.githubusercontent.com/marzer/tomlplusplus/v3.4.0/toml.hpp).
- Your own `.nds` file. Run [Test-MarioRom.ps1](Test-MarioRom.ps1) first. Do not copy it into the repository.

Run the trial builder with explicit paths, using a fresh work directory outside this repository. Where possible use a short path to avoid Windows tooling path-length limits. The script does not install dependencies or change execution policy.

```powershell
.\Build-StockNSMB.Trial.ps1 -RomPath '<your .nds>' -SourceZip '<source zip>' -WorkDirectory '<new local folder>' -CompilerBin '<w64devkit bin>' -NinjaExe '<ninja.exe>' -PythonExe '<python.exe>' -SdlRoot '<SDL MinGW x64 dir>' -TomlHeader '<toml.hpp>' -Jobs 4
```

The trial output is `game\NewSuperMarioBros.exe` with `SDL3.dll` and `game.toml`. Keep all generated code and binaries local. See [testing](TESTING.md) for what must pass before a public beta. No distribution or release is implied by a successful headless run.

## Run the local build
Copy `Play-StockNSMB.Trial.ps1` from this repository into the generated `game` folder next to the executable, SDL3 DLL and game configuration. Run the script from a PowerShell setup that can run local scripts, and select your stock ROM when prompted (or pass `-RomPath`). To test without writing a game save, pass `-NoSave`. Ordinary launches use the dedicated `game\userdata` folder. This is a local start script for one game, not a multi-game launcher.

Default keyboard mapping reported by the runtime: arrows (D-pad), Z (DS A), X (DS B), A (DS Y), S (DS X), Q/W (L/R), Enter (Start), Backspace (Select), Esc (exit). The bottom screen maps mouse clicks to DS touch. Not all mappings, controller input, and touch are verified yet.

Use this trial build locally only. DS wireless features are disabled in the start script; the upstream interactive debug listener is still localhost-only, and should be disabled by default before distributing a beta.
