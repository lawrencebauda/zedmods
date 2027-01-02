# ZED MOD - BANK HEIST Enhanced: Main vs Official Release 1.0

This document compares the original official **ZED MOD - BANK HEIST Enhanced 1.0** release with the current `main` branch of this repository. Checked against GitHub on **January 2, 2027**.

It is intended to make one distinction clear: **Release 1.0 is the first public player build. The current `main` branch contains the later released improvements as well as newer work that has not yet been published in a player ZIP.**

## At a glance

| Snapshot | Git reference | Build | Status |
| --- | --- | ---: | --- |
| Official Release 1.0 | `RELEASE` | 229 | First official public release, published December 31, 2026 |
| Official Release 1.1 | `RELEASE_1.1` | 255 | Later public release, published January 1, 2027 |
| Current main source / player tree | `main` | 284 | Current working tree; build 284 is marked as not yet included in the published ZIP |
| Main-branch installer | `main` / `INSTALLER/` | 283 | Separate installer linked from the current player guide; not an asset attached to the tagged 1.1 release |

The original Release 1.0 tag is named `RELEASE` in GitHub. It is the baseline used for this comparison.

### Git comparison

Compared with `RELEASE`, `main` is:

- **162 commits ahead**
- **0 commits behind**
- **225 changed file paths** in the GitHub comparison
- **9,837 additions and 6,125 deletions** across those compared paths

The file totals include code changes, new modules, removed legacy files and files moved during the repository restructure. They should not be read as 225 entirely new features.

These counts are pinned to source snapshot `dd5ac55c14559c598ad3244ca8a2e096840f83084eb5251b1891f1a041f606d2`. The subsequent documentation-only commits are excluded from the pinned count; use the live comparison link to see the current branch including documentation updates.

- [Pinned comparison: RELEASE to source snapshot `dd5ac55`](https://github.com/lawrencebauda/zedmods/compare/RELEASE...dd5ac55c14559c598ad3244ca8a2e096840f83084eb5251b1891f1a041f606d2)
- [Live comparison: RELEASE to current main](https://github.com/lawrencebauda/zedmods/compare/RELEASE...main)
- [Compare RELEASE_1.1 with main](https://github.com/lawrencebauda/zedmods/compare/RELEASE_1.1...main)
- [Official Release 1.0](https://github.com/lawrencebauda/zedmods/releases/tag/RELEASE)
- [Official Release 1.1](https://github.com/lawrencebauda/zedmods/releases/tag/RELEASE_1.1)

## Current download and build status

The repository currently has three different build references. They are not interchangeable:

- **Official Release 1.0:** build **229**, distributed as `INSTALL_RELEASES.zip` from the `RELEASE` tag.
- **Latest tagged public release:** Release **1.1**, whose attached `ZED_MOD.zip` is build **255**. This remains the ZIP attached to the tagged release page.
- **Current main tree:** `INSTALL_RELEASES/scripts/ZED_Licenses/BUILD.txt` identifies build **284**. The current player guide explicitly says the build-284 Renzu refinements are **not yet included in the published ZIP**.
- **Main-branch installer:** the current player guide advertises `ZED_MOD_Setup.exe`, labeled build **283**, from `INSTALLER/`. It is a separate main-branch download, not an asset attached to the tagged Release 1.1 entry. The guide says it detects the launcher folder, keeps progress, backs up an older install to `ZED_Backup`, and can be removed from Windows Apps.

The root README continues to identify build 255 as the current released ZIP, while linking to the newer build-284 player guide. The guide distinguishes the build-283 installer, the build-255 release ZIP and the build-284 source-tree content. Keep those labels separate when describing availability.

## What Release 1.0 already included

Release 1.0 (build 229) established the core experience:

- Rob **eight small banks** and the **Sinfrontera National Bank**.
- Get the drill and breaching charge from Yasmani after reaching the required story progression.
- Use the security PC, timed vault drilling, key-card access and the Big One's server and alarm puzzles.
- Trigger bank alarms, red zones, wanted levels and reactions from bank staff, guards and witnesses.
- Face the Tactical Response Unit (TRU), including fast cruisers, a bank helicopter and a stronger Big One response.
- Deal with vehicle pursuits, ramming, PIT manoeuvres and spike strips.
- Steal a TRU cruiser and use its spike strips.
- Use the game's existing vehicles, characters, props, animations, notifications and prompts.

The 1.0 release notes also listed unfinished areas at that time, including controller support and optimization work on some Big One doors.

## Improvements delivered after Release 1.0

The following improvements were developed after build 229 and are represented in the later public build 255 and/or the current source.

### 1. The Big One was rebuilt around ZED's own systems

The Big One moved away from the earlier adapter-based setup and now has a dedicated `ZED_BigBank.luau` system. Its loot handling is separated into `ZED_BigLoot.luau`.

The newer implementation brings the Big One's doors, cards, readers, puzzles, rooms, guards, loot, alarms and police response into the shared ZED systems. Door and card requirements were corrected, and door lookup was indexed rather than repeatedly searching the full door list.

Setup work is also spread across steps to reduce large bursts of work when the player approaches or loads the Big One.

### 2. Police response and pursuit behavior became more controlled

The TRU response received substantial refinements:

- Officers and partners have a more complete return-to-cruiser and scene-evacuation flow.
- Wounded or incapacitated officers are handled more carefully instead of continuing to receive unsuitable movement orders.
- At the Big One, the response escalates and pushes into the robbery rather than allowing the player to camp safely.
- Small-bank five-star follow-up reinforcements are limited to **three active cruisers**. A replacement is sent when one of those units is no longer active.
- Fast vehicles travelling at **160 km/h or faster** can receive catch-up support from as far as **500 metres** behind.
- Looking directly at a cruiser can hold it back for only **two seconds**; quickly looking away and back does not continually restart the delay.
- At the Big One, officers can use the elevator to reach the roof, patrol the basement and keep pursuing the player until the wanted level is cleared.

Cruiser crash behavior was also changed. By default, a collision damages a cruiser driven by the player, while an officer-driven cruiser keeps its engine and can continue catching up. The `cruiser_crash_own_drivers` setting can restore the older behavior.

### 3. Spike strips became more precise

Spike-strip behavior was refined in several steps:

- The drop point is now approximately **7–20 metres ahead**, adjusted according to vehicle speed and configured limits.
- The strips can blow tyres out down to the rim.
- Only wheels that actually cross the strip are affected, allowing other vehicles to steer around it.
- Wheel positions are calculated using each vehicle's model dimensions, including larger vehicles and motorcycles.
- Spike strips can be deployed from the passenger seat in supported drive-by situations, including when a partner is driving or when riding in a stolen TRU cruiser.

### 4. The Big One's NPC and story-partner handling improved

Customers, staff and guards are placed out of the player's view or behind appropriate geometry so they do not visibly pop into place or disappear in front of the player.

The inactive story partner (Jason or Lucia) is excluded from civilian evacuation and witness detection. This prevents the partner from being handled as an ordinary customer or witness during a robbery.

The Big One's robbery logic was also protected from pushing the game's criminal profile into **Irredeemable**.

### 5. Audio, controls and presentation were refined

- Security-PC, countdown, alarm and success sounds use the player's current position for spatial audio.
- The VISE settings menu and its Mission, Inventory, Audio and Controls pages display **ZED MOD - BANK HEIST Enhanced**.
- Supported controller actions can be rebound through the VISE Controls page. Some bindings, including the controller spike-strip binding, may still need to be configured by the player.
- The player-facing package is separated from development-only inspection and diagnostic tools.

### 6. The plugin and package layout were simplified

Release 1.0 used separate `ZED_Bank.asi` and `ZED_BigBank.asi` plugins. The current layout consolidates them into **one `ZED_DLC.asi` plugin**.

The repository was also reorganized:

- `DEVELOPMENT/` is the working source and testing build.
- `INSTALL_RELEASES/` is the player package generated from the development source.
- Legacy adapter and plugin files were removed as the new systems replaced them.
- Third-party notices and build identification are carried with the player package.

The player build removes the development-only debug overlay, ESP tools and diagnostic logger from the package. They are not simply disabled at runtime.

## Additional work on main after the public build 255

The current `main` player tree identifies itself as build **2027-01-01.284**. The tagged Release 1.1 ZIP remains build **255**; the player guide marks the build-284 Renzu refinements as work in the main tree that is **not yet included in the published ZIP**. The guide also advertises a separate build-283 installer from the main branch.

These are source-branch changes, not features that should be assumed to be present in the public Release 1.1 download.

### Big One loading and loot stability

- Common limits coordinate the amount of mod-created money, people, cards and police active at once.
- Loot tables that cannot be populated immediately can be filled when capacity becomes available.
- A **Low-spec PC** option places Big One money one table at a time.
- Money upstairs is deferred until the relevant vault is opened, and missing key cards can be retried.
- Loot already collected is no longer refilled into a previously emptied table.
- A bag can collect a complete pile in one interaction and has a configured capacity of **$140,000**, addressing the repeated extra-bag behavior described in the later build notes.

### Vehicle handling and pursuit fixes

- The `player_car_grip` setting presses the player's vehicle onto the road during a chase to reduce floating and drifting. Set it to `0` to disable it.
- Cruisers beside the player's vehicle keep clear between PIT attempts instead of constantly pushing the player's car sideways.
- Stolen TRU cruisers have configurable performance behavior and handling.
- Character switching between Jason and Lucia no longer abandons the active police chase or resets the Big One robbery.

### Police helicopter and TRU behavior

- The TRU helicopter uses the game's police version and is recognized as police.
- The helicopter's searchlight and gunner replacement behavior received further work.
- TRU drivers use their headlights at night.
- A stolen TRU cruiser can have its own performance parts, police equipment and configurable speed/power behavior.

### Big One alarm and escalation rules

- Forced entry by ramming, kicking or explosives can trigger the bank's alarm, including on the roof.
- Guard behavior in restricted areas can follow the game's native orders, with a configurable warning period on the roof.
- Opening the vault can trigger a much stronger TRU push, with more officers advancing at once.
- The Big One can close for **three in-game days** after the robbery or alarm once the player has left the configured distance.
- The Big One can apply a configurable wanted-star cap and duration.

### Additional world content

Build 280 introduced Renzu and his parked Thrax near the black market, with configurable reactions, voice lines and trunk interaction. Build 284 refines that behavior: only a detected melee action / real punch provokes him; the trunk interaction is moved to the front of his car; his intended license plate is checked and restored if the game changes it; and his voice responses are data-driven through `renzu_lines`, with per-line audio, subtitle, volume, delay and get-out / chase timing. The newer setup also adds checks around nearby vehicles and reserves the character's spawn area. These are current-main changes and should not be treated as part of the tagged Release 1.1 ZIP.

## Release status: what should players install?

**For normal gameplay, use the published player ZIP or the installer currently linked from the main-branch player guide. Do not install the development folder.

At the January 2, 2027 check:

- Official Release 1.0 is build **229**.
- The latest tagged public release is Release 1.1; its attached `ZED_MOD.zip` is build **255**.
- The main-branch player guide advertises a separate installer, build **283**, from `INSTALLER/ZED_MOD_Setup.exe`.
- The current `INSTALL_RELEASES` tree identifies itself as build **284**. The guide explicitly marks the build-284 refinements as not yet included in the published ZIP.

The published Release 1.1 package is therefore newer than Release 1.0, but it is still not the same thing as the latest working source in `main`.

The `DEVELOPMENT/` folder contains debug overlays, ESP inspection tools and diagnostic logging. These tools add runtime work and can consume VISE's limited script-memory budget. It is intended for controlled testing and troubleshooting, **not normal gameplay and not as a performance upgrade**.

### Requirements

The documented requirements remain:

- Grand Theft Auto VI **1.0.2.1**
- VISE **1.2.0 or newer**
- A VISE-enabled launcher installation

Use the official release page for the actual player download:

https://github.com/lawrencebauda/zedmods/releases

## Bottom line

**Release 1.0 (build 229)** introduced the complete bank-heist experience and the TRU pursuit system.

**The later public release (build 255)** refined the Big One, police behavior, pursuits, spike strips, audio, controls and packaging, while consolidating the plugins.

**The current `main` branch (build 284)** goes further with loot and memory safeguards, vehicle-handling fixes, helicopter classification, deeper Big One alarm and response logic, Renzu behavior refinements, and a guided installer. The build-284 Renzu refinements are still marked as unpublished in the tagged player ZIP.

---

*This is a source and release comparison, not a claim that every feature in the current `main` branch has been independently tested in-game. The build numbers and public-release status are taken from the repository's release information and build documentation.*
