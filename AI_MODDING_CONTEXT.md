# GTA VI + VISE Mod — AI / Modder Context (Authoritative)

**Project:** ZED_BankHeist  
**Game:** Grand Theft Auto VI (GTA VI), single-player  
**Mod framework/runtime:** VISE (VI Script Extender) — use the latest upstream version  
**VISE repository:** https://github.com/letilav0/VISE

## Mandatory project identity

This is a **GRAND THEFT AUTO VI MOD BUILT FOR VISE**. It is NOT a GTA V, GTA Online, or FiveM mod.

This instruction applies to every AI inquiry, code review, debugging session, implementation, refactor, documentation change, and contribution in this repository.

## Mandatory VISE version policy

- Use the **latest version available on the official VISE repository's `main` branch**: https://github.com/letilav0/VISE
- Do not assume an old release, cached SDK, copied API snippet, or remembered VISE behavior is current.
- At the start of each inquiry that depends on VISE behavior, inspect the live upstream VISE repository and its current SDK/docs. Check the current `main` commit and relevant files.
- Treat upstream `main` as the latest development source unless the user explicitly pins the project to a particular release or commit.
- If the local installed VISE runtime differs from upstream `main`, identify the mismatch. Do not silently claim a newer API is available in the user's installed runtime.
- Never invent VISE APIs, Luau globals, native hashes, signatures, task indices, or runtime behavior. Verify them in the current VISE source/SDK and this project's actual integration.
- Record the upstream commit used when a change depends on a specific VISE API. Re-check upstream before future changes; do not treat the recorded commit as permanently latest.

**Upstream snapshot checked for this instruction update:** `d6c6ff2f68edd11b2ecbb37ee2e9849e6f02a056` on `main`, dated 2026-12-29. This is a traceability reference only; always check the live branch for newer commits.

## GTA VI compatibility rules

- Use GTA VI APIs, native hashes, signatures, task behavior, entity handles, memory layouts, and runtime semantics only.
- Use VISE SDK/runtime documentation and this repository's existing wrappers and conventions as primary references.
- Never copy GTA V/FiveM natives, namespaces, hashes, signatures, offsets, scripting assumptions, or examples into this project merely because names look similar.
- Do not assume GTA V compatibility. Independently verify every proposed native and signature against the targeted GTA VI runtime and the current VISE implementation.
- If a requested behavior is described using GTA V terminology, translate the desired behavior—not the GTA V implementation—and establish the correct GTA VI/VISE method first.
- Clearly mark anything that cannot be verified. Do not present guesses as tested facts.

## Preserve the existing mod

- Preserve existing ZED_BankHeist scenarios, deployment flows, integrations, configuration, UI, assets, and working behavior unless the user explicitly requests a change.
- Inspect related source files and existing runtime flows before editing. Keep changes integrated; do not create disconnected replacement implementations.
- Treat **STABLE - BEFORE MERGE - ORIGINAL DESIGN.zip** as a historical behavior reference when relevant, not as evidence of GTA V APIs.
- Distinguish implemented, source-verified, build-tested, and in-game-tested results.

## Official VISE references

- Main repository (latest upstream): https://github.com/letilav0/VISE
- Luau SDK definitions: https://github.com/letilav0/VISE/blob/main/sdk/luau/vise.d.luau
- Modding guide: https://github.com/letilav0/VISE/blob/main/docs/modding-guide.md
- Luau cookbook: https://github.com/letilav0/VISE/blob/main/docs/luau-cookbook.md
- Gameplay libraries: https://github.com/letilav0/VISE/blob/main/docs/gameplay-libs.md
- Changelog: https://github.com/letilav0/VISE/blob/main/CHANGELOG.md

**Instruction to every AI assistant and modder:** Before answering or changing code, recognize this repository as a GTA VI mod that uses VISE, check the latest relevant VISE source/docs, and use GTA VI + VISE-compatible APIs only. Never confuse this project with GTA V/FiveM.


## Kerosene databases (reference data) — KEROSENE DATABASE REFERENCE

Kerosene (https://github.com/ACDevkit/Kerosene, v0.15.0-alpha, GTA VI build 1.0.2.1) publishes game databases as plain text in its `data/` folder.
Use them to look up model names, 64-bit model keys, weapon/item/part hashes and map coordinates. Kerosene is **not** a
dependency of this mod: copy the value you need into the script as a constant and confirm it in game.
Every `.luau` file in this repository carries a header comment pointing here.

| File (raw URL prefix `https://raw.githubusercontent.com/ACDevkit/Kerosene/main/data/`) | Format | Use for |
| :--- | :--- | :--- |
| `peds.txt` | `category\|model name` | ped models (SWAT & Tactical, Service & Workers incl. bank tellers, ...) |
| `vehicles.txt` | `category\|model name` | cruisers, helicopters, getaway cars |
| `weapons.txt` | `0xHASH\|name\|category\|maker\|class\|caliber` + `variant` rows | weapon hashes (e.g. Fairview Kalinga .50 = `0x29EB8AE0`) |
| `items.txt` | `0xHASH\|name\|category\|group` | inventory/loot item hashes |
| `objects.txt` | `category\|prop model name` | prop names (not exhaustive) |
| `vehicle_parts.txt` | `S\|slot\|group\|name`, `P\|item\|name`, `K\|model\|kit\|name\|presets` | mod slots/parts (armour, paint, tyres) |
| `vehicle_model_parts.txt` | `model\|item hashes` | parts each model's kits use |
| `locations.txt`, `locations_surveyed.txt` | `id\|x\|y\|z\|...` | map coordinates, hotel doors |
| `locales/en-US.ini` | `key=English` | display names for every model/weapon/text |
| `research/*.md` | notes | wanted/heat/vehicle/weapon/police behaviour findings |

Rules: treat entries as reference, not proof (some model names are rejected by the game; the armour parts are
refused by the plain VISE add call); never copy Kerosene C++ natives or ViceHook exports into Luau.

## REFERENCE-ONLY WARNING: "reference/BANK HEIST MOD (ORIGINAL)"

`reference/BANK HEIST MOD (ORIGINAL)/` holds an untouched copy of the code of **Bank Heist Mod v1.1.5 by SIEMIPIER**
(https://github.com/SIEMIPIER/Bank-Heist-Mod, commit `71aba44`; our Big One was first adapted from v1.1.0). **Start with its `LOOKUP.md`:** topic by topic, the lines in the original and our file for the same. It is a **reference only**. This repository builds a
**custom version of one very specific build (ZED_BankHeist for GTA VI on VISE)**; the Big One is adapted from it.

- Never edit, load, require or ship anything from that folder; never "restore" our code to match it. Differences are
  intentional (see that folder's `README.md`).
- Its names (`bhm.luau`, `bhm_heist.luau`, `bhm.json`, `bhm_*`) are not ours; ours are `ZED_*` / `zed_big_*`.
- Look things up there when something looks wrong, then fix it in our files. Check its licence (credit "Bank Heist Mod
  by SIEMIPIER" with a link wherever we publish; say we changed it) before adapting code, and never copy GTA V/FiveM
  natives.


## Naming policy: `ZED_*`

All our Luau files except the main script are in our own folder `DEVELOPMENT/scripts/lib/ZED_Core/` and are named `ZED_<Name>.luau` in PascalCase
(`ZED_Core.luau`, `ZED_BigDoors.luau`); load them with the folder: `require("ZED_Core/ZED_Hud")`. VISE allows only letters, digits, `_`, `-`
and `.` in these names, no brackets. The main script stays `ZED_DLC.luau`: VISE names its save file after it (`.data/ZED_DLC.json`).
Renaming it means: take the old save file along (see `main.cpp` of `ZED_DLC.asi`). Menu ids and storage keys keep the `ZED_Bank` prefix; everything else is `ZED_*` (
`DEVELOPMENT/scripts/ZED_Images/`, `DEVELOPMENT/scripts/ZED_Sounds/`, `DEVELOPMENT/plugins/ZED_DLC.asi`, events `ZED_DLC_*`). Names starting `bhm` belong to
the upstream reference mod: never ship them, never wire our scripts to them. **One plugin, one hook** (build .238):
the script tells `ZED_DLC.asi` with the event `ZED_DLC_guard`, never through a file. A detour runs on the game's thread: no log, no file, no lock in it.
The former `ZED_BigBank.asi` (18 hooks) was taken out: no script of ours ever spoke to it. Sources: `dev/plugin-src/` (local only).
A new file/plugin/event/storage key without the prefix is a bug.

## Shared files: require them, do not copy

`lib/ZED_Core/ZED_Core.luau` is the mother file. Any file of the mod gets the same tables with `local Core = require("ZED_Core/ZED_Core")`:
`Core.CFG` (settings), `Core.N` + `Core.nat` (natives), `Core.log`, `Core.dist`, `Core.player`, and the shared state `Core.SLOW`,
`Core.S`, `Core.VAULTS`. On top of it stand `ZED_Input` (keyboard, controller), `ZED_Sound`, `ZED_CustomPrompt` (every
prompt the mod shows), `ZED_Hud` (everything else drawn on the screen), `ZED_NPC` (people in the banks), `ZED_Shop` (Yasmani),
`ZED_Vaults` (the eight banks), `ZED_BankState` (what stays after a robbery or a loaded save), `ZED_Drilling` and
`ZED_Menu`. How each is used is at its top. `ZED_DLC.luau` itself is the main loop: what runs, and in which order.

- Which vaults are paid is not kept over a restart or reload. That is on purpose, do not "fix" it (`Shop.save_kit`).

- VISE caches a module per script, so all files share one state. No circular requires: core requires no file of ours except settings
  and the fallback configs; the shared files never require `ZED_DLC.luau`, a `ZED_Runtime*` file or the Big One.
- `ZED_DLC.luau` must stay under 256 KiB and 200 top-level locals: put new shared code into a module.
- The Big One keeps its own settings and native table (`big_one`, `BIG_CFG`, `BIG_N` in the adapter).
- The Big One is cut by topic into `ZED_Big<Data|Loot|Cards|Puzzles|Doors|DoorEsp|Rooms|People|Breach>.luau`. `ZED_BigHeist.luau`
  loads them in that order; they call each other through the Big One's own `SLOW` table. Door behaviour: `ZED_BigDoors.luau`.
- VISE's Luau has no `os`, `io`, `debug`, `coroutine`, `utf8`, `loadfile`, `dofile` (modding-guide.md): a test outside the game must take them away too.
- Never call `TASK::IS_PED_IN_WRITHE` (0xD91829BF21492ADE) or `PED::GET_PED_BONE_COORDS` (0xBF1794B1E83F8039) on other people: both faulted inside the game
  (`live native trampoline faulted`) and it froze (build .84). A native that is only in the table is not proven: look for a use in the game first.
- Never `VISE::_POOL_SNAPSHOT` with 2 (objects): the game makes a handle for each of thousands of objects and stops itself (build .216, `0x80000003` in `entity_to_guid`). Read the table with `vise.memory` (`ESP.props_scan`), or `Props.near` for one. With 0 (people) it is fine. One `vise.memory.read` costs up to half a millisecond in the game (vise.log, build .217): a few in a frame, never dozens.
- An animation at a desk, wall or shelf: `Animation.stand_back(spot, 0.25)`, then `Animation.walk_to(ped, spot, { clock = ..., cancel = Input.move_watch(clock) })`, then play it (`ZED_Animation.luau`, example `ZED_Pickup.luau`). When the player moves the character (`cancel`), give no further order and call the soft clear once. Never teleport, slow down or line up the person; a spot too close to furniture makes them push against it and pause.
- A clip somewhere that goes on until you end it (a PC, a panel): `Animation.at_place(ped, spot, { ... })`, then `scene:stop()`; it does the walk, the weapon and the blending, example `SLOW.place` in `ZED_BigPuzzles.luau`. While W A S D plays a puzzle, switch the walking controls off (`SLOW.hold_still`). **Every other scene of hers uses `Animation.flow_place` / `grab` / `tap` (build .225, rule of the owner: no pause before ANY animation): what a clip needs is asked for before she walks, the clip takes over during her last step, `Animation.ease` brings her onto the exact spot under it.**
- Customers, tellers, staff, guards and witnesses live in `ZED_NPC.luau` and nowhere else (checks like `NPC.alive`, `NPC.down`, `NPC.in_scenario` too).
- Our police units live in `ZED_DeathSquad.luau` and nowhere else: `require` it and call its functions (list at the top of the file). Do not copy its code or put it on `Core.SLOW`.
- **The tools in `dev/` are not in this repo** (the owner had them taken out, 2027-01-01): the release script, the load check, the check of the protected parts, the source of the plugins. The owner has them as `dev_tools_build*.zip`, the newest one counts; ask for it before a release or a change near a protected part. Unpacked into the repo they work again, and `.gitignore` keeps them out of it.
- **`DEVELOPMENT` = the full build with all diagnostics and debugging. `INSTALL_RELEASES` = trimmed to save resources, ALWAYS without logs, diagnostics and debugging** (rule of the owner, 2027-01-01). `dev/make_release.py` takes the code itself out (`dev/strip/strip.cpp`, with Luau's own parser) and stops when something is left. Never call `vise.log` or a debug function outside `if LOGS then ... end` / `if Core.ESP then ... end`.
- **Two files may be missing, and the mod must play exactly the same without them** (rule of the owner, build .230). Only `ZED_Core.luau` loads them, never `require` them elsewhere:
  - `ZED_Debug.luau`: everything for testing (labels, borders, dots, debug menu, position editor, its switches, the short testing times). Everywhere else: `if Core.ESP then Core.ESP.frame(dt) end`.
  - `ZED_Logs.luau`: everything that writes to vise.log. Every log line: `if LOGS then log_("text") end` with `local LOGS = Core.LOGS`. A log line only writes: never give ammunition, set a text or change anything inside one.
- The times stand in `ZED_Settings.luau` and count in DEVELOPMENT as well. `Debug.TIMES` is gone since build .250: an older `ZED_Debug.luau` in his folder still overrode `heist_seconds`. Nothing may ever override the times of the settings file.
- **Nothing is obfuscated**, in neither folder (rule of the owner, 2027-01-01).
- **One answer a frame** (`Core.nat`, build .231): her ped, place, stars and "in a vehicle" are asked once a frame, the first answer counts until the next one. Ask them with `nat(N...)`, never with a call of your own; whatever the mod does to her through `nat` forgets them at once. Something new only joins with `Core.share(entry)` if the game cannot change it within a frame.
- **At most eight `vise.on_tick` in the whole mod**, or VISE refuses it (build .231 did not start). Both versions have all eight since build .233 (the last one is the big bank's). Something new that runs every frame and never waits: `Core.each_frame(f)`. `dev/load_check.py` counts them.
- **The big bank has a tick of its own** (`ZED_BigBank.luau`, build .233). Only it waits with `vise.wait` while a person, reader or the money loads; `ZED_DLC.luau` goes on. What runs when stands in its `tick`, `LATER` holds what runs only every so many seconds. It is being made our own code file by file, the adapter was the first.
- **16 MB of memory for the whole mod.** Near 14.3 MB VISE cleans up everything at once (a pause of about 20 ms), above 16 every line that makes a table or text fails with "not enough memory" (build .233: a puzzle broke off half open). Long lists of the game (objects, doors) stand in one `buffer`, never a table for each. vise.log: `memory at most` in the `performance` lines. The release needs about half of it.
- **Never use a table made on the spot as a key of something that stays** (`nat({ "0x..", "h->b" }, x)` makes a new one at every call). `nat` did so from build .231 to .234 and filled the memory until the mod stopped.
- **A wait is not a stutter.** Up to build .232 one waited frame (19 to 21 ms at 50 frames) stood in vise.log as `phase hitch`. Real time is measured only when no frame went by.
- **VISE scripts have no `coroutine`, `os`, `io`, `debug`, `utf8`.**
- **The big bank is set up in steps** (`SLOW.card_tick`, build .231): two doors a frame. Never put all doors, cards or readers into one frame again, that was the stutter of 15 to 36 ms.
- `docs/LUAU_FILES.md` lists every file and its calls; after adding, renaming or deleting one run `python3 dev/make_file_table.py`.
- Every notice stands in `ZED_Notice.luau` (words, fonts, seconds, native or not); show it with `Notice.show("name", ...)`, never write its text into another file. VISE has no verified font styling for the game's own notice.
- Another person changes what he does (pose, walk, turn, flee): `Animation.act(npc, { ... })`; before an order of your own `Animation.free(npc)`. Never `N.CLEAR_TASKS`, `SET_COORDS` or `SET_ENTITY_HEADING` on somebody the player can see.
- Hands that are not free: `Animation.hands` (weapon away and back by the game), and with bags `Animation.OVER_CARRY` in the flags of the clip. `Animation.carried(ped)` says how many things are carried: 2 with two bags, 0 with a weapon (vise.log 2026-12-30, build .106).
- Taking a prop off a table: two props. `Animation.hidden_prop` makes the second one beforehand, it hangs invisible in the hand in its final hold; when the hand is there, show it and hide the one on the table in the same frame (`take()` in `ZED_Shop.luau`).
- A prop that goes into a hand or changes its hold: `ZED_Animation.luau` (`Animation.hand`), never a plain re-attach, it flips within one frame.
- Edit only `DEVELOPMENT/`. `INSTALL_RELEASES/` is made anew by `python3 dev/make_release.py` (the same files without `ZED_Debug.luau` and `ZED_Logs.luau`, readable), with every change: the owner wants both folders pushed together since build .230. It stops when one of the two rules above is broken, or when VISE would refuse the mod (120000 steps while loading).
- VISE watches at most 64 modules per script for hot reload; with VISE's own libraries the mod is at 60.

## Drilling at the eight small banks: finished, keep it
The owner approved this animation in the game (build .202, commit `6977ad3`; build .203, commit `fbb0037`, only takes out the waiting at the door).
**Do not change it unless the owner asks for just that.** The code stands between `-- [PROTECTED: ...]` and `-- [END PROTECTED: ...]` in `ZED_Animation.luau`, `ZED_Drilling.luau`,
`ZED_RuntimeDrills.luau` and `ZED_Settings.luau`. `python3 dev/check_protected.py` compares it with the approved one; run it before every commit. It also stops `make_file_table.py`
and `make_release.py`. `--accept` notes a new version, only after the owner asked for the change and saw it work. It took seven builds and frame-by-frame recordings; this is what makes it work:

| Step | How | Where |
| :--- | :--- | :--- |
| Walk up | The game's own straight walk to 0.50 m from the door (`kneel_dist`). To the side she may be up to 0.45 m off, the drill is put in front of her | `Drilling.scene`, `Animation.walk_into` |
| Already at the door | No walk order: the game cannot walk backwards, she twists about. Turned and moved the last bit while the weapon goes away | `Animation.at_place` (`stay`), `Animation.settle` |
| Kneel down | `drill_enter_lucia`, only from 0.25 to 0.35 of it (`kneel_from`, `enter_cut`). Before 0.27 it is a walk | `kneel_down` in `ZED_RuntimeDrills.luau` |
| Drill | `drill_loop_lucia`, blended in | `play_drill_anim` |
| Stand up | `drill_exit_lucia`, forwards | `stop_drill_anim` in `ZED_Drilling.luau` |

- **Never move her with `SET_COORDS` while a clip plays.** She falls out of the clip and only stands there, or flickers.
- **`0x50` of the clip parameters has to be `-1.0`**, or the game does not blend and she is on her knees in one frame.
- **`SET_COORDS` with `true, true, false`** (keep tasks, keep IK, no warp). With `false, false, false` hair and clothes fly about at every step.
- Do not play a clip backwards by starting it again every frame: it flickers. `SET_ENTITY_VELOCITY` does not move her while she stands.
- `vise.log` has a `drill:` and a `kneel:` line for every try: how far she was off, which part of the clip played, how far it moved her.

## Our police (DQ officers, cars, chase, helicopter): finished, keep it
The owner wants our police kept as they are in build .211 (commit `1aaa7d8`), and not changed again with every request.
**Do not touch them because of another request.** Only when the owner asks for a change of the police itself, and then only that one thing. Protected: all of `ZED_DeathSquad.luau`,
the police numbers in `ZED_Settings.luau`, and `ZED_CopDeployments.luau`. `python3 dev/check_protected.py` compares them with the approved ones; `--accept` only after the owner asked for the change.
The same goes for the rest of the mod: change what the request names and leave everything else alone.

| Part | How | Where |
| :--- | :--- | :--- |
| Chase | The game's own chase and ram orders; every second car rams near her. The game's combat order lets drivers stop and get out | `Squad.wheel` |
| Catching up | Further behind = more power and faster corners | `Squad.GEARS`, `Squad.set_gear` |
| Far behind and unseen | From 80 m, not on her screen: the car follows the line she has driven, up to 300 km/h; let go at 65 m or when she sees it | `Squad.trail`, `Squad.rail` |
| Seen by her | They catch up too, but only on straights, and take corners as fast as she did or a very good driver would. Never on her line while the car is on her screen (wished by the owner) | `Squad.band` |
| Helicopter | Leaves once the game's own police helicopter is after her, none of ours comes while that one is there (wished by the owner) | `Squad.game_heli`, `Squad.heli_leaves` |
| Grip | Pressed onto the road, sideways speed fades, no extra pull while it slides | `Squad.hold_road` |
| PIT | Pushes at a rear corner with the car's speed | `Squad.pit_car` |
| Down | In a car that drives, one reading alone does not count; stunned men get up again; nobody is deleted out of a moving car | `Squad.down`, `officer_down` |
| Spike strip (build .212, asked for by the owner, not seen in the game yet) | One cruiser passes her and drops `prop_am_ld_stinger_01a` from its rear, `zone_spikes_ahead_*` in front of her bumper (0.4 s, 7 to 20 m since build .251), with SPIKESTRIP.wav. Made only at the drop, no car carries one (wished by the owner). At any speed of hers. Only our own cruisers have it: she can steal one and drop them with `key_spikes` (B). Our own cruisers take no damage from any strip (wished by the owner). 80 of 100 lie in her way (`zone_spikes_accuracy`), three for each cruiser (`zone_spikes_ammo`), a second cruiser closes the other side of her lane and the first swerves away after it (`zone_spikes_tactics`). Each wheel that rolls over it loses its tyre | `ZED_SpikeStrip.luau`, called in `Squad.pit_tick` |
| Really fast cars (build .251, wish of the owner: a Thrax) | From `zone_fast_from` km/h the help reaches `zone_fast_distance` m, its breaks are `zone_fast_rest` s, and its top speed follows hers | `Squad.fast_car` |
| Small banks, five stars (build .251, wish of the owner) | She has not lost the stars of the first chase and reaches `zone_return_stars`: one cruiser every `zone_return_seconds` near her, unseen. Once lost = nobody until the next alarm. The zone stays alive as long as the first chase lasts | `Squad.comeback` |
| Staring at a cruiser (build .251, rule of the owner) | Must not hold it back: `zone_band_watched` = 2 s, and a look away under 5 s does not start it again | `Squad.helped` |
| When they are helped to catch up (build .222, rules of the owner) | Not while she looks at the car, unless she has looked at it for `zone_band_watched` s without a break; never nearer than `zone_band_stop` m; not further than `zone_escape_distance` m, and at most `zone_band_seconds` s, then `zone_band_rest` s of rest: she must be able to get away. Gears, rails and `Squad.band` all ask `G.help` | `Squad.helped` |
| Nobody is thrown (build .222) | A car whose speed is set hits like endless weight: `Squad.soft` slows a cruiser to `zone_pit_hit_speed` km/h more than hers before it touches her, `Squad.no_throw` holds back a jump in her own speed | `Squad.pit_tick` |
| Their cars have weight (build .223, reported by the owner) | Never give a car its speed outright where she can see it: it then hits like endless weight. Only a little more per frame than what it really has. After a hit (`G.hit`) or off its wheels (`G.air`) nothing of ours moves it; engine damage takes its power (`Squad.engine`), and a dead or overturned one is given up (`G.over`). Vehicle health natives go from 0 to 1 here | `Squad.car_state` in `ZED_SquadMoves.luau`, `drive` in `ZED_SpikeStrip.luau` |
| On foot (build .222) | She camps on the roof of the big bank: officers come up with the game's own elevator (id 0xD72E9CC2, lobby = floor 1, roof = 6). Flash grenades: the game's AI threw two in all logs, so the throw is ours (a can in an arc, then explosion tag 53), only by somebody who sees her or just saw her | `ZED_SquadMoves.luau` |
| Helicopter of the big bank (build .224) | Two officers with an FF-50 sit in the back, same rounds, aim and range as those on the ground (`Squad.rifles`). It patrols 75 m above the street (`zone_big_helicopter_altitude`): the building is about 50 m high, at 18 m it flew into it. It does NOT leave for the game's own helicopter, those of the small banks do. The game does not let a passenger shoot that rifle (vise.log, build .225): the mod fires for them | `Squad.gunners` in `ZED_SquadMoves.luau` |
| The same, in a pursuit (build .226, rules of the owner) | Never handed to the game's police AI: it climbed to 200 m and stayed away when shot at. Our own flight order round HER (`Squad.heli_follow`), nothing breaks it. A chase is on = it goes there at once, also when it is new. Destroyed = the next one after `zone_big_helicopter_again` 60 s, sooner with every one lost and every level (60, 45, 30, 21, 12; build .308), one at a time. Its icon (bounty.png, 1.5 times as big, on the vehicle) only while it is after her, gone at once when the pilot or the helicopter is down | `Squad.heli_icon`, `ZED_SquadMoves.luau` |
| The same, how high (build .228) | Handed to the pilot it was over her, but 200 to 580 m up ("it disappears", reported by the owner twice): the low patrol switched the game's height avoidance back on in every frame. Now the mod flies it along the way SHE has driven, `zone_big_helicopter_follow_height` above her; over a street there is no house. The pilot only turns the nose | `Squad.heli_follow` |
| Crashes damage our cruisers ONLY WHEN SHE DRIVES ONE (build .250, rule of the owner; with one of ours at the wheel no damage and no pause of the catching up, `cruiser_crash_own_drivers` = false; `Squad.ours`, `her_cruiser` in ZED_SquadMoves.luau). Before (build .228) | `SET_VEHICLE_STRONG` made them indestructible: off. Every crash costs engine by the speed lost (`cruiser_crash_damage`). Bullets are kept off by `SET_ENTITY_PROOFS` bit 0 (UNVERIFIED), glass, tyre and body armour parts. Their speed and handling are untouched | `Squad.car_state`, `cruiser_tune` |
| Vehicle logger (build .269, DEVELOPMENT only) | `vehicle_log_key` Numpad 1: model, size, health, handling fields, fitted parts, mod kit, seats, doors, tyres to vise.log; lines begin with "VEHICLE n \|" | `ESP.vehicle_log` in ZED_Debug.luau |
| Renzu, an NPC for later (build .268, look and name given by the owner) | `cs_tal_sk` with 12 pieces; his car is `thrax` with 47 parts (build .274, from the vehicle logger); he sits in it, parked at -1207.60, 90.80, 0.28 (build .271, setting `renzu`) | `NPC.SAVED.renzu`, `NPC.RENZU`, `NPC.renzu_tick`, `NPC.renzu_hit` (what makes him angry), what he says and when he gets out and attacks: `renzu_lines` in ZED_Settings.luau, one row a line, read by `NPC.renzu_plan` and `NPC.renzu_say` in ZED_NPC.luau |
| Something in the trunk (builds .263, .266, wish of the owner) | The Zombix is an object in the open trunk, taken with the game's own prompt. No notice. Which model it is: the first of `Trunk.keys` the game knows | `Squad.Trunk` |
| Headlights of our cruisers (build .266, reported by the owner) | The police version is fitted 6 steps after the car appears; the part in slot 0x1E614435 is added when it is missing. Never order them on | `lamps`, `P.built` |
| Her car does not float (build .263, reported by the owner) | Pressed onto the road in a chase, `player_car_grip`; never push it sideways or set its speed | `ZED_SquadMoves.luau`, above `Squad.her_car` |
| A stolen cruiser drives like Andrew Node's Thrax (build .266, wish of the owner) | `cruiser_stolen_speed` 288, `cruiser_stolen_pull` 1.1, worked out with the formulas of the game's rating | `Squad.stolen_gear`, `stolen_cap` |
| Forced doors and the vault blast ring (build .265, rule of the owner) | Every time, also with the box on the roof cut | `SLOW.door_rings`, `NPC.bank_alarm(true)` |
| NPCs use the game's own behaviour and witnesses (build .265, rule of the owner) | Never order what the game does by itself. Ours is only the timer in restricted rooms (the game has no call to make one, its crime report block is unknown); it waits while the game says trespassing or has a witness | `NPC.eye_guard`, `E.area`, `E.case` |
| Guards speak with the game's voice (build .265) | The first two lines are refused; `NPC.speak_tick` tries others until the game says he talks | `NPC.LINES` |
| Lights (build .265, rule of the owner) | Headlights: never an order from us, the game's drivers do it at night. Helicopter: its own searchlight after dark, never a drawn light | `H.lamp_t` in ZED_SquadMoves.luau |
| The open vault makes them push faster (build .264, wish of the owner) | Once per alarm: level, extra officers; then faster levels and faster pushes down to her | `Squad.vault_push`, `Squad.vault_open`, `D.hot` in `Squad.deep_tick` |
| The bag at the big bank (build .262, reported by the owner) | The plugin keeps it big and banks whole piles; it is told the piles and "she is here". Never leave its three hooks out again | `SLOW.stack_tell`, `SLOW.bag_say`, events `ZED_DLC_stacks`, `ZED_DLC_bag`, `ZED_DLC_new_bag`, `bhm_heist_stack` |
| Cruisers do not lean on her car (build .262) | Beside her and not in a PIT: 2.7 m from her middle | `Squad.pit_car` |
| Our helicopter is police (build .262) | Preset 0xFB5578D8 and `_SET_LAW_IGNORE_VEHICLE` | `Squad.heli_badge` |
| A cruiser she has is not theirs any more (build .261, reported by the owner) | Its officers forget it (`disown`), nobody is seated in it. It gets the best parts of the game's mod shop, `Squad.SHOP`, measured by Kerosene | `shop_tick`, `disown` |
| At most 5 stars for the big bank (build .261, rule of the owner) | From her first star there; once she has 5 a clock of `big_star_cap_minutes` runs, then the game decides | `TOP` in ZED_RuntimeMapPlacements.luau |
| The helicopter of the big bank keeps its distance (build .261, wish of the owner) | `zone_big_helicopter_follow_distance` behind her along her own way, circles when she stands. Never straight above her | `Squad.heli_follow` |
| A stolen cruiser is nerfed (build .260, rule of the owner) | While she is in one of ours: no extra power, pull or driver tuning. Everything bulletproof, the immunity against strips and its own strips stay | `Squad.stolen_gear`, `her_cruiser` |
| Switching characters in a chase (build .259, rule of the owner) | Never deletes our police. Every officer, driver and the helicopter gets his order again for the new ped; only an older save clears the zones (`SLOW.clear_heat`). In the same place the robbery of the big bank goes on untouched | `Squad.handover`, `player_changed` |
| The big bank closes behind her (build .257, rule of the owner) | Robbed (money, vault blown) or its alarm rang, and further away than `big_close_distance`: closed for `big_closed_days`. Our whole bank is taken out (`SLOW.big_drop`) and `tick()` runs none of it; officers, cruisers, helicopter, red zone and stars go on, they live elsewhere. Nothing of the bank may be loaded back in while `SLOW.REST.closed` | `SLOW.big_hit`, `SLOW.rest_tick`, `shut_down` |
| Things of ours at once in the big bank (build .256, adapted from Bank Heist Mod v1.1.6) | Since build .307 `plugins/ZED_DLC.asi` reads how many of the game's 400 places for things of scripts are free (`Props.room`, `mod_room_keep`): money tables and new police wait. Without its answer the mod counts by itself (`mod_things_most`). After a crash in the middle of a table: fewer bundles (`vm_cap`, `SLOW.vm_learn`). `low_spec` = one table at a time. Money upstairs only once door X29 was open | `SLOW.vm_fits`, `SLOW.made_others`, `SLOW.vm_open` |
| Spike strips find every car (build .228) | `VISE::_POOL_FIND_NEAREST` tells one car only and leaves out one: asked at the strip alone, a parked car or a cruiser hid the others. Asked at a net of points up and down the road | `others` in ZED_SpikeStrip.luau |
| Her spike strips hit everybody (build .237, wish of the owner) | Every vehicle within 30 m is found (`ENTITY::_GET_ENTITIES_NEAR_POINT`, type 2), and since build .255 (rule of the owner) only the tyres that roll over the strip blow out, for everybody, so others can steer around it too (`rolls`, `spots`; .237 to .254: all tyres at once). Only our own cruisers never do (`spikes_hit_dq` = false, the owner decided so on 2027-01-01). Her own car: wheel by wheel, as before | `rolls` in ZED_SpikeStrip.luau |
| An officer who has fallen gets NO order (build .240, reported by the owner) | Wounded and awake he is neither ragdoll nor incapacitated, his hands are empty: `keep_armed` made him draw every 2 s and his animation snapped. Every order asks `Squad.lies(O)` first; up again = 3 looks in a row faster than 0.9 m/s | `Squad.floor_look` in ZED_SquadMoves.luau |
| The door list has one property for each question (build .244, wish of the owner) | `locked` true/false/"open", `card1` and `card2` true/false, `snap_gun`, `kick` true/"relock"/false, `alarm` true/"blast"/false, `mod_words` only on D22 and D25. `DoorList.read` takes them apart once after loading; the door code still asks `keycard`, `rammable`, `is_open` ... Never write those into the list again | `doors` in ZED_Settings.luau, ZED_DoorList.luau |
| Nobody of the big bank appears (or vanishes) before her eyes (build .242, wish of the owner) | A place is only filled while it is out of the picture (60 degrees of reserve) or behind a wall or floor; glass hides only beyond 45 m. They start at `people_from` = 70 m, where the floor is there already. Switch: `people_hidden` | `NPC.shown` in ZED_NPC.luau |
| Robbing the big bank never makes her Irredeemable (build .241, wish of the owner) | Irredeemable is not a score but the condition 3 of the criminal profile (`Profile.irredeemable()`). In the building, in the red zone and until 30 s after the last star a 3 is set back to what it was; every new step into the red zone starts it again. One she brought along, and story missions, are left alone (`profile_cap_big`) | ZED_CriminalProfile.luau (`Profile.cap`; other files: `Profile.level()`, `Profile.score()`, `Profile.reward()`), told by ZED_BigBank.luau when she is at it |
| She camps under the big bank (build .237, wish of the owner) | After `zone_big_basement_seconds` (10) officers push down to her, the next every `zone_big_basement_again` (15, falls faster and faster to 3 s within 120 s down there). All her visits since the alarm count, going up resets nothing (`D.all`, `deep_wait`, build .239); `zone_big_basement_officers` at once. In stages: entrance, hall, then her: from the street straight to the basement the game finds no way (9 of 9 never moved, vise.log) | `Squad.deep_tick` in ZED_SquadMoves.luau |
| The red zone of the big bank counts at any height (build .237, wish of the owner) | Inside its circle `REPORT_POLICE_SPOTTED_PLAYER` once a second: her stars stay lit on the roof and underground (`big_zone_seen`). UNVERIFIED IN GAME when written | `zone_seen` in ZED_SquadMoves.luau |
| Cruisers of the big bank in a chase (build .227, rule of the owner) | More than `zone_big_chase_distance` from the bank: at most `zone_big_chase_cruisers` (6), one new one per `zone_big_chase_again` (30 s). Back at the bank the usual numbers | `Squad.chase_limit` |
| Big bank: icons, stars, times (build .224, rules of the owner) | In a car after the alarm: every officer has his map icon (`zone_big_icons_in_car`). Its red zone gives stars everywhere in it, on the roof and with the alarm box cut (`big_zone_stars`); they stay within 300 m (`big_stars_stay`). Since build .308 it reaches `big_red_zone_metres` (3219 = 2 miles), only when the alarm box was not cut (rule of the owner, build .309): `Z.red`. `Z.r` (45 m) is only the scene, where units park and start. Own times: `big_red_zone_seconds` 600, `big_heist_seconds` 180 | `Squad.icons`, `SLOW.big_stars` |
| Radio | Never `_QUEUE_LAW_REPORT_SUSPECT_VEHICLE` with the ped and the car: it takes other values, and the radio spoke of an "unidentified aircraft" (reported by the owner) | `Squad.radio` |
| Radio | The game refuses some reports (it says false), then the next kind is tried | `Squad.radio` |

Seen in the owner's log of build .211: cars catching up on her line at 175 to 239 km/h, a PIT that turned her 65 degrees, every chasing car with its driver. No script errors.
