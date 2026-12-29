# ZED_BankHeist: what must be installed (GTA VI single-player, VISE)

In this repo everything below that is marked `[repo]` sits in `INSTALL/` (`INSTALL/scripts` -> `VODKA\scripts`, `INSTALL/plugins` -> `VODKA\plugins`): drag its contents onto the VISE folder.

Game root as in `vise.log`: `C:\GAMES\Grand Theft Auto VI\VODKA\`. Legend: `[repo]` ships in this repository,
`[VISE]` comes with VISE (https://github.com/letilav0/VISE, 0.9+ needed for `ui_kit` / `prompt_helpers`),
`[build]` you must build/produce, `[opt]` optional.

```
VODKA\                                   (VISE root)
├── vise.ini                              [VISE]
├── ViceHook.dll                          [VISE]  compatibility bridge
├── plugins\                              ASI plugins
│   ├── vise-luau.asi                     [VISE]  REQUIRED: runs every .luau script
│   ├── vise-menu.asi, vise-textures.asi, vise-vfs.asi, vise-mnk.asi   [VISE]
│   ├── ZED_Bank_alarm_guard.asi          [repo] [opt] keeps a cut vault alarm silent (built from plugin-src/ZED_Bank_alarm_guard)
│   └── ZED_Bank_big_heist.asi            [repo] [opt] map card, bigger bag, closed message, whole stacks
│                                                 (idle until the Luau event bridge is ported)
└── scripts\
    ├── ZED_Bank.luau                     [repo]  REQUIRED main script (loads everything below)
    ├── lib\
    │   ├── ZED_Bank_core.luau            [repo]  REQUIRED mother file: settings, natives, log, helpers (every file requires it)
    │   ├── ZED_Bank_input.luau           [repo]  REQUIRED keyboard and controller
    │   ├── ZED_Bank_sound.luau           [repo]  REQUIRED every sound of the bank robberies
    │   ├── ZED_Bank_hud.luau             [repo]  REQUIRED everything drawn on the screen, its words and layout
    │   ├── ZED_Bank_evacuation.luau      [repo]  REQUIRED customers and tellers leave, guards react
    │   ├── ZED_Bank_shop.luau            [repo]  REQUIRED Yasmani: kit, charges, paying, phone text
    │   ├── ZED_Bank_vaults.luau          [repo]  REQUIRED the eight banks, their borders and vault doors
    │   ├── ZED_Bank_bank_state.luau      [repo]  REQUIRED robbed banks, cooldown, heat, getaway, loaded saves
    │   ├── ZED_Bank_drilling.luau        [repo]  REQUIRED the drill on the vault door, the ring mini-game
    │   ├── ZED_Bank_menu.luau            [repo]  REQUIRED pages in the VISE menu, changing keys, moving borders
    │   ├── ZED_Bank_settings.luau        [repo]  REQUIRED single settings file (every switch)
    │   ├── ZED_Bank_alarms.luau          [repo]  fallback config
    │   ├── ZED_Bank_drills.luau          [repo]  fallback config
    │   ├── ZED_Bank_cop_deployments.luau [repo]  fallback config (police)
    │   ├── ZED_Bank_runtime_alarms.luau          [repo]
    │   ├── ZED_Bank_runtime_drills.luau          [repo]
    │   ├── ZED_Bank_runtime_cop_deployments.luau [repo]  cruisers, officers, helicopter, ESP
    │   ├── ZED_Bank_runtime_map_placements.luau  [repo]
    │   ├── ZED_Bank_menu_audio.luau / _controls / _debug / _inventory / _mission.luau  [repo]
    │   ├── ZED_Bank_custom_prompt.luau   [repo]  REQUIRED every prompt the mod shows (look, faded prompt, keys)
    │   ├── ZED_Bank_big_adapter.luau     [repo]  Big One (Sinfrontera) loader
    │   ├── ZED_Bank_big_heist.luau       [repo]  Big One: loads its nine parts; lift, vault music, map marker
    │   ├── ZED_Bank_big_data / _loot / _cards / _puzzles / _doors / _door_esp / _rooms / _people / _breach.luau  [repo]  REQUIRED, the parts
    │   ├── ZED_Bank_big_words.luau       [repo]  Big One texts
    │   ├── ui_kit.luau, ui_kit_atlas.png, prompt_helpers.luau, npc_director.luau, ...   [VISE] REQUIRED libs
    ├── ZED_Bank_images\                  [repo]  REQUIRED (the HUD silently degrades without them)
    │   ├── ring_fill.png, ring_zone.png  circular countdown / zone ring
    │   ├── drill.png, badges.png         drill + status badges
    │   ├── heli_spin.png, arrow_spin.png helicopter / arrow indicators
    │   └── heli.png, arrow.png
    ├── ZED_Bank_sounds\                  [repo]
    │   ├── security_alarm.wav, bank_zone.wav, timer.wav, success.wav
    │   ├── drill_start.wav, drill_run.wav, drill_strain.wav, drill_jam.wav
    │   └── vault_song.wav, vault_song_2..4.wav     [opt] your own Big One vault music (not in the repo)
    └── .data\ZED_Bank.json               created by the game: saved state (and what ZED_Bank_alarm_guard reads)

(game archive)  cards\bhm-cards.bin + vicerpf.exe   [repo] [opt] custom keycard models for the Big One;
                without them the game's own keycards are used.
```

Not needed to run: `BANK HEIST MOD (ORIGINAL)/` (reference only), `plugin-src/` (plugin sources), `plugin-src/` build script, `STABLE - BEFORE MERGE - ORIGINAL DESIGN.zip` (backup), `vise.log`
(written by the game), `AI_MODDING_CONTEXT.md`, `INSTALL_TREE.md`, `ZED_Bank_BIG_ONE_SETUP.txt`.

Also required outside the folders: GTA VI **1.0.2.1** and a VISE build that loads `.asi` plugins and Luau scripts.
Kerosene (https://github.com/ACDevkit/Kerosene) is NOT required; it is only a reference database.
