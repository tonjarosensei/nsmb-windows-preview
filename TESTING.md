# Windows x64 verification
Record the tested source commit, Windows version, exact cartridge revision and result for each checkpoint. Keep local ROMs, extracted code, builds, and full logs out of the repository.

| Checkpoint | Pass condition |
| --- | --- |
| ROM preflight | Exact A2DE revision 0 passes; directory or wrong revision fails. |
| Code generation | ARM9, ARM7 and configured overlay banks generate from the stock dump. |
| Build | Windows x64 executable links from local source. |
| Boot | Executable reaches the title screen with the stock dump and no separate emulator. |
| Gameplay | Start a new file, enter World 1-1, and verify movement, jump, graphics and sound. |
| Save | Trigger an in-game save, exit, relaunch, and reload that save. |
| Repeatability | Repeat documented setup and build on another Windows x64 machine. |

Record headless runner output and visually observed gameplay as separate results. A process that opens a window, or reports a rendered frame, is not by itself a successful boot.

## Compare with the upstream Windows preview
Use the same stock ROM, PC, controller, resolution, screen layout, and test route. Run both builds with separate save directories.

- Setup: count manual steps, document what a new user must download, and test from a folder with spaces.
- Fidelity: compare the title screen, both displays, touch input, stage music and sound effects, and at least one transition between the map and a stage.
- Playability: complete World 1-1, record any dropped input or visible stutter, and check that speed and physics are unchanged.
- Saves: verify that a save made through normal gameplay reloads after a full restart and does not touch any existing saves.
- Performance: compare frame-time consistency and audio dropouts on identical settings; report the tested PC and configuration, not an absolute speed claim.

Ship as a beta only after the standalone build, launch, gameplay and save/reload steps pass. Keep attribution and note any differences from upstream. A separate fresh-PC run is the next check before a broader release.
