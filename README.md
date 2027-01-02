![ZED MOD - BANK HEIST Enhanced: Lucia shoots at a TRU cruiser that has just dropped a spike strip](docs/media/banner.jpg)

# ZED MOD - BANK HEIST Enhanced

**A bank robbery mod for Grand Theft Auto VI (single-player), built on [VISE](https://github.com/letilav0/VISE).** Get a drill from Renzu, rob eight small banks and one huge one, and get past police who really hunt you.

### [⬇ Download release 1.2](https://github.com/lawrencebauda/zedmods/releases/latest) · [Guide to 1.2](docs/README_RELEASE_1.2.md) · [What's new](CHANGELOG.md)

![A chase with the Tactical Response Unit: through a roadblock, a spike strip, a shootout side by side](docs/media/chase.webp)

- **Eight small banks:** buy time at the security PC, drill the vault and be gone before the alarm rings.
- **The Big One:** guards, key cards, puzzles, 102 doors and a vault that only a breaching charge opens.
- **The Tactical Response Unit:** cruisers that ram you and drop spike strips, officers who search for you, snipers in a helicopter. They don't cheat, and you can always escape.
- **Renzu:** sells you everything out of the trunk of his black Thrax. Don't touch his car.
- **Made with the game itself:** its own animations, cars, prompts and notices. No game files are included, and none of yours are replaced.

> **There is an Easter egg.** Your very first bank robbery is not like the others. We won't tell you why.

**Players:** [Install](#install) · [How to play](#how-to-play) · [Police](#police) · [Controls](#controls) · [Settings](#settings) · [Known issues](#known-issues) · [Compared with the original](#compared-with-the-bank-heist-mod-by-siemipier)

**Developers:** [Two versions](#two-versions-of-the-mod) · [Making a release](#making-a-release) · [Files](#files) · [Found a bug?](#found-a-bug) · [License](#license) · [Credit](#credit)

## Install
**You need:** Windows, GTA VI **1.0.2.1** and [VISE](https://github.com/letilav0/VISE) **1.2.0 or newer**, installed and working. Don't use it together with another mod that changes the same banks, such as the original Bank Heist Mod.

> **Download only from this repository and its [releases page](https://github.com/lawrencebauda/zedmods/releases).** Copies on other sites, mirrors or Discord may be changed or contain malware.

### The easy way: the installer

1. Close the game and its launcher.
2. Download **[`ZED_MOD_Setup.exe`](https://github.com/lawrencebauda/zedmods/releases/download/RELEASE_1.2/ZED_MOD_Setup.exe)**.
3. Start it and click through with **Next**. It finds your launcher's folder by itself, keeps your progress and puts an older ZED MOD into `ZED_Backup`.
4. Start the game and walk a few steps. About 20 seconds later somebody writes to you.

Windows may say **"Windows protected your PC"**, because the installer is not signed. [Check your file](#check-your-download) before you go on.

### By hand, with the ZIP

1. Close the game and its launcher, and download **[`ZED_MOD.zip`](https://github.com/lawrencebauda/zedmods/releases/download/RELEASE_1.2/ZED_MOD.zip)**.
2. Find your launcher's folder: `vise.ini`, a `scripts` folder and a `plugins` folder are in it.
3. Copy everything inside the ZIP's `scripts` into `scripts`, and everything inside `plugins` into `plugins`. Choose **Replace** if Windows asks.

### Check your download
In PowerShell, in the folder with the file: `Get-FileHash ZED_MOD_Setup.exe` or `Get-FileHash ZED_MOD.zip`. It has to show exactly this (in capital letters). If not, delete the file and download it again from here.

```text
release 1.2, build 2027-01-01.316
ZED_MOD_Setup.exe  661ca7400f22cb75c8c1042364827a2624e83f607518046c24e180ac552bfadc
ZED_MOD.zip        470eb76b60b981a39e28f0942bc39f273752868a17a81f60b222d01c3cdaa6bb
```

**Virus scan:** [`ZED_MOD.zip` at VirusTotal](https://www.virustotal.com/gui/file/470eb76b60b981a39e28f0942bc39f273752868a17a81f60b222d01c3cdaa6bb)

### Update, start over, remove

- **Update:** install the new version the same way. Your progress is kept, but `ZED_Settings.luau` is replaced, so write down your own numbers first.
- **Play the missions again, or empty your inventory:** in the mod's menu under *Inventory*. Select **Reset mission progress** or **Delete my whole inventory** twice.
- **Start from zero:** close the game and delete `scripts\.data\ZED_DLC.json` in your launcher's folder. That deletes your drill, all charges, your progress and the settings you changed in the menu. **There is no way back** without a copy. Your GTA VI save is not touched.
- **Remove:** Windows settings, **Apps**, **ZED MOD - BANK HEIST Enhanced** (release 1.2: ZED MOD ‑ Enhanced). Installed by hand: see [Uninstall](docs/README_RELEASE_1.2.md#uninstall).

<details>
<summary>Updating by hand from release 1.0 or older (files named <code>ZED_Bank</code>)</summary>

The installer does this for you. By hand, delete these first, or parts of the mod run twice:

- `scripts/ZED_Bank.luau`
- `plugins/ZED_Bank.asi` and `plugins/ZED_BigBank.asi` (also when you come from release 1.0)
- `scripts/ZED_Bank_images/` and `scripts/ZED_Bank_sounds/` (move your own `vault_song*.wav` to `scripts/ZED_Sounds/`)
- `scripts/lib/ZED_Core/` and `scripts/lib/ZED_Bank_*.luau`

Keep `scripts/.data/ZED_Bank.json`, that is your progress.
</details>

## How to play

### 1. Meet Renzu
About 20 seconds after you first move, somebody you don't know writes to you. Follow the icon on the minimap to Little Cuba. **Renzu** sits there in his black Thrax. Open its trunk, which is in the front of the car, and take the drill. You don't need to have unlocked Yasmani's shop in the story.

| From Renzu's trunk | Price |
| :--- | :--- |
| The drill with 2 charges | Free |
| 2 / 4 / 8 drill charges | $2,500 / $4,800 / $9,000 |
| Breaching charge for the Big One | $250,000, the first one is free once he offers it |

Every small vault costs one drill charge. With two bags in your hands you can't take the drill, put one down first.

**Don't touch him or his car.** He gets out, he is faster than you think, and one punch is enough.

### 2. Rob a small bank
Only **Lucia** can drill.

1. **Security PC (optional):** 4 seconds there switch off the cameras and give you 80 seconds until the alarm.
2. **Vault:** hold the drill key for about 15 seconds. Let go to pause, move to stop. Your progress stays.
3. **Take the money and leave.** You can rob the same vault again after 5 minutes.
4. **Clean getaway:** get away without any wanted level and the game's criminal profile gives you 3 points toward "Professional".

| What happens | Result |
| :--- | :--- |
| You skip the PC | The alarm rings soon after you start drilling, with 4 stars |
| The time runs out and you are inside | Alarm, police and 4 stars |
| The time runs out and you are already gone | Alarm and police at the bank, but no stars for you |
| You walk into the red zone | 4 stars |
| Somebody is about to report you | Stop them, or the alarm rings early |

When the alarm rings, customers run and tellers run or duck. Guards who see you fight you, the others go and look where the alarm came from.

### 3. Rob the Big One
The Sinfrontera National Bank has guards, cameras, 102 doors and a vault in the basement. You need a breaching charge out of Renzu's trunk. He offers it once you have shown what you can do.

1. Find the **security card**. It opens most locked doors. Both cards glow in the game's Focus view.
2. **Cut the alarm** on the roof. That gives you 3 minutes. Then it goes off anyway, without siren, but guards and our officers come after you, and you get stars if you are still at the bank.
3. Find the **blank card** and turn it into a **server card** at the PC.
4. **Wipe the recordings** in the server room.
5. Place the charge on the vault door (Jason or Lucia), run, take the money and get away.

- Each of the three puzzles gives you 3 tries. Taking damage closes the card puzzle, and so does walking away from the PC.
- In restricted rooms every guard who sees you turns to you. One walks up and warns you before he calls it in, with less time at every warning.
- For everything else only a real witness of the game counts, as at the small banks. Stop them and the alarm stays silent.
- You can also use the Snap Gun or kick doors in, but on most doors kicking sets off the alarm. One door has its own **BREACH** prompt.
- With any bank card the garage door is unlocked. It stays shut until you use its switch. C4 opens it too.
- Blowing the last door before the vault open sets off the alarm at once.
- Its red zone reaches **2 miles** if you did not cut the alarm on the roof; with the alarm cut it is only the bank itself. It stays for 10 minutes, or longer while you are wanted in it. You cannot lose your stars inside it: get out of the circle to lose them. Once it is gone, they stay as long as you are within 300 metres of the bank.
- Only the breaching charge opens the vault, other explosives do not. Once it is open, the police come down to you much faster.
- One press takes a whole pile of money, and a bag holds $140,000.
- You have at most 5 stars for the first 30 minutes after you reach them.
- If you die or get arrested, it is over: the countdown, the red zone, our officers, cruisers and the helicopter are gone when you are back. The same at the small banks.
- Once you are away, the bank is **closed for 3 game days**: nobody in it, no cards, no money. That also goes when only its alarm rang. The police chase goes on.

## Police
On top of the game's own police, the mod sends its **Tactical Response Unit** (TRU). The code calls them DQ or death squad.

![Three black TRU cruisers behind Jason and Lucia](docs/media/tru_cruisers.jpg)

- **They don't cheat.** What guards and the helicopter see, and how our officers fight, search and go in, is the game's own AI.
- **At a bank:** up to 4 fast cruisers with tactical officers, and a black helicopter.
- **Cruisers:** bullets don't stop them, and with their own driver crashes don't either: they catch up again after a bump. Crashes only damage one that you drive yourself. One that ends up on its roof is out of it, and its officers go on on foot.
- **In a chase** they ram you, spin you out (PIT) and drop spike strips in front of you. They catch up out of your sight, but you can escape: no help beyond 300 metres (500 when you drive a really fast car), and only 15 seconds at a time.
- **At the 8 small banks they come back at 5 stars:** if you have not lost the first chase, one new cruiser comes after you every 30 seconds until all your stars are gone.
- **On foot** they throw flash grenades at where they see you, or have just seen you.
- **Steal one of their cruisers:** it is bulletproof, has the best parts of the game's mod shop and reaches 288 km/h. Press **B** to deploy its spike strips, 3 per car. A Zombix lies in its trunk.
- **Switch between Jason and Lucia** in a chase and they go on after the one you are now.
- **They never appear in front of you,** only where your camera isn't looking.
- **When your stars are gone,** they walk back to their cars and drive away.

![On bare rims after a spike strip, sparks flying](docs/media/blown_tyres.jpg)

**At the Big One it gets harder:**
- After its alarm, our officers **stay after you until all your stars are gone**, wherever you go, together with the game's own police.
- **The longer you stay inside, the harder it gets.** Every 45 seconds our officers aim better, push harder and are replaced faster, and one more joins them. There are 4 levels.
- Every officer who falls or is knocked out is replaced after 60 seconds, later after 12. If you outrun them, others join in near you.
- **Locked doors don't stop them.** Officers, and the bank's guards after the alarm, open them and walk through. You can slip in behind them.
- **Two officers patrol the basement** around the vault as long as they don't see you.
- **On the roof** you are not safe: after 10 seconds they come up with the elevator.
- **Its helicopter** comes 15 seconds after the alarm with two snipers, follows you in a chase, and comes back 1 minute after you shot it down, sooner every time (down to 12 seconds). Never more than one at once. Its icon shows only while it is after you.
- **In a chase away from the bank** no new cruiser comes while 6 are after you, and only one every 30 seconds. Back at the bank it is as before.
- Up to three carry an **FF-50 sniper rifle** with one shot every 2 seconds. They always show on your minimap, and you can take their rifle.
- The other officers show on your minimap while they are **inside the bank**, and all of them as soon as you are in a car.

![Side by side with a TRU cruiser, the officer leans out of the window](docs/media/side_by_side.jpg)

## Controls
| Action | Keyboard | Controller |
| :--- | :--- | :--- |
| Security PC | E | Y |
| Renzu's trunk, open and close | F | Y |
| In the open trunk: take the drill, the shop | E | D-pad right |
| Drill (hold) | F | Y |
| Stop drilling | X, Backspace, or move | B |
| Deploy a spike strip (in a stolen TRU cruiser) | B | set `pad_spikes` |
| The shop's list (hold) | 1, 2, 3, 4, Backspace to leave | A, X, Y, RB, B |
| Puzzle: find the code | Arrow keys, Enter, Backspace to leave | D-pad, A, B |
| Puzzles: wires, mirrors | W A S D, Enter, Backspace to leave | D-pad, A, B |
| Big One: language / vault music / next song | F10 / F11 / F12 | |
| Testing version: menu with a switch for every label | Numpad +, then Numpad 8 2 4 6 5 | |
| Testing version: write the x, y, z numbers to the log | Numpad * | |
| Testing version: write everything about the vehicle you sit in to the log (on foot beside Renzu: his) | Numpad 1 (Num Lock on) | |

Vault music is off and no song for the vault is included. Put your own `vault_song.wav` into `scripts/ZED_Sounds/`.

## Settings
- **In the game:** VISE's menu (Insert, on older installs F4) > Extensions & Custom Menus > **ZED MOD - BANK HEIST Enhanced** (in release 1.2 it is still called ZED MOD ‑ Enhanced). The volume of the drill, the PC and the code puzzle is there too.
- **In the file:** `scripts/lib/ZED_Core/ZED_Settings.luau`. A change works as soon as you save. The file has no explanations in the playing version; every setting is explained in [the one of `DEVELOPMENT`](https://github.com/lawrencebauda/zedmods/blob/main/DEVELOPMENT/scripts/lib/ZED_Core/ZED_Settings.luau).
- **Texts:** every notice is in `ZED_Notice.luau` and every prompt in `ZED_Prompts.luau`, both in the same folder. `faded = true` makes a prompt grey, pressing it does nothing.
- **Sounds:** in `scripts/ZED_Sounds/`. Put another file there under the same name to change one.

| Setting | Default | What it does |
| :--- | :--- | :--- |
| `heist_seconds` | 80 | Seconds until the alarm after you used the PC |
| `big_heist_seconds` | 180 | The same at the Big One, after you cut the alarm on the roof |
| `red_zone_seconds` / `big_red_zone_seconds` | 300 / 600 | How long the red zone stays: small banks / Big One |
| `big_red_zone_metres` | 3219 | Big One: how far its red zone reaches, in metres (3219 = 2 miles), when its alarm was not cut |
| `drill_seconds` | 15 | How long a vault takes |
| `drill_minigame` | false | true = drill with a minigame |
| `robbery_cooldown_seconds` | 300 | Until you can rob the same vault again |
| `zone_cruisers_max` | 4 | Most cruisers at a bank |
| `zone_helicopter_enabled` | true | Police helicopter |
| `breach_price` | 250000 | What another breaching charge costs (the first one is free) |
| `big_closed_days` / `big_close_alarm` | 3 / true | Big One: days in the game it stays closed after a robbery; false = its alarm alone does not close it |
| `update_notice` | true | The game's own notice when a newer release is on GitHub, once per start; false = the mod never goes online |
| `low_spec` | false | For a slow PC, or when the game crashes in the big vault: its money comes one table at a time (also in VISE's menu: **Low-spec PC**) |

<details>
<summary><b>All the other settings</b> (Renzu, the police, the Big One)</summary>

| Setting | Default | What it does |
| :--- | :--- | :--- |
| `strength_cruiser` / `cruiser_crash_damage` | 1.0 / 1.0 | How much a cruiser takes that you drive, and how much a crash costs it |
| `big_gate_explosives` | true | Big One: a sticky bomb (C4) or breaching charge opens the garage gate as well; false = only a bank card does |
| `big_doors_ring` / `big_cut_keeps_quiet` | true / false | Big One: any forced door and every blast at the vault ring the bank's own alarm; `big_cut_keeps_quiet` = true keeps them silent once the box on the roof is cut |
| `guard_native` | true | Big One: guards in restricted rooms follow the game's own orders instead of the mod's |
| `guard_roof_warning` | 12 | Big One, roof: seconds from a guard's warning to the alarm, at least |
| `zone_helicopter_searchlight` | true | Our helicopter uses its own searchlight after dark |
| `zone_big_vault_push` | true | Big One: with the vault open our police push faster. `zone_big_vault_level` 2 (at least this level at once), `_speed` 3 (times as fast), `_extra` 4 (more officers), `_officers` 5 (push down at the same time) |
| `big_bag` / `big_bag_max` | true / 140000 | Big One: one press takes a whole pile, and this many dollars fit into one bag |
| `zone_helicopter_police` | true | Our helicopter is the police version and the police leave it alone |
| `big_star_cap` / `big_star_cap_minutes` | 5 / 30 | Big One: at most this many stars, until you have had that many for this many minutes. 0 = no limit |
| `player_car_grip` | 0.8 | Your car in a chase is pressed onto the road so that it does not drift. 0 = off, up to 2 |
| `cruiser_stolen_speed` / `cruiser_stolen_pull` | 288 / 1.1 | A cruiser you steal drives about like Andrew Node's Thrax: top speed in km/h and extra pull. Speed 0 = the game's own for this car |
| `shop_keys_only` | true | While the shop's menu is open, its keys do nothing in the game (no phone on 1) |
| `shop_in_trunk` | true | The drill, the shop and the breaching charge are in Renzu's trunk; false = at Yasmani's counter |
| `renzu` | true | Renzu sits in his parked Thrax by the black market; neither can be hurt, moved or stolen |
| `renzu_blip` / `renzu_blip_size` | true / 1.0 | His icon on the map and the minimap, it goes along with him; how big it is (0.5 to 2) |
| `renzu_blip_after_text` | true | His icon only comes once "Meet me in Little Cuba" popped up; false = from the start |
| `renzu_blip_until_drill` | true | Until you have the drill his icon stays at the edge of the minimap, however far away he is; false = only when he is near |
| `renzu_blip_near` | 40.0 | Once you have the drill: his icon is on the minimap only this close to him (metres), further away only on the big map; 0 = at the edge up to about 300 m |
| `renzu_blip_blink` / `renzu_blip_blink_speed` | 6.0 / 0.35 | So many seconds his icon blinks when it appears (0 = not at all); how long it is on and off |
| `renzu_first_unknown` | true | His first two text messages come from "Unknown", with a question mark as his picture; false = his own name and picture |
| `renzu_second_words` | "Meet me in Little Cuba" | His second message, as soon as the first one has faded ("" = none) |
| `renzu_blip_world` | false | true = the icon also hangs over him in the world |
| `renzu_car_height` | 0.0 | Metres his car stands higher (+) or lower (-) than its springs hold it |
| `renzu_only_fists` | true | He never runs to a gun on the ground and never holds one |
| `renzu_fist_skill` | 1.0 | How good and how strong he is with his fists, 0 to 1; 1 = the best the game knows |
| `renzu_her_moves` | true | He knows the punches, kicks and grapples your character knows; false = those of people on the street |
| `renzu_chase_speed` | 3.0 | How he comes after you: 1 walks, 2 runs, 3 sprints |
| `renzu_stands` | true | Nothing knocks him down; false = he can fall, and gets up by himself |
| `renzu_fights` / `renzu_one_punch` / `renzu_trunk` | true / true / true | Attack him or his car and he comes after you with his fists; one punch that lands kills, one you dodge does not; his trunk can be opened |
| `renzu_lines` | 2 rows | One row for each voice line: its scenario, recording, subtitle, length, volume, how far you hear it (`near` = full, `far` = nothing any more), `delay` before it, and when he gets out (`get_out`) and comes after you (`chase`), counted from that line |
| `renzu_native_voice` | false | The voice the game itself gives him; false = he only says the lines in `renzu_lines` |
| `renzu_shown_name` | "RENZU" | The name the game shows when you look at him (right click); "" = the game's own ("DJ") |
| `renzu_name_color` | "~r~" | His name in the subtitle: "~r~" = red, "" = white |
| `renzu_radio` / `renzu_radio_volume` | true / 0.7 | A song plays in his car while you are near, each time from another place of it; how loud (0 to 4) |
| `renzu_radio_side` | 0.5 | How far the music goes to the left or right when the car is beside you: 0 = always in the middle, 1 = wholly |
| `renzu_radio_near` / `renzu_radio_far` / `renzu_radio_rest` | 3 / 35 / 60 | Metres up to which it is loudest, metres from which nothing is heard, seconds of the song left at least where it begins |
| `renzu_voice` / `renzu_voice_volume` / `renzu_voice_8d` | false / 1.0 / true | What he says when you shoot at his car, with a subtitle (switched off for now); how loud (0 to 4); with echoes from the street around you |
| `cruiser_trunk_cargo` / `cruiser_trunk_zombix` | true / 1 | Police cargo in the trunk of our cruisers, and this many Zombix lying in it to take |
| `zone_big_helicopter_gunner_again` | 30 | Big One: seconds until a fallen gunner in the helicopter is replaced. 0 = never |
| `cruiser_stolen_parts` | true | A cruiser you steal gets the best performance parts of the game's own mod shop |
| `zone_big_helicopter_follow_distance` | 40 | Big One: how many metres behind you the helicopter stays. 0 = straight above you |
| `cruiser_stolen_nerf` / `cruiser_stolen_power` | true / 0 | A cruiser you steal has no police tuning, it drives by `cruiser_stolen_speed` and `cruiser_stolen_pull`; its engine gets this many percent more or less power. It stays bulletproof and keeps its spike strips |
| `cruiser_crash_own_drivers` | false | `true`: crashes damage their cruisers too when their own officers drive, and a bump stops their catching up for a second |
| `vault_money_most` | 300 | Big One: at most this many bundles of money at once. Other tables wait for room |
| `mod_room_keep` | 70 | Big One: so many of the game's 400 places for things of mods and missions stay free before another table of money comes (when none is free, the game goes down) |
| `mod_things_most` | 280 | The same counted by the mod itself, only when `plugins/ZED_DLC.asi` cannot read those places |
| `zone_spikes_ahead_seconds` / `_min` / `_max` | 0.4 / 7 / 20 | How far in front of your car they drop the spike strip: your speed in m/s x seconds, at least / at most this many metres |
| `spikes_blow_tyres` | true | Every spike strip blows the tyres out, down to the rim. `false`: they only go flat |
| `zone_spikes_width` | 4.6 | Metres of road the strip covers |
| `zone_return`, `zone_return_stars`, `zone_return_seconds`, `zone_return_cruisers` | true, 5, 30, 3 | Small banks: new cruisers from this many stars on, one in this many seconds, at most this many at once |
| `zone_fast_cars`, `zone_fast_from`, `zone_fast_distance`, `zone_fast_rest` | true, 160, 500, 4 | They keep up with really fast cars: from this speed in km/h, helped up to this many metres behind you, this many seconds of break |
| `zone_pit`, `zone_spikes`, `zone_flash` | true | They spin you out, drop spike strips, throw flash grenades |
| `zone_big_chase_cruisers` / `zone_big_chase_again` | 6 / 30 | Big One: most cruisers in a chase, and seconds until a new one |
| `zone_big_helicopter_gunners` / `zone_big_helicopter_again` | 2 / 60 | Big One: snipers in the helicopter, and seconds until the next one; sooner with every one you shoot down |
| `zone_helicopter_radio` | false | false = the police radio is silent while our helicopter flies (it called it an "unidentified aircraft"); true = it talks then too |
| `zone_big_elevator` | true | Big One: they come up to the roof |
| `zone_big_hunt` | true | Big One: officers stay after you until your stars are gone |
| `zone_big_again` | 60 | Big One: seconds until a fallen officer is replaced |
| `zone_big_extra` | 4 | Big One: extra officers |
| `zone_big_vault_patrol` | 2 | Big One: officers who patrol the basement, 0 = none |
| `units_open_doors` | true | Big One: officers and guards open locked doors |
| `zone_big_harder_seconds` | 45 | Big One: seconds inside until the next, harder level |
| `zone_big_ff50_chance` / `_max` | 0.45 / 3 | Big One: chance of an FF-50, and how many at once |
| `puzzle_pc_radius` / `puzzle_leave_radius` | 1.3 / 2.5 | Big One: metres to the PC for its prompt, and how far you can walk before the puzzle closes |
| `sprint_in_banks` | true | Sprint and run while shooting inside the banks |
| `puzzle_lanes` | 5 | Big One: lanes in the code puzzle, 4 to 8 |
| `renzu_trunk_words` / `renzu_trunk_near` | "Got something for you in the trunk." / 12.0 | What Renzu writes when you come close to his car and have no drill yet ("" = nothing); how close, in metres |
| `yasmani_loud`, `yasmani_banks` | | What Renzu writes |
</details>

### Performance
The mod leaves out work that nobody can see. All three are in the section `performance` of `ZED_Settings.luau`; set one to `false` to compare.

| Setting | What it does |
| :--- | :--- |
| `share_answers` | Asks the game only once a frame where you are and how many stars you have |
| `door_index` | Big One: finds a door at once instead of looking through the whole list |
| `big_bank_in_steps` | Big One: puts cards, locks and readers in place bit by bit, against the stutter when you come near |

The testing version writes a line with `performance` to `vise.log` every 10 seconds.

## Known issues
- **The Big One is still closed after you load another save.** The 3 days are kept by the mod, not by your save. *Inventory* > **Reset mission progress** opens it again.
- **A later save loaded in the middle of a chase:** the red zone of that bank stays until its time is over.
- **The police radio is silent while our helicopter flies.** The game called it an "unidentified aircraft" all the time.
- **Jason can't drill.** `jason_can_drill = true` lets him try, but that is not tested: the animations are made for Lucia.
- **Languages:** the Big One is in English, German, French and Spanish, most other texts are in English only.
- The game may hitch once when the mod plays its first sound.

## Compared with the Bank Heist Mod by SIEMIPIER
The [Bank Heist Mod by SIEMIPIER](https://github.com/SIEMIPIER/Bank-Heist-Mod) is where this mod comes from. The Big One is adapted from it, and so are
Yasmani, the drill and other parts of the small banks. It is a great mod and worth playing on its own.

**In short:** the original is a heist you can do cleanly, and it leaves the police to the game. ZED MOD builds a police force of its own around the
same banks, runs against a clock, and does as much as possible with the game's own animations, notices and prompts.

This compares version 1.1.0 of the original with our `INSTALL_RELEASES`. Newer versions of the original may differ.
**Use only one of the two mods at a time**, they change the same banks.

### Buying the gear
| | Bank Heist Mod | ZED MOD |
| :--- | :--- | :--- |
| **When the first message comes** | After the story mission VCIA Takedown (can be skipped in the menu) | About 20 seconds after you first move, no mission needed |
| **How he writes** | A phone banner or a notice | His picture with a speech bubble, a chime and typed texts |
| **Taking the drill** | Prompt at the counter | It lies in the trunk of Renzu's car: open it, she takes a real drill and puts it in her bag. You can cancel by moving |
| **Paying** | Bank account first, then cash | Cash first, BuckMe pays the rest |
| **Prices** | 2, 4 or 8 charges for $2,500, $4,800, $9,000 | The same |
| **Breaching charge** | $20,000, the first is free once you got away with a vault you drilled | $250,000, the first is free. When he offers it is for you to find out |

### The eight small banks
| | Bank Heist Mod | ZED MOD |
| :--- | :--- | :--- |
| **Drilling** | Minigame with two needles, about 40 seconds if you do it well | Hold the key for about 15 seconds. The minigame is optional |
| **Alarm** | Cut it at the security PC and it stays off | The PC buys you 80 seconds, then the alarm rings anyway |
| **Skipping the PC** | 3 stars when the vault opens | Alarm at 5 % of the drilling: 4 stars, red zone and police |
| **Cameras** | Shoot the server rack | Wiped at the PC together with the alarm |
| **Stars with the alarm cut** | None while you are in the bank, unless a witness calls | The same rules as anywhere: only the game decides, and no stars if you are out in time |
| **Red zone** | None | 25 metres around the bank for 5 minutes. Going back in means 4 stars |
| **Staff and customers** | Left to the game | Customers flee, tellers flee or duck, guards fight, search and go back to their posts |
| **Robbing it again** | No waiting time of its own | After 5 minutes |
| **Several banks at once** | No countdowns or red zones to keep track of | Every bank has its own countdown and red zone |

### Police
| | Bank Heist Mod | ZED MOD |
| :--- | :--- | :--- |
| **Who comes** | The game's own police, because of your stars | That, **and** units of our own sent to the bank |
| **Cruisers** | None of its own | Up to 4 per bank, more at the Big One. Faster, neither bullets nor crashes stop them, half of them with a second officer |
| **In a chase** | As the game does it | They ram, spin you out and drop spike strips. You can steal a cruiser and use its strips |
| **Officers** | None of its own | Tactical units with a Kalinga .50 who search the bank on foot |
| **Helicopter** | None of its own | A black one over the bank, and another when you shoot it down. At the Big One it carries two snipers and follows you |
| **Finding you** | As the game does it | Ours do not cheat: somebody has to see you first |
| **Map icons** | None | Officers who are after you, and the helicopter while it sees you |
| **Snipers at the Big One** | None | At most three officers with an FF-50, one shot every 2 seconds, and you can take their rifle |
| **Reinforcements** | None | At the Big One our officers stay after you until your stars are gone, wherever you go. Who falls is replaced after 60 seconds |
| **Afterwards** | - | They walk back to their cars and drive home |

### The Big One (Sinfrontera National Bank)
The heist itself is the same: security card, alarm on the roof, server card, server room, breaching charge, vault, closed for 3 days.

| | Bank Heist Mod | ZED MOD |
| :--- | :--- | :--- |
| **After the alarm** | 3 stars and the guards | 4 stars, the guards, a red zone of 10 minutes, our cruisers, officers and helicopter |
| **Doors** | Locked doors open with the cards. No settings for single doors | 102 doors you can set one by one: card, Snap Gun, kick, ram, alarm |
| **Guards** | Warn you, then attack | Warn you, attack when they see you, look where they lost you, and go back to their posts |
| **What people say** | Written lines as subtitles | The game's own voices, and the game's own notices |
| **Moving to a PC or door** | She is put on the spot | She walks there, turns, puts her weapon away and draws it again |
| **Code puzzle** | Only ends when you win, lose or leave | Five lanes, arrow keys, music and sounds. Any damage closes it and gives you control back. A glitch when it opens and when you leave |
| **Key cards** | Built from your game files by the installer | Models that are in the game already, nothing to build |

### Screen, sound and settings
| | Bank Heist Mod | ZED MOD |
| :--- | :--- | :--- |
| **Notices** | Its own cards and texts | The game's own notices, all in one file |
| **Status badges** | On, at the top right | Off, can be switched on |
| **Settings** | In the script, and many in VISE's menu | One settings file that works as soon as you save it, a few in the menu |
| **Installing** | Installer | Installer, or copy two folders |
| **For testing** | A mapping menu | A second folder with labels, map icons and a log. Numpad + opens a menu for them |
| **Files** | 3 scripts | About 45 small ones, sorted by topic |

### What only the original has
If one of these matters to you, the original is the better choice:

- Two extra minigames for the small banks (a code at the PC, mirrors at the server rack), off by default
- Loot in the small lockers of the eight banks. Ours has it only in the vault of the Big One
- Every text in English, German, French and Spanish. Ours translates mostly the Big One
- A short guide in the game, and a menu entry to let Jason drill

## Two versions of the mod
| Folder | For | Countdown, small banks | Red zone, small banks |
| :--- | :--- | :--- | :--- |
| [`INSTALL_RELEASES/`](INSTALL_RELEASES/) | Playing. See the [build 317 player guide](INSTALL_RELEASES/README.md) | 80 seconds | 5 minutes |
| [`DEVELOPMENT/`](DEVELOPMENT/) | Testing: the same files plus `ZED_Debug.luau` and `ZED_Logs.luau` | 13 seconds | 1 minute |

The Big One is the same in both: 3 minutes and 10 minutes. Install only one of the two. The folders can be newer than the published release.

> **Don't play with `DEVELOPMENT/`.** Its labels, checks and logs cost a lot of time and memory, and VISE gives scripts only 16 MB. It can slow the game down or crash it.

**`INSTALL_RELEASES/` has no logs, diagnostics or debugging at all:** their code is taken out of every file, not only switched off.

Testing without the log or the labels? Delete one of these two files in `scripts/lib/ZED_Core/`, or set `Debug.on = false` or `Logs.on = false` at the top of it. The mod plays the same without them.

| File | What goes with it |
| :--- | :--- |
| `ZED_Debug.luau` | Every ESP and label, the debug menu, the position editor |
| `ZED_Logs.luau` | Everything the mod writes to `vise.log`, except its two start lines |

## Making a release
1. Change only `DEVELOPMENT/`, and raise the `BUILD` line in `ZED_DLC.luau`.
2. Make `INSTALL_RELEASES/` anew from it: the same files without `ZED_Debug.luau` and `ZED_Logs.luau`, without comments, and with the licenses. The owner's private tools do this and
   check that VISE accepts the mod: at most 120,000 steps while loading, 8 tick handlers and 16 MB of memory.
3. Package the player-ready `scripts` and `plugins` folders as `ZED_MOD.zip`. Calculate its SHA-256, and that of the new installer, and put them into this README (with the two download links and the number of the release), `INSTALL_RELEASES/README.md`, `docs/RELEASE_NOTES.md` and the README of the release in `docs/`.
4. On the [releases page](https://github.com/lawrencebauda/zedmods/releases), attach that ZIP and the installer and paste `docs/RELEASE_NOTES.md` (with the credit to SIEMIPIER: their license wants it in the public text). **The tag has to be `RELEASE_` and the number in `THIS_RELEASE` of `ZED_Notice.luau`, e.g. `RELEASE_1.2`:** the update notice in the game compares the two.
5. After that, raise `THIS_RELEASE` to the next number, and the heading "Next release" in `CHANGELOG.md` with it.

Nothing is obfuscated, in neither folder.
**The public builds .221 and .228 never started:** unscrambling their texts took more steps than VISE allows.

## Files
| Folder | What |
| :--- | :--- |
| `ZED_MOD_Setup.exe` | The installer for players, made from `INSTALL_RELEASES/` |
| `INSTALL_RELEASES/` | The mod for playing. Made from `DEVELOPMENT/`, never edited by hand |
| `DEVELOPMENT/` | The mod for testing. All changes are made here |
| [`CHANGELOG_BUILDS.md`](CHANGELOG_BUILDS.md) | Every build, one line each |
| [`CHANGELOG.md`](CHANGELOG.md) | Every published release, and what the next one will bring |
| `docs/` | What every file does (`LUAU_FILES.md`), what the game needs (`INSTALL_TREE.md`), the README of release 1.2 (`README_RELEASE_1.2.md`), the long guide of 1.0 (`README_RELEASE.md`), the release text (`RELEASE_NOTES.md`), and the banner, clip and pictures (`media/`) |
| `backups/` | Copies to go back to: build .232, the last one before the big bank became our own code |
| `EXTRACTOR/` | Uploads `vise.log`, the launcher's log, the game's crash logs and which ZED MOD is installed (`installed.txt`) to the repo each time the game closes (Windows) |
| `reference/` | The code of the original mod by SIEMIPIER, v1.1.5, only to compare. `LOOKUP.md` in it says where to find what |
| [`CLAUDE.md`](CLAUDE.md) | The short version for Claude: architecture, decisions, open bugs, commands, requirements |
| `AI_MODDING_CONTEXT.md` | Rules for modders and AIs. Read it first |

## Found a bug?
Open an [issue](https://github.com/lawrencebauda/zedmods/issues), tell me what you did and attach `vise.log` from your launcher's folder. Look through it first, it can contain folder names from your PC. The number of your build is in `scripts/ZED_Licenses/BUILD.txt`.

Testers: do it again with `DEVELOPMENT/`, its log says much more.

## License
© 2027 LAWRENCE BAUDA. All rights reserved. Free for your own single-player game. **No re-uploads, no selling, no copying of the code, no changed versions.** You may change settings, texts and sounds for yourself. Full text: [LICENSE](LICENSE), parts of others: [third-party notices](THIRD-PARTY-NOTICES.md). Want to share the mod? Share the [link to this page](https://github.com/lawrencebauda/zedmods), not the files.

*An unofficial fan-made mod. Not made, supported or approved by Rockstar Games or Take-Two Interactive.*

## Credit
- **[Bank Heist Mod by SIEMIPIER](https://github.com/SIEMIPIER/Bank-Heist-Mod)** (v1.1.0, with fixes from v1.1.5 and v1.1.6): the Big One and parts of the
  small banks are adapted from it and changed. Keep this credit wherever the mod is offered.
- **[sanjooo-wav](https://github.com/sanjooo-wav)**: the hand-coded animation for picking up the drill. Thank you!
- **[Inter](https://github.com/rsms/inter)** (SIL Open Font License 1.1): the letters in Renzu's messages.
- **[Kerosene](https://github.com/ACDevkit/Kerosene)** (MIT): reference lists, and the game switch that lets you sprint indoors, found by
  [Daniel210191](https://github.com/Daniel210191).
