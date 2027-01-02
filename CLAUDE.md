# ZED MOD - BANK HEIST Enhanced (ZED_BankHeist)

Single-player mod for **Grand Theft Auto VI**, written in Luau for the script extender [VISE](https://github.com/letilav0/VISE). Not GTA V, not GTA Online, not FiveM: never use their natives or habits.

Read before changing code: [AI_MODDING_CONTEXT.md](AI_MODDING_CONTEXT.md) (every rule and why), [docs/LUAU_FILES.md](docs/LUAU_FILES.md) (every file). This file is the short version. Update it when something here stops being true.

## Architecture and dependencies

| Where | What |
| :--- | :--- |
| `DEVELOPMENT/` | The full mod with logs and debug tools. **The only folder to edit** |
| `INSTALL_RELEASES/` | The player version, made from `DEVELOPMENT/` by a script: no logs, no debug code, no comments. Only its `README.md` (player guide) is written by hand |
| `dev/` | Build tools, plugin sources, installer. **Not in the repo** (gitignored), the owner keeps them as `dev_tools_build*.zip`. Ask for the newest if it is missing |
| `ZED_MOD_Setup.exe` | The installer for players |
| `docs/media/` | Banner, clip and pictures of `README.md`, the release README and the release text |
| `reference/` | The original Bank Heist Mod by SIEMIPIER, only to compare. Never load or ship it |
| `vise.log`, `launcher.log`, `crashes.log`, `last_crash.log`, `installed.txt` | Uploaded from the owner's PC each time the game closes. First place to look for a bug |

- `scripts/ZED_DLC.luau` is the script VISE starts; everything else is in `scripts/lib/ZED_Core/`.
- `ZED_Core` = settings (`CFG`), natives (`N`, `nat`), shared state (`SLOW`, `S`). One topic = one file: `ZED_NPC` people and Renzu, `ZED_Shop` kit and charges, `ZED_DeathSquad` + `ZED_SquadMoves` police, `ZED_Big*` the big bank, `ZED_Props` every object, `ZED_Hud` the screen, `ZED_Notice` and `ZED_Prompts` all texts, `ZED_Settings` every setting.
- `ZED_Debug` and `ZED_Logs` may be missing: the mod has to play exactly the same without them.
- Plugins (C++, MinGW): `ZED_DLC.asi` (bank alarm, loot bag, reads how full the game's list of script things is), `ZED_Update.asi` (asks GitHub for the newest release). They talk to the scripts through `vise.events`, names `ZED_DLC_*`, `ZED_Update_*`.
- Progress is saved by VISE in `scripts/.data/ZED_DLC.json`. Renaming the main script would lose it.
- Needs: the game, VISE and its own libraries (`ui_kit`, `npc_director`, `prompt_helpers`, `menu_bridge`). Kerosene is only a reference for names and hashes.

## Implementation decisions

- **Use what the game does itself** (animations, prompts, notices, AI, map icons) before building our own.
- Every new feature gets a setting with a comment in `ZED_Settings.luau` and a row in `README.md`.
- Change only what was asked. Two parts are protected and finished: the drilling animation at the small banks, and our police. `dev/check_protected.py` guards them.
- A log line stands on one line, `if LOGS then log_("...") end`, and calls nothing in the game: read the value into a local before it. No other variable may be called `LOGS` or `RELEASE`, or have `perf` in its name: the release script removes those.
- **The name is "ZED MOD - BANK HEIST Enhanced"** everywhere people read it (rule of the owner, 2027-01-02). `ZED_BankHeist`, `ZED_DLC`, `ZED_MOD.zip`, menu ids, the save and the uninstall key are internal: never rename them.
- Nothing is obfuscated. All sounds are mono.
- Chases must stay escapable.
- Renzu (not Yasmani) gives the drill, sells charges and writes the messages since .286 to .294. Setting names `yasmani_*` stayed, so older settings still work.
- Credit "Bank Heist Mod by SIEMIPIER" with its link in every public text (their license). Keep it.
- The repo is public: no names, e-mail addresses, tokens or private paths in files or commits.
- Finished builds go straight to `main`, both folders together. The owner publishes releases on GitHub.

## Known bugs and open points

State of build .317 (2027-01-02). "Confirmed" = seen in the game or in the owner's log.

- **Crash in the big vault** (`0x80000003` at `+0xCB5A5B`): the game's list of 400 script things was full. Since .307 the plugin reads the free places and money tables and police wait (`Props.room`, `mod_room_keep`). Four full vault runs without a crash so far (.307, .309, .311, .314).
- **Single bundles instead of whole piles, no bag:** seen in .306, whole piles and bags again in the .307 run. The cause (the full list) is likely, not proven. Whether the pick-up animation plays is not confirmed.
- **Jason placing the breaching charge:** confirmed in the log of .314.
- **New in .308, tested only in simulation:** only the breaching charge opens the big vault (`SLOW.bang_seal`; the game itself does not lock that door), officers go straight down once it is open (`deep_inside`), its red zone reaches 2 miles when the alarm box was not cut (`Z.red`, .309; `Z.r` stays the scene where units park and start), its helicopter comes back sooner each time (`Squad.heli_again`).
- **"Unidentified aircraft" on the police radio:** the game does not take our helicopter for a police one (two fixes failed). Since .308 the police radio is silent while it flies (`Squad.radio_hush`), not confirmed in the game.
- **After her death** the red zone and our units stayed (.309). Since .310 `SLOW.fell_tick` clears them, confirmed in the log of .314. Since .315 it also ends a countdown, the drill and the puzzles, tested only in simulation.
- **Stars in the two-mile zone** (.311): `SLOW.big_stars` gives them back anywhere in it if the game takes them away, except after death or arrest. Tested only in simulation.
- Our helicopter sank below the ground (-366 m) on patrol after a chase (log of .309): why the pilot did not hold it up is not known. Since .311 the mod pushes it up below 60 % of its patrol height, tested only in simulation. The log says "it sank to" when it happens.
- **Big bank closed again after reopening** (log of .311): a stale `SLOW.BANG.blown` counted as a new robbery when she drove past. Fixed in .312 (`cards.reshut`). Open with its people and C4 at the garage gate: confirmed in the log of .314. The closure (`zed_big_robbed`) is kept by VISE, not by the game's save: another save made within those 3 days still finds it closed. Closures without `v = 2` (builds up to .313) are ignored since .314. Closed = no people, and the entrances only unlock when the game says she is indoors.
- **Sounds of the screen** follow the camera since .312 (`HERE` in `ZED_Sound.luau`), not heard in the game yet.
- **Renzu's car radio** is one file per starting place since .313 (twelve pieces before, heard stumbling at the joins), not heard in the game yet.
- **RENZU instead of DJ at right click** (.305): the game accepts the title, not confirmed on the screen.
- A **newer** save loaded in the middle of a chase: that bank's red zone goes on until its time is over (an older one clears it).
- After a crash while the vault money is placed, that PC keeps a lower limit of bundles (`vm_cap` in the save, 200 for the owner), although .307 no longer needs it.
- The first sound of a session costs one frame of 20 to 30 ms.
- `jason_can_drill` is untested: the drill clips are made for Lucia.
- `ZED_MOD_Setup.exe` (top of the repo) is build .316, the one of release 1.2. Update it only when the owner says so.
- Release 1.2 (build .316) is public since 2027-01-02. `THIS_RELEASE` is 1.3 now. Its menu page and its entry in Windows still say "ZED MOD ‑ Enhanced".

## Build and verification

All need `dev/`. Linux, Python 3; the first run downloads Luau and VISE's library.

```bash
python3 -B dev/make_release.py            # makes INSTALL_RELEASES, checks the rules, counts load steps, adds the build to CHANGELOG_BUILDS.md
python3 -B dev/check_protected.py         # has to say "10 unchanged"
bash dev/plugin-src/build.sh              # the plugins, before make_release.py (needs g++-mingw-w64-x86-64)
python3 -B dev/make_file_table.py         # docs/LUAU_FILES.md, after adding or renaming a file
python3 -B dev/installer/build.py out.exe # the installer (needs nsis, Pillow)
```

For every build:
1. Raise the number in the `BUILD` line of `DEVELOPMENT/scripts/ZED_DLC.luau`; its text becomes the line in `CHANGELOG_BUILDS.md`.
2. Run `make_release.py` and `check_protected.py`, and test both folders.
3. Update the build numbers in both READMEs, and `CHANGELOG.md` for what players notice.
4. Say honestly what was tested in simulation and what was seen in the game.

Do not touch the build number and SHA-256 next to `ZED_MOD.zip` in the READMEs: they belong to the published file. Releases: see "Making a release" in `README.md`. The tag has to be `RELEASE_` + `THIS_RELEASE` of `ZED_Notice.luau`, or the update notice is wrong.

## Compatibility requirements

- Game build **1.0.2.1** only: `ZED_DLC.asi` checks it and does nothing on any other. VISE **1.2.0 or newer**.
- VISE limits: 120,000 steps while loading and per tick, **8** `vise.on_tick` (all used: take `Core.each_frame`), **64** modules (all used in `DEVELOPMENT`: no new file), 16 MB memory, 256 KB and 200 locals per file, 16 log lines per tick.
- No `os`, `io`, `debug`, `coroutine` or `utf8` in scripts.
- The game has 400 places for objects, people and cars made by all mods and missions together. Full = crash.
- These crash the game: `IS_PED_IN_WRITHE` or `GET_PED_BONE_COORDS` on other people, `VISE::_POOL_SNAPSHOT` with 2.
- Check every native and signature against VISE and the game. Mark what is not verified; never guess.
- Not together with the original Bank Heist Mod or others that change the same banks.
- Saves of older versions keep working. Updating from release 1.0 means deleting `ZED_Bank.asi` and `ZED_BigBank.asi`.
