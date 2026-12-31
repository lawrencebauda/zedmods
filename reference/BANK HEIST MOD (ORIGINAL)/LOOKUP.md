# Where to look things up

The original: **Bank Heist Mod v1.1.5 by SIEMIPIER** (https://github.com/SIEMIPIER/Bank-Heist-Mod, commit `71aba44`). Numbers are lines in this copy, in `bin/scripts/` and `bin/scripts/lib/`.
"Ours" is the file in `DEVELOPMENT/scripts/lib/ZED_Core/` where most of these functions live today. Most kept their name: search for the part after the dot (`SLOW.npc_walk` is `NPC.walk` with us).

## Start, settings, small helpers

| Topic | Original | Functions | Ours |
| :--- | :--- | :--- | :--- |
| Languages of the texts | `bhm.luau` 16–239 | `TR.t` … `TR.read` | `ZED_BigWords`, `ZED_BigAdapter` |
| Calling the game, log, distances | `bhm.luau` 240–500 | `resolve_names` … `dist` | `ZED_Core`, `ZED_Logs` |
| The small banks: places, saving, nearest | `bhm.luau` 501–699 | `CFG.corners` … `nearest_vault` | `ZED_Vaults` |
| Prompts in the world | `bhm.luau` 700–736 | `wp_drop` … `drill_prompt` | `ZED_CustomPrompt`, `ZED_Prompts` |
| Notices on the screen | `bhm.luau` 737–770 | `ACQ.say` … `ACQ.tell` | `ZED_Notice`, `ZED_Hud` |
| Keys and controller | `bhm.luau` 1602–1655 | `rnd` … `btn` | `ZED_Input` |
| VISE menu and its settings | `bhm.luau` 3716–4069 | `SLOW.bind_extra` … `SLOW.menu_tick` | `ZED_Menu`, `ZED_MenuMission`, `ZED_MenuInventory`, `ZED_MenuAudio`, `ZED_MenuControls` |
| Short guide in the game | `bhm.luau` 4224–4326 | `SLOW.guide_pages` … `SLOW.guide_draw` | **not in our mod** |

## Yasmani and the drill

| Topic | Original | Functions | Ours |
| :--- | :--- | :--- | :--- |
| Drill kit and charges, saving | `bhm.luau` 771–792 | `save_kit` … `load_kit` | `ZED_Shop` |
| His shop: buying, list, money | `bhm.luau` 818–1100 | `money` … `yas_tick` | `ZED_Shop` |
| Text on the phone | `bhm.luau` 1101–1145 | `phone_words` … `phone_relabel` | `ZED_Shop` |
| When he writes | `bhm.luau` 3680–3715 | `kit_text_tick` | `ZED_Shop` |
| Taking the drill off the counter | `bhm.luau` 2243–2361 | `anim_once` … `counter_pose` | `ZED_Shop` |

## Small banks: robbery

| Topic | Original | Functions | Ours |
| :--- | :--- | :--- | :--- |
| Finding the vault door and the camera rack | `bhm.luau` 1174–1375 | `find_door` … `open_door` | `ZED_Vaults` |
| Drilling: animation and the drill in her hand | `bhm.luau` 1388–1601 | `anim_params` … `stop_drill_anim` | `ZED_Drilling`, `ZED_RuntimeDrills`, `ZED_Animation` |
| Drill minigame, shaking | `bhm.luau` 1705–2181 | `shake_drill` … `mg_tick` | `ZED_Drilling` |
| Stopping, vault opens | `bhm.luau` 2182–2242 | `stop_drilling` … `in_area` | `ZED_Drilling`, `ZED_Vaults` |
| Sounds | `bhm.luau` 1656–1704 | `snd_ok` … `snd_listener` | `ZED_Sound` (rewritten) |
| Is she inside the bank? | `bhm.luau` 2966–2993 | `in_bank_interior` | `ZED_Vaults` |
| Witnesses, crimes, stars | `bhm.luau` 3224–3276 | `SLOW.absolve_tick` … `SLOW.clean_crimes` | `ZED_BankState` |
| Loot in the small lockers | `bhm.luau` 3342–3462 | `SLOW.fill_clear` … `SLOW.fill_tick` | `ZED_BigAdapter` |
| Bank counts as robbed, profile points | `bhm.luau` 3463–3541 | `SLOW.site_info` … `SLOW.reward` | `ZED_BankState` |
| Story missions first | `bhm.luau` 3542–3585 | `SLOW.mission_pause` | `ZED_BankState` |
| Typing at the security PC | `bhm.luau` 3586–3618 | `SLOW.type_on` … `SLOW.type_off` | `ZED_DLC` (`SLOW.pc_start`), `ZED_Animation` (our own way) |
| A save is loaded (new in 1.1.5) | `bhm.luau` 3619–3679 | `SLOW.save_loaded` … `SLOW.mark_lost` | `ZED_BankState` (our own way) |

## The Big One: building

| Topic | Original | Functions | Ours |
| :--- | :--- | :--- | :--- |
| Rooms: where is she | `bhm_heist.luau` 2274–2320 | `SLOW.room_load` … `SLOW.room_near` | `ZED_BigRooms` |
| Elevator | `bhm_heist.luau` 2207–2273 | `SLOW.lift_save` … `SLOW.lift_tick` | `ZED_BigHeist` |
| Doors: list and locks | `bhm.luau` 4070–4160 | `SLOW.heist_doors` … `SLOW.heist_try` | `ZED_BigAdapter`, `ZED_BigDoors`, `ZED_DoorList` |
| Key cards: places, spawning, sweeping | `bhm_heist.luau` 736–914 | `SLOW.card_look` … `SLOW.card_sweep` | `ZED_BigCards` |
| Card readers at the doors | `bhm_heist.luau` 915–1202 | `SLOW.keypad_find` … `SLOW.keypad_side` | `ZED_BigCards` |
| Everything about cards and doors, each frame | `bhm_heist.luau` 2041–2206 | `SLOW.card_tick` | `ZED_BigDoors` |
| Closed for 3 days, robbed | `bhm.luau` 2699–2781 | `SLOW.rest_save` … `SLOW.rest_tick` | `ZED_BigAdapter` |
| Mark on the map | `bhm_heist.luau` 3370–3447 | `SLOW.closed_tip` … `SLOW.mark_tick` | `ZED_BigHeist` |
| Card on the map: the game's own bank rows | `bhm.luau` 2566–2848 | `SLOW.nat_place` … `SLOW.nat_tick` | `ZED_BigAdapter` (only a small part) |

## The Big One: puzzles

| Topic | Original | Functions | Ours |
| :--- | :--- | :--- | :--- |
| Shared: tries, keys, hints | `bhm_heist.luau` 1282–1401 | `SLOW.nav` … `SLOW.try_far` | `ZED_BigPuzzles` |
| Code at the PC | `bhm_heist.luau` 1402–1604 | `SLOW.code_pair` … `SLOW.code_draw` | `ZED_BigPuzzles` |
| Wires on the roof | `bhm_heist.luau` 1605–1769 | `SLOW.wire_new` … `SLOW.wire_draw` | `ZED_BigPuzzles` |
| Mirrors in the server room | `bhm_heist.luau` 1770–2020 | `SLOW.mir_turn` … `SLOW.mir_draw` | `ZED_BigPuzzles` |

## The Big One: people

| Topic | Original | Functions | Ours |
| :--- | :--- | :--- | :--- |
| Guards, staff, customers: who, where, sitting, walking | `bhm_heist.luau` 2355–2614 | `SLOW.npc_load` … `SLOW.npc_walk` | `ZED_NPC` |
| What guards see, warnings, alarm | `bhm_heist.luau` 2615–2897 | `SLOW.eye_say` … `SLOW.eye_tick` | `ZED_NPC` |
| Spawning them bit by bit | `bhm_heist.luau` 2898–2944 | `SLOW.npc_tick` | `ZED_NPC` (`NPC.tick`) |
| Alarm box on the roof | `bhm_heist.luau` 789–827 | `SLOW.roof_alarm` … `SLOW.roof_cut` | `ZED_BigCards` |

## The Big One: vault

| Topic | Original | Functions | Ours |
| :--- | :--- | :--- | :--- |
| Breaching charge from Yasmani | `bhm_heist.luau` 2945–3022 | `SLOW.breach_ready` … `SLOW.yas_text` | `ZED_BigBreach` |
| Placing it, countdown, blast | `bhm_heist.luau` 3031–3298 | `SLOW.bang_ratio` … `SLOW.bang_draw` | `ZED_BigBreach` |
| Money on the tables | `bhm_heist.luau` 231–622 | `SLOW.vm_key` … `SLOW.vm_tick` | `ZED_BigLoot` |
| Money in vaults that have none (new in 1.1.5) | `bhm_heist.luau` 623–735 | `SLOW.cash_key` … `SLOW.cash_tick` | **not in our mod** |
| One press takes a whole stack | `bhm_heist.luau` 43–102 | `SLOW.stack_tick` | `ZED_BigLoot` |
| Vault music | `bhm_heist.luau` 3305–3369 | `SLOW.song_play` … `SLOW.song_tick` | `ZED_BigHeist` |

## Functions of the original without one of the same name in our mod

Some do the same in our mod under another name (sounds, prompts, menu), others are things we do not have.

`CFG.corners` (bhm.luau 501), `YAS.drill_wav` (bhm.luau 838), `YAS.nav_down` (bhm.luau 935), `YAS.nav_close` (bhm.luau 952), `YAS.nav_tick` (bhm.luau 958), `YAS.on_pick` (bhm.luau 989), `SLOW.nat_place` (bhm.luau 2566), `SLOW.nat_worth` (bhm.luau 2602), `SLOW.bag_group` (bhm.luau 2649), `SLOW.nat_banks` (bhm.luau 2657), `SLOW.nat_say` (bhm.luau 2676), `SLOW.rest_sign` (bhm.luau 2719), `SLOW.bag_report` (bhm.luau 2782), `SLOW.gar_find` (bhm.luau 2854), `SLOW.gar_restore` (bhm.luau 2883), `SLOW.gar_free` (bhm.luau 2890), `SLOW.gar_open` (bhm.luau 2896), `STORY.cap` (bhm.luau 3003), `SLOW.big_open` (bhm.luau 3106), `SLOW.type_on` (bhm.luau 3586), `SLOW.type_tick` (bhm.luau 3599), `SLOW.type_off` (bhm.luau 3611), `SLOW.save_loaded` (bhm.luau 3619), `SLOW.load_tick` (bhm.luau 3630), `SLOW.mark_lost` (bhm.luau 3639), `SLOW.reset_all` (bhm.luau 3737), `SLOW.lang_label` (bhm.luau 3803), `SLOW.lang_set` (bhm.luau 3806), `SLOW.lang_tick` (bhm.luau 3817), `SLOW.menu_fresh` (bhm.luau 3829), `SLOW.game_on` (bhm.luau 3849), `SLOW.menu_show` (bhm.luau 4031), `SLOW.menu_poll` (bhm.luau 4038), `SLOW.heist_tick` (bhm.luau 4161), `SLOW.heist_pack` (bhm.luau 4185), `SLOW.guide_pages` (bhm.luau 4224), `SLOW.skip_page` (bhm.luau 4237), `SLOW.guide_calm` (bhm.luau 4242), `SLOW.guide_tick` (bhm.luau 4257), `SLOW.guide_draw` (bhm.luau 4296), `SLOW.stay` (bhm.luau 4327), `SLOW.vm_key` (bhm_heist.luau 231), `SLOW.vm_took_of` (bhm_heist.luau 233), `SLOW.cash_key` (bhm_heist.luau 623), `SLOW.cash_total` (bhm_heist.luau 624), `SLOW.cash_rests` (bhm_heist.luau 629), `SLOW.cash_resting` (bhm_heist.luau 637), `SLOW.cash_fill` (bhm_heist.luau 647), `SLOW.cash_clear` (bhm_heist.luau 668), `SLOW.cash_start` (bhm_heist.luau 678), `SLOW.cash_tick` (bhm_heist.luau 688), `SLOW.eye_more` (bhm_heist.luau 2714), `SLOW.yas_text` (bhm_heist.luau 3008), `SLOW.song_quiet` (bhm_heist.luau 3328).

## Other places

| What | Where |
| :--- | :--- |
| What changed in which version, and why (many game crashes and their cause) | `CHANGELOG.md` |
| How the author describes it to players, all settings | `UPSTREAM_README.md` |
| All texts, also Chinese since 1.1.5 | `bin/scripts/lib/bhm_words.luau` |
| Source of the plugin for the map card, bigger bag, closed message | `plugin-src/bhm-heist/src/main.cpp` |
| Source of the plugin that holds the bank alarm back | `plugin-src/alarm-guard/src/main.cpp` |
| Older versions | https://github.com/SIEMIPIER/Bank-Heist-Mod/tree/v1.1.0 (what our Big One was first adapted from) |
| Pictures, sounds, installer, key card files | only in the original repo, not copied here |
