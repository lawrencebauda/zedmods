# 🎆 ZED MOD - BANK HEIST Enhanced

**A bank robbery mod for Grand Theft Auto VI (single-player).** Built for VISE and prepared for VODKA / LARP setups.

Rob **8 small banks** and **1 huge one**, then try to get away from police who really hunt you.

> 🛡️ **This package contains no GTA VI game files.** It contains only the mod's own scripts, plugin, pictures, and sounds. The cars, characters, props, and animations come from your own copy of the game. No original game file is replaced.

## Install

**You need**
- Grand Theft Auto VI, version **1.0.2.1**
- [VISE](https://github.com/letilav0/VISE), version **1.2.0 or newer**
- A VISE-enabled launcher folder (including supported VODKA / LARP setups)

You do not need to have unlocked Yasmani's shop in the story: the vault kit and the charges are outside, in the trunk of Renzu's car. You need free roam, and **Lucia** to drill.

### The easy way: the installer, build **2027-01-01.316**

1. Install [VISE](https://github.com/letilav0/VISE) first, if you don't have it, and close the game and its launcher.
2. Download **[`ZED_MOD_Setup.exe`](https://github.com/lawrencebauda/zedmods/raw/main/ZED_MOD_Setup.exe)** from the top of this repository.
3. Start it and click through with **Next**. It finds your launcher's folder by itself, keeps your progress and puts an older ZED MOD into `ZED_Backup`.

To remove the mod: Windows settings, **Apps**, **ZED MOD - BANK HEIST Enhanced** (release 1.2: ZED MOD ‑ Enhanced).

Windows may say **"Windows protected your PC"**, because the installer is not signed. Check first that your file is the official one: in PowerShell, `Get-FileHash ZED_MOD_Setup.exe` has to show exactly this SHA-256. If it does not, delete the file.

```text
661ca7400f22cb75c8c1042364827a2624e83f607518046c24e180ac552bfadc
```

### By hand: the player-ready package `ZED_MOD.zip`, release 1.2, build **2027-01-01.316**

**Download only from the official [ZED MOD GitHub Releases page](https://github.com/lawrencebauda/zedmods/releases).** Do not use third-party download sites, mirrors, Discord attachments, or re-uploaded copies. Unofficial copies may contain viruses or other unwanted modifications.

**SHA-256 checksum for `ZED_MOD.zip`:**

```text
release 1.2, build 316:  470eb76b60b981a39e28f0942bc39f273752868a17a81f60b222d01c3cdaa6bb
```

**Virus scan of release 1.2:** [`ZED_MOD.zip` at VirusTotal](https://www.virustotal.com/gui/file/470eb76b60b981a39e28f0942bc39f273752868a17a81f60b222d01c3cdaa6bb)

After downloading, verify that the ZIP's SHA-256 matches the value above. If it does not match exactly, **do not extract or install it**; delete the file and download it again from the official GitHub page.

You do not need to compile anything. The ZIP contains the ready-to-install `scripts` and `plugins` folders. Copy their contents into the matching folders in your VISE installation.

1. **Install VISE first**, if you have not already. Get it from [github.com/letilav0/VISE](https://github.com/letilav0/VISE) and follow its installation steps. ZED MOD cannot run without it.
2. **Find your VISE folder.** It is the folder with vise.ini and the scripts and plugins folders next to your VISE-enabled launcher's executable.
3. Open the extracted `ZED_MOD.zip`. Copy its `scripts` folder contents into your VISE `scripts` folder, and its `plugins` folder contents into your VISE `plugins` folder.
4. If Windows asks whether to merge or replace files, allow it to merge the folders and replace the older ZED files.
5. Start GTA VI through the same VISE-enabled launcher. Load into free roam and move around. Renzu's first message is normally delayed for about **20 seconds** after you start playing.

Your final layout should include:
- plugins/ZED_DLC.asi
- plugins/ZED_Update.asi (only for the notice about a new release; the mod works without it)
- scripts/ZED_DLC.luau
- scripts/lib/ZED_Core/
- scripts/ZED_Images/
- scripts/ZED_Sounds/
- scripts/ZED_Licenses/

Keep VISE's own plugins and libraries. Do not copy the ZIP's `scripts` folder as a nested folder inside `scripts`.

**Updating?** Close the game and repeat the copy steps. Your ZED progress is kept. The package replaces ZED_Settings.luau, however, so write down any custom values you changed before updating and put them back afterwards.

**Updating from release 1.0 (build 229) by hand?** Delete `plugins/ZED_Bank.asi` and `plugins/ZED_BigBank.asi` first. They were replaced by the one `plugins/ZED_DLC.asi`, and the old ones must not run next to it. The installer does this for you.

**Starting over?** Close the game and delete scripts/.data/ZED_DLC.json from your VISE folder. This resets the mod's kit, charges, robbery progress, and saved settings. There is no way back unless you made a backup. Your GTA VI save is not deleted.

**Removing the mod?** Close the game and remove scripts/ZED_DLC.luau, scripts/lib/ZED_Core/, scripts/ZED_Images/, scripts/ZED_Sounds/, scripts/ZED_Licenses/, plugins/ZED_DLC.asi, and plugins/ZED_Update.asi. Do not remove VISE's own files.

⚠️ Do not use this together with another mod that changes the same banks, vaults, alarms, or police response, including the original Bank Heist Mod. They may conflict with the same game entities and interactions.

## What's changed since build 229

The previous [RELEASE build](https://github.com/lawrencebauda/zedmods/releases/tag/RELEASE) was **229**. The current INSTALL_RELEASES folder is **build 2027-01-01.317**, release 1.2 is build 316.

### Big One and bank systems
- The Big One is now handled by ZED's own ZED_BigBank.luau system instead of the earlier adapter approach.
- The Big One's doors, cards, readers, puzzles, guards, rooms, loot, alarm, and police response have been integrated with the shared ZED systems.
- Door and card access was refined, including corrected security-card requirements for specific doors and readers on both sides where needed.
- Rooftop and basement detection and guard behavior were improved. Officers can use the elevator to reach the roof, and the basement remains part of the active response.
- The Big One robbery is protected from pushing the game's criminal profile into **Irredeemable**.
- Build 242 improved how the Big One's customers, staff, and guards appear: they are placed out of sight or behind walls and floors, rather than popping into view or disappearing in front of you.
- Build 248 keeps your inactive story partner (Jason or Lucia) out of civilian evacuation and witness detection.

### Police response and pursuits
- The response flow has been refined so officers and their partners can return to their cruisers and evacuate when a robbery scene ends.
- Officers who are wounded or incapacitated are handled more carefully instead of continuing to receive inappropriate movement orders.
- The Big One response escalates when you stay at the bank. Officers push in rather than allowing you to remain safely camped outside or inside indefinitely.
- Build 250 changed crash behavior: by default, only a cruiser you drive yourself takes crash damage. Officer-driven cruisers keep their engine and can continue catching up after a collision. The `cruiser_crash_own_drivers` setting can restore the older behavior.
- At the eight small banks, reaching **5 stars** can bring another cruiser every **30 seconds**, provided you have not already escaped the first chase. Since build 252, this follow-up group is capped at **3 active cruisers**; another one is sent only when one of those three is no longer active.
- From **160 km/h**, fast vehicles can receive catch-up support from as far as **500 metres** behind you, with shorter recovery breaks.
- Staring at a cruiser holds it back for only **2 seconds**. Briefly looking away and back does not repeatedly restart that delay.
- Spike strips are now placed closer to your vehicle: approximately **7–20 metres ahead**, depending on speed and the configured minimum and maximum distances.

### Performance and packaging
- The VISE settings menu and its Mission, Inventory, Audio, and Controls pages now display **ZED MOD - BANK HEIST Enhanced**. Their internal menu IDs and mod filenames remain unchanged.
- The Big One's setup work is spread across steps to reduce the amount of work done at once.
- Door lookup is indexed, and repeated game-state answers are reused where possible.
- Memory and runtime behavior were improved through the newer builds.
- The old separate ZED_Bank.asi and ZED_BigBank.asi files were consolidated into **one ZED_DLC.asi plugin**.
- The player-ready INSTALL_RELEASES package excludes the development-only debug overlay, ESP tools, and diagnostic logger. Those tools are not merely switched off; their development modules are not included in the player package.

### Build 316: Renzu (new in release 1.2)
- Renzu sits in his black Thrax, parked by the black market. He and the car cannot be hurt, moved, opened or stolen (`renzu`, false = he is not there). His own icon on the map and the minimap comes with his text "Meet me in Little Cuba", blinks, and shows where he is, also when he walks. Until you have the drill it stays at the edge of the minimap when he is far away (`renzu_blip`, `renzu_blip_size`). He fights with his fists only and never fetches a gun (`renzu_only_fists`), as good as the game allows (`renzu_fist_skill`).
- Leave him alone: punch, shoot, bomb or burn him or his car and he gets out and comes after you with his fists. One punch kills you (`renzu_fights`, `renzu_one_punch`). What he says and how long he waits: a row for each line in `renzu_lines`. His voice lines are switched off for now (`renzu_voice = true` brings them back).
- The drill, the breaching charge and the shop for charges are in the trunk of his car now: open it, then take or buy (`shop_in_trunk`). You can open and close it at any time (`renzu_trunk`). While the shop's menu is open, its keys do nothing in the game, so 1 does not take out your phone (`shop_keys_only`). Its glass is bulletproof.

### Build 312 to 316: fixes

- Die or get arrested and the countdown, the drill and the puzzles stop as well.
- A breaching charge costs **$250,000** now, the first one is still free (`breach_price`).
- The Big One no longer lets you in while it is closed, and a closure from an older build no longer counts.
- The song on Renzu's car radio plays without stumbling and no longer jumps from one ear to the other (`renzu_radio_side`).
- The Big One opens again after it was closed. Driving past it used to close it for another 3 days.
- C4 or a breaching charge opens its garage gate, a bank card does too (`big_gate_explosives`).
- Renzu's list stays open when you buy a breaching charge. Leave it to take the charge out of the trunk.
- The sound of his messages no longer jumps from one ear to the other. A message waits while his list is open.
- No spike strips from a TRU cruiser while you are dead or being arrested.

### Build 308 to 311: the Big One fights back (new in release 1.2)
- Only the breaching charge opens the vault. C4 and other explosives no longer do.
- Once the vault is open, officers come down to you right away instead of walking around the bank first (`zone_big_vault_speed`, `zone_big_vault_extra`).
- The red zone reaches **2 miles** if you did not cut the alarm on the roof (`big_red_zone_metres`). You cannot lose your stars inside it. With the alarm cut it is only the bank itself.
- The TRU helicopter: one at a time, the next one 1 minute after you shot it down, then sooner and sooner (`zone_big_helicopter_again`). The police radio is silent while it flies, it called it an unidentified aircraft (`zone_helicopter_radio`).
- Die or get arrested and it is over: the red zone and all TRU units are gone when you are back.
- The TRU helicopter no longer sinks into the ground after a chase.
- The notice "Someone's into trouble" is gone.

### Build 307: the big vault (new in release 1.2)
- The crash in the vault of the Big One: the game has room for 400 things made by mods and missions, and stops when that is full. The mod now reads how full it is, lets a money table or a police car wait, and keeps room for the game. **`plugins/ZED_DLC.asi` has changed: copy it too.**
- Jason and Lucia can both place the breaching charge, also when you switch between them on the way.

### Build 266: star limit, trunk, helicopter, stolen cruiser (new in release 1.2)
- The Big One: never more than 5 stars for **30 minutes** after you first have 5, now held every frame (`big_star_cap`, `big_star_cap_minutes`).
- The Zombix lies in the trunk of a TRU cruiser: open it and take it with the game's own prompt. No notice any more.
- A stolen TRU cruiser drives about like Andrew Node's Thrax: 288 km/h and much stronger acceleration (`cruiser_stolen_speed`, `cruiser_stolen_pull`).
- TRU cruisers are fitted out a moment later and get a missing headlight part, so their lights work, also for you.
- The TRU helicopter always has its searchlight part, its pilot aims it at you; a fallen gunner is replaced after 30 seconds (`zone_big_helicopter_gunner_again`).
- The notice about the security card comes the first time you step into the elevator, once per visit.

### Build 265: alarm, guards and lights (new in release 1.2)
- The Big One: ramming, kicking or blowing open any of its doors rings the bank's own alarm, from the roof as well, and every blast at the vault rings it again. Also with the alarm box cut (`big_doors_ring`, `big_cut_keeps_quiet`).
- Guards who see you where you may not be follow the game's own orders: alert, and investigating where you are (`guard_native`). On the roof you have at least 12 seconds (`guard_roof_warning`), and the mod looks for a voice line the game lets them say.
- TRU drivers switch their headlights on at night by themselves, like every driver of the game; the TRU helicopter uses its searchlight after dark (`zone_helicopter_searchlight`).

### Build 264: the open vault (new in release 1.2)
- The Big One: as soon as the vault door is blown open the TRU pushes much faster. More officers come at once, up to 5 sprint down to you at the same time, and it gets harder twice as fast. Settings: `zone_big_vault_push` (off = false), `_level`, `_speed`, `_extra`, `_officers`.

### Build 263: handling (new in release 1.2)
- In a chase your car is pressed onto the road, so it no longer floats and drifts (`player_car_grip`, 0 = off).
- TRU cruisers have police cargo in the trunk and a **Zombix**: stand behind a parked one with nobody at the wheel and use SEARCH THE TRUNK, once per car (`cruiser_trunk_cargo`, `cruiser_trunk_zombix`).
- A stolen TRU cruiser is never faster than the game's own top speed for it with its mod shop parts (`cruiser_stolen_speed`).

### Build 262: bug fixes (new in release 1.2)
- The Big One: one press takes a whole pile again and a bag holds $140,000, so you no longer get a second bag after a few bundles. **`plugins/ZED_DLC.asi` has changed: copy it too.**
- Chases: cruisers beside you keep clear of your car between two PIT attempts, they no longer push it sideways all the time.
- The TRU helicopter has the police version of the game and counts as police.

### Build 261: balance (new in release 1.2)
- A stolen TRU cruiser gets the best performance parts of the game's own mod shop (engine, gearbox, intake, handling, tire grip). Its former officers no longer get back in and push your partner out.
- The Big One: at most **5 stars**, until you have had 5 for 15 minutes; then the game decides (`big_star_cap`, `big_star_cap_minutes`).
- Its helicopter stays about 40 m behind you or circles around you, no longer straight above you.

### Build 260: stolen cruisers (new in release 1.2)
- A TRU cruiser you steal is as fast as an ordinary Buffalo now. It stays bulletproof and keeps its spike strips (`cruiser_stolen_nerf`, `cruiser_stolen_power`).

### Build 259: switching characters in a chase (new in release 1.2)
- Switch between Jason and Lucia and the police stay: cruisers, officers and helicopter go on after the one you are now. Switching inside the big bank no longer resets the robbery.

### Build 258: no free money in the big vault (new in release 1.2)
- A money table is no longer refilled with bundles you have already taken.

### Build 257: the big bank closes behind you (new in release 1.2)
- Once you have robbed it, or its alarm has rung, and you are more than 150 metres away, the big bank is closed for 3 game days. Nobody and nothing is loaded back in; the police, the red zone and the chase go on.
- Settings: `big_closed_days`, `big_close_distance`, `big_close_alarm`.

### Build 256: steadier big bank (new in release 1.2)
- The vault money, people, cards and police of the mod stay under a common limit; a table that does not fit fills as soon as there is room. You get the same money.
- If the game went down while the vault money was being placed, fewer bundles lie there at once from the next start on.
- New switch **Low-spec PC** in VISE's menu (`low_spec`): one money table at a time.
- The money upstairs is only there once its vault has been opened, and a key card that did not appear is tried again.
- Adapted from Bank Heist Mod v1.1.6 by SIEMIPIER.

### Build 251–255 pursuit and gameplay refinements
- Build 254 made spike strips stronger: tyres **blow out down to the rim** instead of only going flat (`spikes_blow_tyres`).
- Build 255: only the tyres that actually roll over a strip blow out, for other cars as well, so they can steer around yours. Wheel positions are calculated from each vehicle's model size, including lorries and motorcycles.
- Build 251 improved police support against very fast vehicles, with catch-up support from as far as **500 metres** when you are travelling at **160 km/h or faster**.
- Build 251 brought the spike-strip drop point closer: approximately **7–20 metres ahead**, adjusted according to your speed.
- Build 251 limited how long staring at a cruiser can hold it back to **2 seconds**.
- Build 252 capped the small-bank five-star follow-up response at **3 active cruisers**. A replacement is sent only when one of those units is no longer active.
- Build 253 fixed spatial audio positioning. The security-PC, countdown, alarm, and success sounds now follow the player's current location instead of remaining tied to the place where the previous vault was drilled.
- Build 253 improved drive-by support: spike strips can be used while your partner is driving and you are shooting from the passenger seat. If you are riding in a stolen TRU cruiser, you can also deploy that cruiser's spike strips from the passenger seat.

## What's in it

### 🔧 Get the gear
Renzu has a vault kit for you. About 20 seconds after you start playing he writes to you, and his icon shows you the way. The starter kit comes with **2 drill charges**. It lies in the trunk of **Renzu**'s black Thrax, parked outside the shop: open the trunk (it is in the front of the car) and take it. You buy more charges out of the same trunk. A breaching charge, the free one as well, lies in the trunk too:

| Item | Price |
| :--- | ---: |
| 2 drill charges | $2,500 |
| 4 drill charges | $4,800 |
| 8 drill charges | $9,000 |
| Breaching charge for the Big One | $250,000, the first one is free |

Each small-bank vault uses one drill charge. The Big One requires a breaching charge. If you cannot pick up the kit, make sure your hands are not full of two bags.

### 🏦 Rob the eight small banks
- Rob the game's small-bank vaults without waiting for a Securicar event.
- Use the security PC to disable the cameras and gain **80 seconds** before the alarm by default.
- Drill the vault, collect the cash, and escape.
- Customers, tellers, guards, and witnesses react to what happens.
- Your inactive story partner (Jason or Lucia) is not treated as a customer or a witness, and is not evacuated with the crowd.
- A red zone stays around the robbery scene for **5 minutes** by default.
- You can rob the same bank again after its **5-minute** cooldown.
- A clean getaway without a wanted level contributes to the game's **Professional** criminal-profile progress.

Only **Lucia** can drill with the default settings.

### 🏛️ The Big One
The **Sinfrontera National Bank** is a much larger robbery, with guards, security systems, card access, a server room, and a vault in the basement.

- Find the security card to open many of the locked doors.
- Customers, staff, and guards are placed out of sight or behind walls and floors, so they do not pop into view or disappear while you are looking at them.
- Reach the roof and work through the alarm-control puzzle.
- Find the blank card and prepare the server card at the bank's computer.
- Reach the server room and deal with the security recordings.
- Make your way through the restricted areas to the basement vault.
- Place the breaching charge, get clear, collect the loot, and escape.

The Big One uses code, wiring, and mirror/camera puzzles. Guards can detect you in restricted areas, and forcing doors can trigger the alarm. Its preparation timer is **3 minutes** after the rooftop alarm is disabled; its red zone lasts **10 minutes** by default. After a robbery, the bank stays closed for **3 in-game days**.

### 🚔 Tactical Response Unit
The mod adds its own **Tactical Response Unit (TRU)** on top of the game's police.

- At a small bank, the response can include up to **4 fast cruisers** and a black helicopter.
- The Big One brings a tougher response, with additional officers, up to **6 cruisers in a chase**, and a helicopter with **2 snipers**.
- The officers use the game's detection and combat behavior. They must see or investigate you rather than simply knowing your position from anywhere.
- Cruisers can ram you, attempt PIT manoeuvres, and deploy spike strips.
- Officers on foot can throw flash grenades toward places where they have seen you.
- At the Big One, officers can open certain locked doors, use the elevator to reach the roof, and patrol the basement.
- The Big One response becomes more difficult the longer you remain inside. Officers improve their aim and pressure, and more units join the fight.
- The Big One helicopter can follow you in a vehicle chase and may return after it is shot down.
- You can escape. At small banks, reinforcements stop once the wanted level is cleared. At the Big One, the extended hunt continues until you lose your stars.

**Cruiser durability:** their vehicles are resistant to bullets. By default, a collision damages only a TRU cruiser you drive yourself. A cruiser driven by its own officer keeps its engine and can continue catching up after a collision. Set `cruiser_crash_own_drivers = true` to restore the older crash-damage behavior.

**Steal a TRU cruiser:** its spike strips become available to you. Press **B** to deploy one. Each cruiser carries **3** by default.

### 🎬 Made to fit the game
The mod uses the game's own cars, characters, props, animations, notifications, and interaction prompts wherever possible. It is designed to feel like an extension of the game, not a separate map or multiplayer mode.

## Controls

These are the default bindings. The controls page in the VISE menu lets you rebind the supported actions.

| Action | Keyboard | Controller |
| :--- | :--- | :--- |
| Yasmani's desk / security PC | **E** | **Y** |
| Renzu's trunk, open and close | **F** | **Y** |
| In the open trunk: take the drill, the shop | **E** | **D-pad right** |
| Drill (hold) | **F** | **Y** |
| Stop drilling | **X**, **Backspace**, or move away | **B** |
| The shop's choices | **1**, **2**, **3**, **4** | **A**, **X**, **Y**, **RB** |
| Leave shop or puzzle | **Backspace** | **B** |
| Code puzzle | Arrow keys, **Enter** | D-pad, **A** |
| Wire and mirror puzzles | **W A S D**, **Enter** | D-pad, **A** |
| Deploy a spike strip in a stolen TRU cruiser | **B** | Set pad_spikes |

Some actions share default controller buttons. Use the Controls page to choose a layout that works for you. The controller spike-strip binding is blank by default.

**Big One extras**
- **F10:** cycle language (English, German, French, Spanish).
- **F11:** turn vault music on or off.
- **F12:** cycle the selected vault music track.

No music for the vault is included. To use your own, place files you own or are licensed to use in scripts/ZED_Sounds/ named vault_song.wav, vault_song_2.wav, vault_song_3.wav, and vault_song_4.wav. Music is off by default.

## Settings

**In the game:** open VISE's menu with **Insert** (on older installs **F4**), then go to *Extensions & Custom Menus* > **ZED MOD - BANK HEIST Enhanced** (in release 1.2 it is still called ZED MOD ‑ Enhanced).

The menu is separated into categories:
- **Mission:** skip the VCIA Takedown story check if your save has already passed it but the mod does not recognize it.
- **Inventory:** give yourself the vault kit or return it to where you took it from; complete the first mission at once, which unlocks the big bank; reset your mission progress to play the missions again (Renzu writes to you again and the vault kit lies in his trunk again; select it twice); or delete your whole inventory of this mod (drill, drill charges, breaching charges, bank key cards; select it twice, there is no way back).
- **Audio:** adjust the mod's sound volumes.
- **Controls:** rebind the drill, ring movement, stop, and interaction inputs for keyboard or controller.

**In a file:** scripts/lib/ZED_Core/ZED_Settings.luau. Close the game before editing and keep a backup. The file contains the mod's advanced settings. Common values include:

| Setting | Default | What it does |
| :--- | ---: | :--- |
| heist_seconds | 80 | Seconds until the small-bank alarm after using the PC |
| big_heist_seconds | 180 | Big One preparation time after cutting the rooftop alarm |
| red_zone_seconds | 300 | Small-bank red-zone duration in seconds |
| big_red_zone_seconds | 600 | Big One red-zone duration in seconds |
| big_red_zone_metres | 3219 | Big One red-zone size in metres (3219 = 2 miles), when its alarm was not cut |
| drill_seconds | 15 | Time required to drill a vault |
| drill_minigame | false | Set to true to enable the drilling minigame |
| robbery_cooldown_seconds | 300 | Cooldown before robbing the same bank again |
| zone_cruisers_max | 4 | Maximum cruisers at a small-bank scene |
| zone_return_cruisers | 3 | Maximum active follow-up cruisers after reaching five stars at a small bank |
| zone_return_seconds | 30 | Seconds between follow-up cruiser requests |
| zone_helicopter_enabled | true | Enable or disable the response helicopter |
| zone_fast_from | 160 | Speed threshold for fast-car catch-up support, in km/h |
| zone_fast_distance | 500 | Maximum fast-car catch-up distance, in metres |
| cruiser_crash_damage | 1.0 | Crash-damage multiplier for a TRU cruiser you drive yourself |
| cruiser_crash_own_drivers | false | Set to true to let collisions damage officer-driven TRU cruisers too, restoring the older behavior |

The settings file also contains options for ramming, PIT manoeuvres, spike strips, flash grenades, officer behavior, Big One escalation, sounds, and performance.

## Is it safe for my game and my saves?

- **It does not replace GTA VI game files.** Everything belonging to ZED MOD is installed in your VISE folders.
- **The mod's own progress is separate** and is stored in scripts/.data/ZED_DLC.json.
- Removing the mod does not delete your GTA VI save.
- Normal game consequences, such as money you keep after a robbery, are still part of your game save when you save the game.
- As with any mod, keep backups of important saves.

## Help

<details>
<summary><b>Nothing happens in the game</b></summary>

- Check that VISE 1.2.0 or newer is installed.
- Check that your GTA VI version is 1.0.2.1.
- Confirm that ZED_DLC.luau is directly inside the VISE scripts folder.
- Confirm that ZED_DLC.asi is inside the VISE plugins folder.
- Check scripts/ZED_Licenses/BUILD.txt to see which build is installed.
- Start the game through the VISE-enabled launcher and enter free roam. Renzu's first message is delayed until you are playing.

</details>

<details>
<summary><b>I can't get the drill</b></summary>

Wait for Renzu's two messages, then follow his icon to the black Thrax outside the black market. Open the trunk first (**F** / **Y**), it is in the front of the car. Then take the drill with **E** / **D-pad right**. No message? Walk a few steps, he only writes while you are really playing.

If the drill is there but you cannot pick it up, make sure you are not holding two bags. Put one down and try again.

</details>

<details>
<summary><b>I can't drill a vault</b></summary>

- Use **Lucia** with the default settings.
- Make sure you have the drill and at least one charge.
- The same bank has a five-minute cooldown after a robbery.
- Check the prompt; a grey prompt generally means a requirement is missing or the interaction is unavailable.

</details>

<details>
<summary><b>The Big One doors or puzzles are not working</b></summary>

Make sure you copied the whole scripts/lib/ZED_Core/ folder. The Big One is made up of multiple required modules. Do not mix the current plugin with the older split plugins.

</details>

<details>
<summary><b>The game runs slower than before</b></summary>

Try lowering zone_cruisers_max and setting zone_helicopter_enabled = false in ZED_Settings.luau. The Big One naturally has more guards, doors, props, and police activity than a small-bank robbery.

</details>

<details>
<summary><b>I found a bug</b></summary>

1. Close the game first.
2. Open an [issue](https://github.com/lawrencebauda/zedmods/issues).
3. Explain what you were doing and what went wrong.
4. Include your build number from scripts/ZED_Licenses/BUILD.txt.
5. Attach vise.log from your VISE folder if possible. Check it first because it may contain local file paths.

</details>

## Credits

This mod is adapted from the **[Bank Heist Mod by SIEMIPIER](https://github.com/SIEMIPIER/Bank-Heist-Mod)** and has been changed and integrated into ZED MOD.

- **[sanjooo-wav](https://github.com/sanjooo-wav):** hand-coded drill pickup animation.
- **[VISE](https://github.com/letilav0/VISE):** script extender and runtime.
- **[Kerosene](https://github.com/ACDevkit/Kerosene):** reference data; not required to run the mod.
- **[Inter](https://github.com/rsms/inter):** typeface used in Renzu's messages.

Third-party license details are included in scripts/ZED_Licenses/THIRD-PARTY-NOTICES.txt.

© 2027 LAWRENCE BAUDA. All rights reserved. Free for use in your own single-player game. **No re-uploads, no selling, no copying of the code, and no publishing modified versions.** You may customize the settings, text, and sounds for your own use. Read scripts/ZED_Licenses/LICENSE.txt for the complete terms.

**Want to share it?** Please share the [repository link](https://github.com/lawrencebauda/zedmods), not the files.

---

*An unofficial fan-made mod. Not made, supported, or approved by Rockstar Games or Take-Two Interactive.*
