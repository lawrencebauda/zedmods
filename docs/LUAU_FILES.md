# Every Luau file of the mod

Made by `dev/make_file_table.py` from the code; do not edit by hand.

- **Calls** = loads with `require` and calls directly. Names without `ZED_`; `ui_kit`, `prompt_helpers`, `menu_bridge` and `npc_director` belong to VISE.
- **Through Core.SLOW** = uses functions that those files put on the shared table.
- **Called by** = the files that `require` it. `Core` is left out under Calls and `all` stands for it: almost every file uses it.

All of them are in `scripts/lib/ZED_Core/`, only `ZED_DLC.luau` is in `scripts/`.

## The start

| File | What it does | Calls | Through Core.SLOW | Called by |
|---|---|---|---|---|
| `ZED_DLC` | The script VISE starts. Loads everything else and runs the main tick: countdown, red zones, alarm, stars, drilling, far-away sleep | Animation, BankState, BigBank, CustomPrompt, DeathSquad, Drilling, Hud, Input, Menu, NPC, Notice, Prompts, Props, RuntimeAlarms, RuntimeDrills, RuntimeMapPlacements, Shop, Sound, Vaults | Debug | VISE |

## Shared by all

| File | What it does | Calls | Through Core.SLOW | Called by |
|---|---|---|---|---|
| `ZED_Core` | Settings, natives, log and small helpers for every file; the shared table `Core.SLOW` | , Alarms, CopDeployments, Drills, Settings | - | all |
| `ZED_Settings` | **The file to edit:** every switch and number, and the door list of the big bank | - | - | BigBank, Core |
| `ZED_CriminalProfile` | **The game's criminal profile:** read it, points for a clean getaway, never Irredeemable for a robbery | Notice | - | BankState, BigBank |
| `ZED_Notice` | **Every notice:** words, fonts, seconds, the game's own look or ours | - | - | BankState, BigBank, BigBreach, BigCards, BigDoors, BigHeist, BigPuzzles, CriminalProfile, DLC, Debug, Drilling, Hud, Menu, MenuControls, MenuInventory, NPC, Shop, Vaults |
| `ZED_Debug` | **Everything only for testing, may be deleted:** unit labels, doors, rooms, card finder, bank borders, props, debug menu, position editor, testing times (not in INSTALL_RELEASES) | CustomPrompt, DeathSquad, DoorList, Focus, Hud, Input, NPC, Notice, Props, Shop | BankState, BigDoors, BigLoot, BigRooms, DLC, Menu, RuntimeMapPlacements, Vaults | - |
| `ZED_Logs` | **Everything that writes to vise.log, may be deleted** (not in INSTALL_RELEASES) | - | - | - |
| `ZED_DoorList` | the list of all doors of the big bank with their objects | - | BigData, BigDoors | BigBank, BigDoors, Debug |
| `ZED_Animation` | Walking to a spot, blending into and out of animations, props in a hand, full hands | Input, Props | - | BankState, BigBank, BigDoors, BigPuzzles, DLC, Drilling, NPC, Pickup, Shop |
| `ZED_Focus` | Things of ours in the game's Focus view: the glow and the pulsing rings (the bank cards) | - | - | BankState, BigBank, BigCards, BigDoors, Debug |
| `ZED_Prompts` | **The words of every prompt**, the names of the cards, what a key does | - | - | BigBank, BigBreach, BigCards, BigDoors, BigPuzzles, DLC, Hud, SpikeStrip |
| `ZED_CustomPrompt` | How a prompt is shown, also the greyed ones; its words are in `ZED_Prompts` | Input, prompt_helpers | - | BankState, BigBank, BigDoors, DLC, Debug, SpikeStrip |
| `ZED_Input` | Keyboard and controller | - | - | Animation, BankState, BigBank, BigDoors, BigLoot, BigPuzzles, CustomPrompt, DLC, Debug, Drilling, Hud, Menu, Shop, SpikeStrip |
| `ZED_Sound` | Every sound of the bank robberies | - | - | BankState, BigBank, BigPuzzles, DLC, Drilling, Hud, MenuAudio, RuntimeAlarms, SpikeStrip |
| `ZED_Hud` | What is drawn on the screen: status, badges, drill rings, countdown, Yasmani's bubble, helicopter marker | BubbleFont, Input, Notice, Prompts, Sound, ui_kit | DLC | BankState, BigBank, BigBreach, BigPuzzles, DLC, DeathSquad, Debug, Drilling, Menu, MenuControls, MenuInventory, RuntimeMapPlacements, Shop, Vaults |
| `ZED_BubbleFont` | The letters of Yasmani's speech bubble (made by `dev/make_bubble_font.py`) | - | - | Hud |
| `ZED_Props` | Every object of the mod (drill, charge, vault money, cards, readers): made, moved and deleted only here | - | - | Animation, BigBank, BigBreach, BigCards, BigData, BigLoot, DLC, Debug, Drilling, NPC, Shop, SpikeStrip, SquadMoves, Vaults |
| `ZED_SquadMoves` | a part of ZED_DeathSquad: officers take the elevator to the roof of the big bank, throw flash grenades; damage of their cruisers; the helicopter of the big bank and the two in it | Props, SpikeStrip | - | DeathSquad |
| `ZED_SpikeStrip` | a police cruiser in front of the player drops a spike strip from its rear | CustomPrompt, Input, Prompts, Props, Sound | - | DeathSquad, SquadMoves |

## Police, people, alarm

| File | What it does | Calls | Through Core.SLOW | Called by |
|---|---|---|---|---|
| `ZED_DeathSquad` | **All of our own units:** officers, cruisers, helicopter, weapons, FF-50, replacements, map icons, pursuit, clean-up | Hud, SpikeStrip, SquadMoves | - | BankState, BigBank, DLC, Debug, NPC, RuntimeMapPlacements |
| `ZED_RuntimeMapPlacements` | The red zones: making, blinking, ending them, the circle on the map | DeathSquad, Hud | BankState, DLC | DLC |
| `ZED_RuntimeAlarms` | Sets off the alarm of a small bank | NPC, Sound | BankState, DLC, RuntimeMapPlacements | DLC |
| `ZED_NPC` | **How everybody in the banks behaves:** customers, tellers, office workers, guards, witnesses, in the small banks and the big one | Animation, DeathSquad, Notice, Props, npc_director | BankState, BigBank, BigData, BigHeist, BigLoot, BigPuzzles, BigRooms, Vaults | BankState, BigBank, BigBreach, BigCards, BigDoors, DLC, Debug, RuntimeAlarms |

## The eight small banks

| File | What it does | Calls | Through Core.SLOW | Called by |
|---|---|---|---|---|
| `ZED_Vaults` | Where vaults, PCs and borders are; opening and closing vault doors | Hud, Notice, Props | - | BankState, DLC, Drilling |
| `ZED_Drilling` | The drill on the vault door and the mini-game with the rings | Animation, Hud, Input, Notice, Props, RuntimeDrills, Shop, Sound, Vaults | BankState | DLC |
| `ZED_RuntimeDrills` | The drill in her hands and the drilling animations | - | - | BigBank, DLC, Drilling, Pickup, Shop |
| `ZED_BankState` | Robbed banks, cooldown, getaway, the first robbery, loaded saves, pause in story missions | Animation, CriminalProfile, CustomPrompt, DeathSquad, Focus, Hud, Input, NPC, Notice, Shop, Sound, Vaults | DLC, RuntimeMapPlacements | DLC |

## Yasmani's shop

| File | What it does | Calls | Through Core.SLOW | Called by |
|---|---|---|---|---|
| `ZED_Shop` | Kit, drill charges, paying, his messages, the drill on the counter | Animation, Hud, Input, Notice, Pickup, Props, RuntimeDrills | Menu | BankState, BigBank, DLC, Debug, Drilling, Menu, MenuInventory, MenuMission |
| `ZED_Pickup` | She walks to the counter and takes the drill (by sanjooo-wav) | Animation, RuntimeDrills | - | Shop |

## The big bank (Big One)

| File | What it does | Calls | Through Core.SLOW | Called by |
|---|---|---|---|---|
| `ZED_BigBank` | **The big bank:** its state, what is saved, closed after a robbery, language and music keys, and what runs when (its own tick) | , Animation, BigWords, CriminalProfile, CustomPrompt, DeathSquad, DoorList, Focus, Hud, Input, NPC, Notice, Prompts, Props, RuntimeDrills, Settings, Shop, Sound | BankState, BigBreach, BigCards, BigDoors, BigLoot, BigPuzzles, BigRooms | DLC |
| `ZED_BigHeist` | The lift, the vault music and the mark on the map | Notice | BigData, BigPuzzles, BigRooms | - |
| `ZED_BigData` | Where everything is: doors, readers, cards, people, rooms | Props | - | - |
| `ZED_BigDoors` | What the door list says: locked, card, kick, ram, alarm; using the PC and the camera rack | Animation, CustomPrompt, DoorList, Focus, Input, NPC, Notice, Prompts | BigBank, BigCards, BigData, BigLoot, BigPuzzles, BigRooms, Props | - |
| `ZED_BigCards` | Keycards, card readers, the alarm box on the roof | Focus, NPC, Notice, Prompts, Props | BigBank, BigBreach, BigData, BigDoors, BigHeist, BigLoot, BigPuzzles | - |
| `ZED_BigPuzzles` | The three puzzles: code (PC), wires (roof), mirrors (cameras) | Animation, Hud, Input, Notice, Prompts, Sound | BigBank | - |
| `ZED_BigRooms` | Which room she is in and who may be there; the badges | - | BigData | - |
| `ZED_BigBreach` | The breaching charge on the vault door | Hud, NPC, Notice, Prompts, Props | BigBank, BigCards, BigHeist, BigLoot, BigPuzzles | - |
| `ZED_BigLoot` | Money and gems in the vault | Input, Props | BigBank, BigBreach, BigData | - |
| `ZED_BigWords` | German, French and Spanish texts | - | - | BigBank |

## The VISE menu

| File | What it does | Calls | Through Core.SLOW | Called by |
|---|---|---|---|---|
| `ZED_Menu` | The mod's pages, changing keys, moving borders, saving that | Hud, Input, MenuAudio, MenuControls, MenuInventory, MenuMission, Notice, Shop, menu_bridge | - | DLC |
| `ZED_MenuMission` | Page: mission | Shop | Menu | Menu |
| `ZED_MenuInventory` | Page: vault kit | Hud, Notice, Shop | - | Menu |
| `ZED_MenuAudio` | Page: volumes | Sound | Menu | Menu |
| `ZED_MenuControls` | Page: keys and buttons | Hud, Notice | Menu | Menu |

## Fallback values (only used when a line is missing in ZED_Settings)

| File | What it does | Calls | Through Core.SLOW | Called by |
|---|---|---|---|---|
| `ZED_Alarms` | Alarm and red zone | - | - | Core |
| `ZED_Drills` | Drill and kit | - | - | Core |
| `ZED_CopDeployments` | Police units and helicopter | - | - | Core |
