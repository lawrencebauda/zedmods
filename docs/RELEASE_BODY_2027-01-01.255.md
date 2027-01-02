# ZED MOD - BANK HEIST Enhanced — Build 2027-01-01.255

**A bank robbery mod for Grand Theft Auto VI (single-player).** Built for VISE and prepared for supported VODKA / LARP setups.

Rob **8 small banks** and **1 huge one**, then try to get away from police who really hunt you.

This release updates the previous public build **229** to the current player-ready **build 2027-01-01.255**.

## Download and install

**Required**
- Grand Theft Auto VI **1.0.2.1**
- [VISE](https://github.com/letilav0/VISE) **1.2.0 or newer**
- A VISE-enabled launcher folder (including supported VODKA / LARP setups)

**Release asset:** `ZED_MOD.zip`  
**Build:** `2027-01-01.255`  
**SHA-256:** `31b381d7f439c70ce9fd83920553c1688f13b22862d7a9696fe3c8fb981a35ae`

> **Security warning:** Download this ZIP only from the official [ZED MOD GitHub Releases page](https://github.com/lawrencebauda/zedmods/releases). Do not use third-party mirrors, re-uploads, or chat attachments. Verify the SHA-256 before extracting. If it does not match exactly, do not install the file.

1. Install VISE first.
2. Download `ZED_MOD.zip` from the official Releases page and verify its SHA-256 against the value above.
3. Extract the ZIP. It contains `scripts` and `plugins` folders at the top level.
4. Copy the contents of those folders into the matching VISE `scripts` and `plugins` folders. Allow Windows to merge folders and replace older ZED files.
5. Start GTA VI through your VISE-enabled launcher.

You need only the `ZED_MOD.zip` asset. This package contains the mod's scripts, plugin, images, and sounds; it does **not** contain GTA VI game files or replace original game files.

## What's new since build 229

### The Big One and bank systems
- The Big One now uses ZED's own integrated Big Bank system. Its doors, security cards and readers, puzzles, guards, rooms, loot, alarm, and police response are integrated with the shared ZED systems.
- Door and card access rules were refined, including corrected security-card requirements and readers on both sides where needed.
- Rooftop and basement detection and guard behavior were improved. Responding officers can use the elevator to reach the roof.
- The Big One robbery is protected from pushing the game's criminal profile into **Irredeemable**.
- Since build 242, customers, staff, and guards are placed out of sight or behind walls and floors instead of appearing or disappearing directly in view.
- Since build 248, your inactive story partner (Jason or Lucia) is excluded from civilian evacuation and witness detection.

### Police response and pursuits
- Police response and evacuation behavior were refined so officers and their partners can return to their cruisers and leave when a robbery scene ends. Wounded or incapacitated officers are handled more carefully.
- The Big One response escalates when you remain at the bank; officers push into the scene rather than allowing you to camp indefinitely.
- Since build 250, only a cruiser you drive yourself takes crash damage by default. Officer-driven cruisers keep their engine and can continue catching up after a collision. The `cruiser_crash_own_drivers` setting can restore the older behavior.
- At the eight small banks, reaching **5 stars** can bring another cruiser every **30 seconds** if the first chase has not ended. Since build 252, this follow-up group is capped at **3 active cruisers**; a replacement is sent only when one is no longer active.
- Since build 251, fast vehicles travelling at **160 km/h or faster** can receive catch-up support from as far as **500 metres** behind you, with shorter recovery breaks.
- Staring at a cruiser holds it back for only **2 seconds**. Looking away and back does not repeatedly restart that delay.

### Spike strips and drive-by use
- Spike strips are dropped closer to your vehicle, approximately **7–20 metres ahead**, depending on speed and the configured distance limits.
- Since build 253, you can deploy spike strips during a drive-by while your partner is driving and you are shooting from the passenger seat. You can also deploy the stolen TRU cruiser's strips from its passenger seat.
- Since build 254, strips blow tyres out **down to the rim**, rather than only making them flat. This is controlled by `spikes_blow_tyres`.
- Since build 255, only the tyres that actually roll over a strip are damaged, including on other vehicles. Wheel positions are calculated from each vehicle's model size, including lorries and motorcycles, so vehicles can steer around the strip and save wheels that do not cross it.

### Audio and packaging
- Since build 253, security-PC, countdown, alarm, and success sounds follow the player's current location instead of staying tied to the location where the previous vault was drilled.
- The old separate `ZED_Bank.asi` and `ZED_BigBank.asi` files have been consolidated into one **`ZED_DLC.asi`** plugin.
- The player-ready package excludes the development-only debug overlay, ESP tools, and diagnostic logger.

## Updating

Close the game and install the new `scripts` and `plugins` contents over your existing ZED files. Your ZED robbery progress is kept. The package replaces `ZED_Settings.luau), so write down any custom settings before updating and restore them afterwards.

To start the mod's progress from zero, delete `scripts/.data/ZED_DLC.json` in your VISE folder. This resets the mod's inventory, robbery progress, and saved settings; it does not delete your GTA VI save.

## More information

See the [player installation and gameplay guide](https://github.com/lawrencebauda/zedmods/blob/main/INSTALL_RELEASES/README.md) for full controls, settings, safety information, and troubleshooting.

Do not use this alongside another mod that changes the same banks, vaults, alarms, or police response, including the original Bank Heist Mod. They may conflict with the same game entities and interactions.

Adapted from the [Bank Heist Mod by SIEMIPIER](https://github.com/SIEMIPIER/Bank-Heist-Mod) and substantially changed and integrated into ZED MOD - BANK HEIST Enhanced. See the repository's third-party notices for credits and licenses.

© 2027 LAWRENCE BAUDA. All rights reserved. Free for your own single-player game; no re-uploads, selling, or copying of the code.

*An unofficial fan-made mod. Not made, supported, or approved by Rockstar Games or Take-Two Interactive.*
