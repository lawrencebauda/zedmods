# ZED_BankHeist — Player Guide

A bank robbery expansion for **Grand Theft Auto VI single-player**, built for **VISE**. It adds eight small-bank robberies, the Sinfrontera National Bank heist, a persistent equipment system, and a Tactical Response Unit that responds to robberies and pursues you.

This guide is for the player-ready package in this folder: **build 2027-01-01.251**.

> **Important version note:** the older GitHub release named [RELEASE](https://github.com/lawrencebauda/zedmods/releases/tag/RELEASE) contains build **229**. The current INSTALL_RELEASES folder on main contains build **251**. Do not mistake the older release archive for this newer package.

## What you need

| Requirement | Version / details |
| --- | --- |
| Game | Grand Theft Auto VI **1.0.2.1** |
| Script extender | [VISE](https://github.com/letilav0/VISE), **1.2.0 or newer** |
| Game mode | Single-player |
| Launcher setup | A VISE-enabled game/launcher folder, including supported VODKA/LARP setups |

This is a **GTA VI** mod. It is not for GTA V, GTA Online, FiveM, or multiplayer sessions.

You do not need to compile the mod. The INSTALL_RELEASES folder already contains the player-ready files.

## What the mod adds

### Eight small banks

The existing small-bank vaults become repeatable robbery locations. You can prepare the security system, drill the vault, collect the money, and escape while the alarm response develops around the bank.

The main systems include:

- Security PCs that can disable the cameras and give you a timed head start.
- A drill, drill charges, vault interaction, and drilling progress.
- Customers, tellers, guards, and potential witnesses who react to the robbery.
- Bank alarms, wanted-level escalation, and a temporary red zone around the scene.
- A cooldown before the same bank can be robbed again.
- A clean-getaway reward that contributes to the game's **Professional** criminal-profile progress.

By default, **Lucia** is the character who can drill. The Jason drilling option is disabled in the default settings.

### The Sinfrontera National Bank — “The Big One”

The Big One is a larger, multi-stage robbery. It has its own security system, card access, guarded areas, server room, basement vault, and a much stronger police response.

The intended route involves several systems:

1. **Get access.** Find the security card. It opens many of the bank's locked doors. Important cards can be seen more easily through the game's Focus view.
2. **Reach the roof.** Use the rooftop alarm equipment to work on the alarm-control puzzle. Disabling the alarm gives you a limited preparation window.
3. **Prepare the server card.** Find the blank card and use the bank's computer to turn it into the card needed for the server area.
4. **Deal with the recordings.** Reach the server room and disable or wipe the security recordings.
5. **Reach the basement vault.** Use the required access and equipment to reach the vault. Place the breaching charge on the vault door, get clear, and collect the loot.
6. **Escape.** The alarm response and red zone make leaving the bank the final part of the job.

The Big One uses three different puzzle types: a computer/code puzzle, a rooftop/wiring puzzle, and a camera/mirror puzzle. Take your time with each one. A puzzle can be interrupted by moving away or taking damage.

Other details to keep in mind:

- Guards protect restricted rooms and react when they detect you.
- The bank has more than one route through its locked doors. A security card is useful, but forcing doors can trigger the alarm.
- The vault is in the basement; the breach is not a simple front-door interaction.
- The Big One's red zone lasts **10 minutes** by default.
- After a successful robbery, the Big One remains closed for **three in-game days** by default.

### Tactical Response Unit (TRU)

The mod adds its own police response on top of the game's normal police. These are scripted tactical officers and cruisers, not just extra wanted-level spawns.

At a small bank, the response can include up to **four cruisers** and a black helicopter. The Big One has a tougher response, with more officers, up to **six cruisers in a chase**, and a helicopter carrying two snipers.

The response is designed around detection and pursuit:

- Officers and the helicopter use visibility and line-of-sight checks. They should not simply know your position from anywhere.
- Units can investigate the bank, search for you, engage when they detect you, and pursue you when you escape in a vehicle.
- Cruisers can ram, attempt PIT manoeuvres, and deploy spike strips.
- Officers on foot can throw flash grenades toward a position where they have seen you.
- At the Big One, officers can open certain locked doors, use the elevator to reach the roof, and patrol the basement.
- The Big One response escalates while you remain inside. Officers become more aggressive and replacements arrive as the situation develops.
- The Big One helicopter can follow a vehicle chase. Shooting it down does not permanently remove it; it can return after its configured delay.
- You can escape the response. At the small banks, the red-zone units eventually leave after your wanted level is cleared. At the Big One, the extended hunt continues until you lose your stars.

**Cruiser durability:** the TRU's own cruisers are resistant to bullets. Their drivers can recover and continue the chase after impacts. Crashes can damage a cruiser you are driving yourself; a severely damaged or overturned response vehicle can be taken out of the pursuit.

**Steal a TRU cruiser:** when you take one of their vehicles, you can use its spike strips. The default keyboard key is **B**. A controller spike-strip binding is not assigned by default; see the settings section.

## What changed since the old RELEASE build

The previous RELEASE tag was build **229**. The current player package is build **2027-01-01.251**. The changes since that build are broader than a simple file rename.

| Area | What changed in the newer package |
| --- | --- |
| Big One implementation | The Big One was moved from the earlier adapter approach into the mod's own ZED_BigBank.luau implementation. Its systems are integrated with the shared bank, NPC, alarm, red-zone, and police lifecycle. |
| Plugin layout | The separate older ZED_Bank.asi and ZED_BigBank.asi plugins were consolidated into **one ZED_DLC.asi** plugin. |
| Performance and memory | Big Bank setup is processed in steps, door lookups are indexed, shared game-state answers are reused, and the player build excludes the development-only debugging and logging modules. |
| Big Bank and NPC behavior | The newer builds refine door/card access, room and guard behavior, rooftop detection, officer replacement, and response escalation. |
| Criminal profile | The Big One has additional protection against pushing the game's criminal profile into the Irredeemable state. |
| Response cleanup | The newer response logic improves officer return-to-vehicle and evacuation handling when a scene ends. |
| Vehicle pursuit | Build 250 improves cruiser recovery after collisions. Build 251 improves support against very fast vehicles and refines the pursuit timing. |
| Five-star reinforcements | At the eight small banks, if you have not broken the initial chase, reaching five stars can bring another cruiser every **30 seconds**. |
| Fast-car pursuit | From **160 km/h**, cruisers can receive catch-up support from as far as **500 metres** behind, with shorter recovery breaks. |
| Spike-strip placement | The strip is now placed approximately **7–20 metres** ahead of your vehicle, depending on speed and the configured distance limits, instead of the much longer old placement range. |

Build 251 also limits the effect of staring at a cruiser: looking at one does not hold it back indefinitely. The new player package is intended for playing; development ESP, debug menus, and the mod's diagnostic logging code are not included.

## Install

### 1. Install VISE first

Install [VISE](https://github.com/letilav0/VISE) and follow its own installation instructions. The mod depends on VISE to load the Luau scripts and plugin.

### 2. Find the correct folder

Open the folder used by your VISE-enabled launcher. The correct folder is the one that contains:

- vise.ini
- scripts
- plugins
- The launcher's executable or its VISE setup files

Do not assume the GTA VI game root is the VISE folder. Use the folder where VISE is actually installed.

### 3. Copy the package folders

Open the current INSTALL_RELEASES package. It contains the two folders that need to be installed:

| Package folder | Copy into |
| --- | --- |
| INSTALL_RELEASES/scripts | Your VISE folder's scripts folder |
| INSTALL_RELEASES/plugins | Your VISE folder's plugins folder |

Copy the **contents** into the matching VISE folders, allowing Windows to merge folders and replace older ZED files when prompted.

Do not place the whole INSTALL_RELEASES directory inside scripts. The final layout should look like this:

- Your VISE folder
  - vise.ini
  - plugins
    - ZED_DLC.asi
  - scripts
    - ZED_DLC.luau
    - ZED_Images
    - ZED_Licenses
    - ZED_Sounds
    - lib
      - ZED_Core
        - ZED_Core.luau
        - ZED_BigBank.luau
        - ZED_DeathSquad.luau
        - ZED_Settings.luau
        - other ZED modules

VISE's own plugins and libraries must remain installed. The ZED package does not replace them.

### 4. Start the game

Start GTA VI through the same VISE-enabled launcher. Load into free roam and move around. Yasmani's first message is delayed until you are actually playing; by default, it can arrive about **20 seconds** after you start moving.

You must have reached the appropriate story progression to access Yasmani's shop. If you have already completed that story progression but the mod does not detect it correctly, see **Mission menu** below.

### Which download should I use?

The player-ready files are the ones inside **INSTALL_RELEASES**. Do not install DEVELOPMENT alongside them.

The RELEASE page is the older build 229 archive. The current repository folder is build 251. When a standalone build 251 ZIP is attached to a GitHub release, use that release asset. GitHub's automatically generated **Source code (zip)** and **Source code (tar.gz)** downloads are not the packaged player build.

## How to play

### Get your equipment from Yasmani

After the story requirement is met, Yasmani contacts you and makes the vault kit available. Take the drill kit from the marked counter/desk. The starter kit includes **two drill charges**.

The shop's default prices are:

| Item | Price |
| --- | ---: |
| 2 drill charges | $2,500 |
| 4 drill charges | $4,800 |
| 8 drill charges | $9,000 |
| Big One breaching charge | $20,000 |

Each normal vault uses a drill charge. The Big One uses a breaching charge. If the pickup prompt is unavailable because your hands are full, put down one of the bags you are carrying and try again.

The in-game Inventory menu also has actions to give yourself the vault kit or return it to the counter. These are convenience options; use them only when you want to bypass or reset the normal pickup flow.

### Rob a small bank

1. Go to one of the supported small-bank vaults.
2. Use the security PC when available. It takes about **4 seconds** and disables the cameras, giving you **80 seconds** by default before the alarm.
3. Go to the vault and hold the drill action. The default drilling time is about **15 seconds**.
4. Take the money and leave the area.
5. Avoid witnesses and the red zone if you are trying to make a clean getaway.

The security PC is useful preparation, but it is not mandatory. Skipping it makes the robbery much more dangerous. If the alarm timer expires while you are still inside, expect an alarm, police response, and a wanted level.

Default small-bank timings:

| Setting | Default |
| --- | ---: |
| Security PC interaction | 4 seconds |
| Time before alarm after PC | 80 seconds |
| Drill time | 15 seconds |
| Small-bank red zone | 5 minutes |
| Same-bank robbery cooldown | 5 minutes |

The bank can still trigger an alarm early if a witness reports what they have seen. Stopping or avoiding witnesses is part of the robbery.

### Rob the Big One

The Big One has its own preparation sequence. Plan your route, learn the door layout, and do not treat the roof, server room, or basement as safe areas. Security systems and guards can expose you before you reach the vault.

The default preparation timer after disabling the rooftop alarm is **180 seconds (3 minutes)**. When it expires, the bank's response can begin even if the alarm is not playing its usual siren. The red zone lasts **10 minutes** by default.

## Controls

These are the default bindings. You can change supported actions through the VISE menu.

| Action | Keyboard | Controller |
| --- | --- | --- |
| Interact with Yasmani / security PC | **E** | **Y** |
| Drill (hold) | **F** | **Y** |
| Stop drilling | **X**, **Backspace**, or move away | **B** |
| Yasmani's purchase choices | **1**, **2**, **3**, **4** | **A**, **X**, **Y**, **RB** |
| Leave Yasmani's shop / a puzzle | **Backspace** | **B** |
| Code puzzle | Arrow keys, **Enter** | D-pad, **A** |
| Wire / mirror puzzles | **W A S D**, **Enter** | D-pad, **A** |
| Deploy a spike strip in a stolen TRU cruiser | **B** | Configure pad_spikes |

The controller bindings are available through the controls menu. Some actions share a default button, so rebind them to suit your controller and preferences. The spike-strip controller binding is blank by default and can be set in the settings file.

### Big One language and vault music

| Key | Action |
| --- | --- |
| **F10** | Cycle the Big One language |
| **F11** | Toggle vault music on/off |
| **F12** | Select the next vault music track |

The available text languages are English, German, French, and Spanish.

No commercial music is bundled. To add music, put audio files you own or are licensed to use in scripts/ZED_Sounds/ using these names:

- vault_song.wav
- vault_song_2.wav
- vault_song_3.wav
- vault_song_4.wav

Music is disabled by default. F11 enables or disables it; F12 cycles the selected track.

## In-game menu and settings

Open the VISE menu with **F4**, then go to **Extensions & Custom Menus → ZED_BankHeist**.

The current menu is split into categories:

| Menu | What it does |
| --- | --- |
| **Mission** | Includes the option to skip the VCIA Takedown story check. Enable it for a save that has already passed the required story point when automatic detection does not recognize it. |
| **Inventory** | Lets you give yourself the vault kit or return it to Yasmani's counter. |
| **Audio** | Adjusts the mod's sound volumes. |
| **Controls** | Rebinds the drilling, ring movement, stop, and interaction actions for keyboard or controller; also provides a reset option. |

To rebind an action, select it, close the menu when prompted, and hold the new key or controller button until it is captured. The control page explains the capture process. Use **Reset keys and buttons** to restore the defaults.

### Advanced settings file

The main configuration file is:

**scripts/lib/ZED_Core/ZED_Settings.luau**

Close the game before editing it. Make a backup first, change only the values you understand, and keep the file's structure intact. The next time the mod loads, it reads the changed values.

Useful defaults include:

| Setting | Default | Meaning |
| --- | ---: | --- |
| heist_seconds | 80 | Small-bank time before the alarm after using the security PC |
| big_heist_seconds | 180 | Big One preparation time after the rooftop alarm is disabled |
| red_zone_seconds | 300 | Small-bank red-zone duration, in seconds |
| big_red_zone_seconds | 600 | Big One red-zone duration, in seconds |
| drill_seconds | 15 | Standard vault drilling time |
| drill_minigame | false | Enables the optional drilling minigame when set to true |
| robbery_cooldown_seconds | 300 | Cooldown before the same bank can be robbed again |
| zone_cruisers_max | 4 | Maximum cruisers at a small-bank scene |
| zone_big_chase_cruisers | 6 | Maximum cruisers in a Big One chase |
| zone_fast_from | 160 | Speed threshold, in km/h, for fast-car catch-up support |
| zone_fast_distance | 500 | Maximum catch-up support distance for fast cars, in metres |
| zone_spikes_ahead_min / zone_spikes_ahead_max | 7 / 20 | Minimum and maximum spike-strip placement distance ahead of you, in metres |

Other settings control the helicopter, PIT manoeuvres, ramming, spike strips, flash grenades, officer replacements, Big One escalation, sounds, prompts, and animation positioning. The full list is in ZED_Settings.luau.

### Performance options

The player build is already configured to avoid development-only work. The performance section includes options such as:

- share_answers — reuses game-state answers within a frame rather than repeatedly asking for the same information.
- door_index — indexes Big One doors for quicker lookups.
- big_bank_in_steps — spreads Big One setup work over multiple steps rather than doing all setup at once.

These options are enabled by default. Turn them off only for testing or troubleshooting; they are not ordinary graphics settings.

## Updating from an older version

1. Close GTA VI and let VISE finish shutting down.
2. Back up scripts/.data/ZED_DLC.json if you want an extra copy of your mod progress.
3. Copy the new scripts and plugins folders over the existing VISE folders.
4. Allow the new ZED files to replace the old ones.
5. Check scripts/ZED_Licenses/BUILD.txt to confirm the installed build.

The mod's progress is stored separately from the game's save data. Installing a newer build normally keeps that progress. The configuration file ZED_Settings.luau is replaced by the package, so custom settings you made directly in that file may need to be applied again.

If you are upgrading from a much older split-plugin build and still have them, remove these obsolete plugins from plugins/:

- ZED_Bank.asi
- ZED_BigBank.asi

The current package uses **one** plugin: ZED_DLC.asi.

Do not install the DEVELOPMENT folder on top of INSTALL_RELEASES. Use one package only.

## Resetting progress

To reset this mod completely:

1. Close the game.
2. Back up the file first if you may want your progress later.
3. Delete this file from your VISE folder:

**scripts/.data/ZED_DLC.json**

This resets the mod's own equipment, charges, robbery progress, and saved state. It cannot be undone unless you made a backup. It does **not** delete your GTA VI save file.

## Uninstalling

Close GTA VI first. Remove the ZED files from the VISE folders:

- scripts/ZED_DLC.luau
- scripts/lib/ZED_Core/
- scripts/ZED_Images/
- scripts/ZED_Sounds/
- scripts/ZED_Licenses/
- plugins/ZED_DLC.asi

Do not delete VISE's own scripts, plugins, or libraries. The mod does not overwrite GTA VI game files.

## Troubleshooting

<details>
<summary><strong>Nothing happens when I start the game</strong></summary>

- Confirm that VISE is installed and is version 1.2.0 or newer.
- Confirm that the game is version 1.0.2.1.
- Check that ZED_DLC.luau is directly inside the VISE scripts folder, not inside scripts/INSTALL_RELEASES/scripts/.
- Check that ZED_DLC.asi is inside the VISE plugins folder.
- Check scripts/ZED_Licenses/BUILD.txt to confirm the installed build.
- Load into free roam and move around. The mod waits until you are actually playing.
- Make sure you did not also install the DEVELOPMENT copy or an older copy of the mod.

</details>

<details>
<summary><strong>I cannot enter Yasmani's shop or get the kit</strong></summary>

Yasmani is gated by story progression. Confirm that you have reached the required story point. If your save has already passed it but the mod has not detected it, use the option in **F4 → Extensions & Custom Menus → ZED_BankHeist → Mission** to skip the story check.

If the drill is on the counter but the pickup is blocked, check whether your character is carrying two bags. Put one down and try again.

</details>

<details>
<summary><strong>I cannot drill a vault</strong></summary>

- Use Lucia with the default settings.
- Make sure you have the drill and at least one charge.
- Check that the same bank is not still on its robbery cooldown.
- Make sure you are at a supported vault and close enough to its door.
- Check whether the prompt is greyed out. A grey prompt usually means a requirement is missing or the interaction is unavailable.

</details>

<details>
<summary><strong>The Big One doors or puzzles are not responding</strong></summary>

Check that the full scripts/lib/ZED_Core/ folder was copied, not just ZED_DLC.luau. The Big One is split across several required modules. Also make sure you did not keep the old split-plugin files alongside the current package.

</details>

<details>
<summary><strong>Performance is worse than expected</strong></summary>

The player build already omits the development ESP and diagnostic logger. As a quick test, reduce the number of response cruisers with zone_cruisers_max and disable the helicopter with zone_helicopter_enabled = false. The Big One can naturally be busier because it has more guards, doors, props, and police activity.

</details>

<details>
<summary><strong>I found a bug</strong></summary>

1. Close the game first.
2. Open an [issue in the repository](https://github.com/lawrencebauda/zedmods/issues).
3. Describe what you were doing, where it happened, and what you expected to happen.
4. Include the build number from scripts/ZED_Licenses/BUILD.txt.
5. Attach vise.log from your VISE folder when possible.

The player package does not include the mod's development logger, but VISE can still report script-loading errors. Review the log before sharing it because it may contain local paths or other information about your PC.

</details>

## Is it safe for my game and saves?

- The package contains the mod's own scripts, plugin, images, sounds, and notices. **It does not contain GTA VI game files.**
- It does not replace the game's original files.
- The mod's own progress is stored in scripts/.data/ZED_DLC.json, separate from the GTA VI save.
- Money and other normal in-game consequences still belong to your game save if you save the game.
- As with any mod, keep backups of important game saves.

## Compatibility and conflicts

- Use this only with the supported GTA VI and VISE versions listed above.
- Do not run it together with the original Bank Heist Mod or another mod that edits the same banks, vaults, alarms, or police response. They can compete for the same game entities and interactions.
- Do not install INSTALL_RELEASES and DEVELOPMENT at the same time.
- Do not mix the current files with obsolete split plugins from an older version.

## Credits and license

This project is adapted from the **[Bank Heist Mod by SIEMIPIER](https://github.com/SIEMIPIER/Bank-Heist-Mod)** and has been substantially changed and integrated into ZED_BankHeist.

Credits also include:

- **[sanjooo-wav](https://github.com/sanjooo-wav)** — the hand-coded animation for picking up the drill.
- **[VISE](https://github.com/letilav0/VISE)** — the script extender and runtime used by the mod.
- **[Kerosene](https://github.com/ACDevkit/Kerosene)** — reference data and research; it is not required to run the mod.
- **[Inter](https://github.com/rsms/inter)** — the typeface used in the Yasmani speech bubble.

Third-party license details are included in scripts/ZED_Licenses/THIRD-PARTY-NOTICES.txt.

The project is free for use in your own single-player game. The repository's license prohibits re-uploading, selling, copying, or publishing modified versions of the scripts. You may customize the settings, text, and sounds described in the guide for your own use. See scripts/ZED_Licenses/LICENSE.txt for the full terms. Please share the repository or release page rather than redistributing the files.

---

*ZED_BankHeist is an unofficial fan-made modification. It is not made, supported, or approved by Rockstar Games or Take-Two Interactive.*
