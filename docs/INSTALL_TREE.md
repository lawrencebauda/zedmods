# ZED_BankHeist: what must be installed (GTA VI single-player, VISE)

In this repo everything below that is marked `[repo]` sits in `INSTALL_DEVELOPMENT/` (`INSTALL_DEVELOPMENT/scripts` -> `VODKA\scripts`, `INSTALL_DEVELOPMENT/plugins` -> `VODKA\plugins`): drag its contents onto the VISE folder.

Game root as in `vise.log`: `C:\GAMES\Grand Theft Auto VI\VODKA\`. Legend: `[repo]` ships in this repository,
`[VISE]` comes with VISE (https://github.com/letilav0/VISE, 1.2.0+ needed for our police units),
`[build]` you must build/produce, `[opt]` optional.

```
VODKA\                                   (VISE root)
├── vise.ini                              [VISE]
├── ViceHook.dll                          [VISE]  compatibility bridge
├── plugins\                              ASI plugins
│   ├── vise-luau.asi                     [VISE]  REQUIRED: runs every .luau script
│   ├── vise-menu.asi, vise-textures.asi, vise-vfs.asi, vise-mnk.asi   [VISE]
│   ├── ZED_Bank.asi                     [repo] [opt] keeps a cut vault alarm silent (built from plugin-src/ZED_Bank)
│   └── ZED_BigBank.asi                  [repo] [opt] map card, bigger bag, closed message, whole stacks
│                                                 (idle until the Luau event bridge is ported)
└── scripts\
    ├── ZED_DLC.luau                      [repo]  REQUIRED main script (loads everything below)
    ├── lib\
    │   ├── ZED_Core\                    [repo]  REQUIRED our own folder: every file of the mod except the main script
    │   │   ├── ZED_Core.luau                    [repo]  REQUIRED mother file: settings, natives, log, helpers (every file requires it)
    │   │   ├── ZED_Input.luau                   [repo]  REQUIRED keyboard and controller
    │   │   ├── ZED_Sound.luau                   [repo]  REQUIRED every sound of the bank robberies
    │   │   ├── ZED_Hud.luau                     [repo]  REQUIRED everything drawn on the screen, its words and layout
    │   │   ├── ZED_NPC.luau                     [repo]  REQUIRED customers, tellers, staff, guards, witnesses
    │   │   ├── ZED_Shop.luau                    [repo]  REQUIRED Yasmani: kit, charges, paying, phone text
    │   │   ├── ZED_BubbleFont.luau              [repo]  REQUIRED the letters of his speech bubble (made by dev/make_bubble_font.py)
    │   │   ├── ZED_Animation.luau               [repo]  REQUIRED walking to where an animation starts, props that turn smoothly in a hand, for every file of the mod
    │   │   ├── ZED_Props.luau                   [repo]  REQUIRED every object of the mod: made, moved, deleted only here
    │   │   ├── ZED_Pickup.luau                  [repo]  REQUIRED she walks to Yasmani's counter and takes the drill
    │   │   ├── ZED_Vaults.luau                  [repo]  REQUIRED the eight banks, their borders and vault doors
    │   │   ├── ZED_BankState.luau               [repo]  REQUIRED robbed banks, cooldown, heat, getaway, loaded saves
    │   │   ├── ZED_Drilling.luau                [repo]  REQUIRED the drill on the vault door, the ring mini-game
    │   │   ├── ZED_Menu.luau                    [repo]  REQUIRED pages in the VISE menu, changing keys, moving borders
    │   │   ├── ZED_Settings.luau                [repo]  REQUIRED single settings file (every switch)
    │   │   ├── ZED_Alarms.luau                  [repo]  fallback config
    │   │   ├── ZED_Drills.luau                  [repo]  fallback config
    │   │   ├── ZED_CopDeployments.luau          [repo]  fallback config (police)
    │   │   ├── ZED_RuntimeAlarms.luau           [repo]
    │   │   ├── ZED_RuntimeDrills.luau           [repo]
    │   │   ├── ZED_DeathSquad.luau              [repo]  REQUIRED our own units: officers, cruisers, helicopter
    │   │   ├── ZED_DoorList.luau                [repo]  REQUIRED the list of all doors of the big bank
    │   │   ├── ZED_Debug.luau                   [repo]  MAY BE DELETED every ESP, debug menu, testing times (not in INSTALL_RELEASES)
    │   │   ├── ZED_Logs.luau                    [repo]  MAY BE DELETED writes to vise.log (not in INSTALL_RELEASES)
    │   │   ├── ZED_Notice.luau                  [repo]  REQUIRED every notice, words and fonts
    │   │   ├── ZED_RuntimeMapPlacements.luau    [repo]
    │   │   ├── ZED_MenuAudio / MenuControls / MenuDebug / MenuInventory / MenuMission.luau  [repo]  REQUIRED, the menu pages
    │   │   ├── ZED_Prompts.luau                 [repo]  REQUIRED the words of every prompt
    │   │   ├── ZED_CustomPrompt.luau            [repo]  REQUIRED how a prompt is shown (look, faded prompt, keys)
    │   │   ├── ZED_Focus.luau                   [repo]  REQUIRED the bank cards in the game's Focus view (glow, rings; picture ZED_Images/card_ring.png)
    │   │   ├── ZED_BigAdapter.luau              [repo]  Big One (Sinfrontera) loader
    │   │   ├── ZED_BigHeist.luau                [repo]  Big One: loads its parts; lift, vault music, map marker
    │   │   ├── ZED_BigData / BigLoot / BigCards / BigPuzzles / BigDoors / BigRooms / BigBreach.luau  [repo]  REQUIRED, the parts
    │   │   ├── ZED_BigWords.luau                [repo]  Big One texts
    │   ├── ui_kit.luau, ui_kit_atlas.png, prompt_helpers.luau, npc_director.luau, ...   [VISE] REQUIRED libs
    ├── ZED_Images\                       [repo]  REQUIRED (the HUD silently degrades without them)
    │   ├── ring_fill.png, ring_zone.png  circular countdown / zone ring
    │   ├── drill.png, badges.png, bounty.png         drill + status badges
    │   ├── yasmani_drill.png, bubble_font.png + its LICENSE.txt     Yasmani's message
    │   └── heli_spin.png, arrow_spin.png helicopter / arrow indicators
    ├── ZED_Sounds\                       [repo]
    │   ├── security_alarm.wav, bank_zone.wav, timer.wav, success.wav, typing.wav, ERROR.wav
    │   ├── HACKING.wav, HACKING_MOVEMENT.wav, HACKING_CANCELED.wav     the code puzzle of the big bank
    │   ├── drill_run.wav, drill_strain.wav, drill_jam.wav
    │   └── vault_song.wav, vault_song_2..4.wav     [opt] your own Big One vault music (not in the repo)
    └── .data\ZED_DLC.json                created by the game: saved state (and what ZED_Bank reads)

(game archive)  cards\bhm-cards.bin + vicerpf.exe   [repo] [opt] custom keycard models for the Big One;
                without them the game's own keycards are used.
```

Not needed to run: `BANK HEIST MOD (ORIGINAL)/` (reference only), `plugin-src/` (plugin sources), `plugin-src/` build script, `STABLE - BEFORE MERGE - ORIGINAL DESIGN.zip` (backup), `vise.log`
(written by the game), `AI_MODDING_CONTEXT.md`, `INSTALL_TREE.md`, `ZED_Bank_BIG_ONE_SETUP.txt`.

Also required outside the folders: GTA VI **1.0.2.1** and a VISE build that loads `.asi` plugins and Luau scripts.
Kerosene (https://github.com/ACDevkit/Kerosene) is NOT required; it is only a reference database.
