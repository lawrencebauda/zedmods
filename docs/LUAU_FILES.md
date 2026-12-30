# Every Luau file of the mod

Made by `dev/make_file_table.py` from the code; do not edit by hand.

- **Calls** = loads with `require` and calls directly. Names without `ZED_`; `ui_kit`, `prompt_helpers`, `menu_bridge` and `npc_director` belong to VISE.
- **Through Core.SLOW** = uses functions that those files put on the shared table.
- **Called by** = the files that `require` it. `Core` is left out under Calls and `all` stands for it: almost every file uses it.

All of them are in `scripts/lib/ZED_Core/`, only `ZED_Bank.luau` is in `scripts/`.

## The start

| File | What it does | Calls | Through Core.SLOW | Called by |
|---|---|---|---|---|
| `ZED_Bank` | The script VISE starts. Loads everything else and runs the main tick: countdown, red zones, alarm, stars, drilling, far-away sleep | BankState, BigAdapter, CustomPrompt, DeathSquad, Drilling, ESP, Evacuation, Hud, Input, Menu, Notice, RuntimeAlarms, RuntimeDrills, RuntimeMapPlacements, Shop, Sound, Vaults, Witness | - | VISE |

## Shared by all

| File | What it does | Calls | Through Core.SLOW | Called by |
|---|---|---|---|---|
| `ZED_Core` | Settings, natives, log and small helpers for every file; the shared table `Core.SLOW` | Alarms, CopDeployments, Drills, Settings | - | all |
| `ZED_Settings` | **The file to edit:** every switch and number, and the door list of the big bank | - | - | BigAdapter, Core |
| `ZED_Notice` | **Every notice:** words, fonts, seconds, the game's own look or ours | - | - | Bank, BankState, BigAdapter, BigBreach, BigCards, BigDoors, BigHeist, BigPeople, BigPuzzles, Drilling, ESP, Hud, Menu, MenuControls, MenuDebug, MenuInventory, Shop, Vaults |
| `ZED_ESP` | **Every debug help on the screen:** unit labels, doors, rooms, card finder, bank borders, flight path. Also the door list of the big bank | CustomPrompt, DeathSquad, Hud, Notice | Bank, BigData, BigDoors, BigLoot, BigPeople, BigRooms, Menu, RuntimeMapPlacements, Vaults | Bank, BigDoors, BigHeist, Menu, MenuDebug, RuntimeMapPlacements |
| `ZED_Animation` | Walking to a spot, blending into and out of animations, props in a hand, full hands | Input, Own | - | BankState, BigPeople, BigPuzzles, Pickup, Shop |
| `ZED_CustomPrompt` | Every prompt of the mod, also the greyed ones | Input, prompt_helpers | - | Bank, BankState, BigAdapter, BigDoors, ESP |
| `ZED_Input` | Keyboard and controller | - | - | Animation, Bank, BigAdapter, BigPuzzles, CustomPrompt, Drilling, Hud, Menu, Shop |
| `ZED_Sound` | Every sound of the bank robberies | - | - | Bank, BankState, Drilling, Hud, RuntimeAlarms |
| `ZED_Hud` | What is drawn on the screen: status, badges, drill rings, countdown, Yasmani's bubble, helicopter marker | BubbleFont, Input, Notice, Sound, ui_kit | Bank, BankState | Bank, BankState, BigAdapter, BigBreach, DeathSquad, Drilling, ESP, Menu, MenuControls, MenuInventory, RuntimeMapPlacements, Shop, Vaults |
| `ZED_BubbleFont` | The letters of Yasmani's speech bubble (made by `dev/make_bubble_font.py`) | - | - | Hud |
| `ZED_Own` | The list of what the mod made itself; only that is ever deleted | - | - | Animation, BigAdapter, Drilling, Shop |

## Police, people, alarm

| File | What it does | Calls | Through Core.SLOW | Called by |
|---|---|---|---|---|
| `ZED_DeathSquad` | **All of our own units:** officers, cruisers, helicopter, weapons, FF-50, replacements, map icons, pursuit, clean-up | Hud | BankState | Bank, BankState, BigAdapter, BigPeople, ESP, Evacuation, RuntimeMapPlacements |
| `ZED_RuntimeMapPlacements` | The red zones: making, blinking, ending them, the circle on the map | DeathSquad, ESP, Hud | Bank, BankState | Bank |
| `ZED_RuntimeAlarms` | Sets off the alarm of a small bank | Sound | Bank, BankState, Evacuation, RuntimeMapPlacements | Bank |
| `ZED_Evacuation` | Customers flee, tellers react, guards fight at the alarm | DeathSquad, npc_director | Vaults | Bank |
| `ZED_Witness` | Who may ring the bank's alarm while the countdown runs | - | BankState, Vaults | Bank |

## The eight small banks

| File | What it does | Calls | Through Core.SLOW | Called by |
|---|---|---|---|---|
| `ZED_Vaults` | Where vaults, PCs and borders are; opening and closing vault doors | Hud, Notice | - | Bank, Drilling |
| `ZED_Drilling` | The drill on the vault door and the mini-game with the rings | Hud, Input, Notice, Own, RuntimeDrills, Shop, Sound, Vaults | BankState | Bank |
| `ZED_RuntimeDrills` | The drill in her hands and the drilling animations | - | - | Bank, BigAdapter, Drilling, Pickup, Shop |
| `ZED_BankState` | Robbed banks, cooldown, getaway, the first robbery, loaded saves, pause in story missions | Animation, CustomPrompt, DeathSquad, Hud, Notice, Shop, Sound | Bank, RuntimeMapPlacements, Vaults | Bank |

## Yasmani's shop

| File | What it does | Calls | Through Core.SLOW | Called by |
|---|---|---|---|---|
| `ZED_Shop` | Kit, drill charges, paying, his messages, the drill on the counter | Animation, Hud, Input, Notice, Own, Pickup, RuntimeDrills | Menu | Bank, BankState, BigAdapter, Drilling, Menu, MenuInventory, MenuMission |
| `ZED_Pickup` | She walks to the counter and takes the drill (by sanjooo-wav) | Animation, RuntimeDrills | - | Shop |

## The big bank (Big One)

| File | What it does | Calls | Through Core.SLOW | Called by |
|---|---|---|---|---|
| `ZED_BigAdapter` | Connects the big bank with the rest: its settings, language, music keys, its tick | BigHeist, BigWords, CustomPrompt, DeathSquad, Hud, Input, Notice, Own, RuntimeDrills, Settings, Shop | BigBreach, BigCards, BigData, BigDoors, BigLoot, BigPeople, BigPuzzles, BigRooms | Bank |
| `ZED_BigHeist` | Loads the parts below; lift and vault music | BigBreach, BigCards, BigData, BigDoors, BigLoot, BigPeople, BigPuzzles, BigRooms, ESP, Notice | - | BigAdapter |
| `ZED_BigData` | Where everything is: doors, readers, cards, people, rooms | - | - | BigHeist |
| `ZED_BigDoors` | What the door list says: locked, card, kick, ram, alarm; using the PC and the camera rack | CustomPrompt, ESP, Notice | BigAdapter, BigCards, BigLoot, BigPeople, BigPuzzles, BigRooms, Own | BigHeist |
| `ZED_BigCards` | Keycards, card readers, the alarm box on the roof | Notice | BigAdapter, BigBreach, BigData, BigDoors, BigHeist, BigLoot, BigPeople, BigPuzzles, Own | BigHeist |
| `ZED_BigPuzzles` | The three puzzles: code (PC), wires (roof), mirrors (cameras) | Animation, Input, Notice | - | BigHeist |
| `ZED_BigRooms` | Which room she is in and who may be there; the badges | - | BigData | BigHeist |
| `ZED_BigPeople` | Staff, customers and guards: what they see, warning, chasing, the alarm | Animation, DeathSquad, Notice | BigAdapter, BigData, BigHeist, BigLoot, BigPuzzles, BigRooms, Own | BigHeist |
| `ZED_BigBreach` | The breaching charge on the vault door | Hud, Notice | BigAdapter, BigCards, BigHeist, BigLoot, BigPuzzles, Own | BigHeist |
| `ZED_BigLoot` | Money and gems in the vault | - | BigAdapter, BigBreach, BigData, Own | BigHeist |
| `ZED_BigWords` | German, French and Spanish texts | - | - | BigAdapter |

## The VISE menu

| File | What it does | Calls | Through Core.SLOW | Called by |
|---|---|---|---|---|
| `ZED_Menu` | The mod's pages, changing keys, moving borders, saving that | ESP, Hud, Input, MenuAudio, MenuControls, MenuDebug, MenuInventory, MenuMission, Notice, Shop, menu_bridge | Vaults | Bank |
| `ZED_MenuMission` | Page: mission | Shop | Menu | Menu |
| `ZED_MenuInventory` | Page: vault kit | Hud, Notice, Shop | - | Menu |
| `ZED_MenuAudio` | Page: volumes | - | Menu | Menu |
| `ZED_MenuDebug` | Page: borders on the screen | ESP, Notice | Menu | Menu |
| `ZED_MenuControls` | Page: keys and buttons | Hud, Notice | Menu | Menu |

## Fallback values (only used when a line is missing in ZED_Settings)

| File | What it does | Calls | Through Core.SLOW | Called by |
|---|---|---|---|---|
| `ZED_Alarms` | Alarm and red zone | - | - | Core |
| `ZED_Drills` | Drill and kit | - | - | Core |
| `ZED_CopDeployments` | Police units and helicopter | - | - | Core |
