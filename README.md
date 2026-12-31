# ZED_BankHeist

A bank robbery mod for **Grand Theft Auto VI** (single-player), built on [VISE](https://github.com/letilav0/VISE).

Buy a drill from Yasmani, rob eight small banks and one big one, and get past police who really hunt you.

> **There is an Easter egg.** Your very first bank robbery is not like the others. We won't tell you why.

[Install](#install) · [How to play](#how-to-play) · [Police](#police) · [Controls](#controls) · [Settings](#settings) ·
[Compared with the original](#compared-with-the-bank-heist-mod-by-siemipier) · [Files](#files) · [Credit](#credit)

## Install
You need GTA VI 1.0.2.1 and VISE 1.2.0 or newer.

1. Download this repo as a ZIP and open it.
2. Pick **one** folder. Both are the same mod:

   | Folder | For | Alarm countdown | Red zone |
   | :--- | :--- | :--- | :--- |
   | **`INSTALL_RELEASES`** | Playing | 80 seconds | 5 minutes |
   | **`INSTALL_DEVELOPMENT`** | Testing, with labels on the screen and a log | 13 seconds | 1 minute |

3. Drag **what is inside it** (`scripts` and `plugins`) into your VISE folder, the one with `vise.ini`, and choose **Replace**.
4. Start the game.

**Updating?** Do the same again. It replaces `ZED_Settings.luau`, so write down your own numbers first. Your progress is kept.

<details>
<summary>Updating from a very old version (files named <code>ZED_Bank</code>)</summary>

Delete these first, or the mod runs twice:

- `scripts/ZED_Bank.luau`
- `plugins/ZED_Bank_alarm_guard.asi` and `plugins/ZED_Bank_big_heist.asi`
- `scripts/ZED_Bank_images/` and `scripts/ZED_Bank_sounds/` (move your own `vault_song*.wav` to `scripts/ZED_Sounds/`)
- `scripts/lib/ZED_Core/` and `scripts/lib/ZED_Bank_*.luau`

Keep `scripts/.data/ZED_Bank.json`, that is your progress.
</details>

## How to play

### 1. Get the drill
About 20 seconds after you start playing, Yasmani writes to you. Take the drill from his desk. It comes with 2 charges, and every vault costs one.

| Yasmani sells | Price |
| :--- | :--- |
| 2 / 4 / 8 drill charges | $2,500 / $4,800 / $9,000 |
| Breaching charge for the Big One | $20,000, the first one is free once he offers it |

With two bags in your hands you can't take the drill. Put one down first.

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
The Sinfrontera National Bank has guards, cameras, 102 doors and a vault in the basement. You need a breaching charge from Yasmani.

1. Find the **security card**. It opens most locked doors. Both cards glow in the game's Focus view.
2. **Cut the alarm** on the roof. That gives you 5 minutes. Then the alarm rings anyway, without siren and stars, but guards and our officers come after you.
3. Find the **blank card** and turn it into a **server card** at the PC.
4. **Wipe the recordings** in the server room.
5. Place the charge on the vault door, run, take the money and get away.

- Each of the three puzzles gives you 3 tries. Taking damage closes the card puzzle, and so does walking away from the PC.
- In restricted rooms every guard who sees you turns to you. One walks up and warns you before he calls it in, with less time at every warning.
- For everything else only a real witness of the game counts, as at the small banks. Stop them and the alarm stays silent.
- You can also use the Snap Gun or kick doors in, but on most doors kicking sets off the alarm. One door has its own **BREACH** prompt.
- With any bank card the garage door is unlocked. It stays shut until you use its switch.
- Afterwards the bank stays closed for 3 game days.

## Police
- **They don't cheat.** What guards and the helicopter see, and how our officers fight, search and go in, is the game's own AI.
- **At a bank:** up to 4 fast, bulletproof cruisers with tactical officers, and a black helicopter.
- **They never appear in front of you,** only where your camera isn't looking.
- **When your stars are gone,** they walk back to their cars and drive away.

**At the Big One it gets harder:**
- After its alarm, our officers **stay after you until all your stars are gone**, wherever you go, together with the game's own police.
- **The longer you stay inside, the harder it gets.** Every 45 seconds our officers aim better, push harder and are replaced faster, and one more joins them. There are 4 levels.
- Every officer who falls or is knocked out is replaced after 60 seconds, later after 12. If you outrun them, others join in near you.
- **Locked doors don't stop them.** Officers, and the bank's guards after the alarm, open them and walk through. You can slip in behind them.
- **Two officers patrol the basement** around the vault as long as they don't see you.
- Up to three carry an **FF-50 sniper rifle** with one shot every 2 seconds. They always show on your minimap, and you can take their rifle.
- The other officers show on your minimap only while they are **inside the bank**.

## Controls
| Action | Keyboard | Controller |
| :--- | :--- | :--- |
| Yasmani's desk, security PC | E | Y |
| Drill (hold) | F | Y |
| Stop drilling | X, Backspace, or move | B |
| Yasmani's list (hold) | 1, 2, 3, 4, Backspace to leave | A, X, Y, RB, B |
| Puzzle: find the code | Arrow keys, Enter, Backspace to leave | D-pad, A, B |
| Puzzles: wires, mirrors | W A S D, Enter, Backspace to leave | D-pad, A, B |
| Big One: language / vault music / next song | F10 / F11 / F12 | |
| Testing version: menu with a switch for every label | Numpad +, then Numpad 8 2 4 6 5 | |
| Testing version: write the x, y, z numbers to the log | Numpad * | |

Vault music is off and no song is included. Put your own `vault_song.wav` into `scripts/ZED_Sounds/`.

## Settings
- **In the game:** VISE's menu (F4) > Extensions & Custom Menus > **ZED_BankHeist**. The volume of the drill, the PC and the code puzzle is there too.
- **In the file:** `scripts/lib/ZED_Core/ZED_Settings.luau`. Every setting is explained there and works as soon as you save.
- **Texts:** every notice is in `ZED_Notice.luau` and every prompt in `ZED_Prompts.luau`, both in the same folder. `faded = true` makes a prompt grey, pressing it does nothing.
- **Sounds:** in `scripts/ZED_Sounds/`. Put another file there under the same name to change one.

| Setting | Default | What it does |
| :--- | :--- | :--- |
| `heist_seconds` | 80 | Seconds until the alarm after you used the PC |
| `big_heist_seconds` | 300 | The same at the Big One, after you cut the alarm on the roof |
| `red_zone_seconds` | 300 | How long the red zone stays |
| `drill_seconds` | 15 | How long a vault takes |
| `drill_minigame` | false | true = drill with a minigame |
| `robbery_cooldown_seconds` | 300 | Until you can rob the same vault again |
| `zone_cruisers_max` | 4 | Most cruisers at a bank |
| `zone_helicopter_enabled` | true | Police helicopter |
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
| `yasmani_loud`, `yasmani_banks` | | What Yasmani writes |

## Compared with the Bank Heist Mod by SIEMIPIER
The [Bank Heist Mod by SIEMIPIER](https://github.com/SIEMIPIER/Bank-Heist-Mod) is where this mod comes from. The Big One is adapted from it, and so are
Yasmani, the drill and other parts of the small banks. It is a great mod and worth playing on its own.

**In short:** the original is a heist you can do cleanly, and it leaves the police to the game. ZED_BankHeist builds a police force of its own around the
same banks, runs against a clock, and does as much as possible with the game's own animations, notices and prompts.

This compares version 1.1.0 of the original with our `INSTALL_RELEASES`. Newer versions of the original may differ.
**Use only one of the two mods at a time**, they change the same banks.

### Buying the gear
| | Bank Heist Mod | ZED_BankHeist |
| :--- | :--- | :--- |
| **When Yasmani writes** | After the story mission VCIA Takedown (can be skipped in the menu) | About 20 seconds after you start playing, no mission needed |
| **How he writes** | A phone banner or a notice | His picture with a speech bubble, a chime and typed texts |
| **Taking the drill** | Prompt at the counter | She walks to the desk, takes a real drill and puts it in her bag. You can cancel by moving |
| **Paying** | Bank account first, then cash | Cash first, BuckMe pays the rest |
| **Prices** | 2, 4 or 8 charges for $2,500, $4,800, $9,000 | The same |
| **Breaching charge** | $20,000, the first is free once you got away with a vault you drilled | $20,000, the first is free. When he offers it is for you to find out |

### The eight small banks
| | Bank Heist Mod | ZED_BankHeist |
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
| | Bank Heist Mod | ZED_BankHeist |
| :--- | :--- | :--- |
| **Who comes** | The game's own police, because of your stars | That, **and** units of our own sent to the bank |
| **Cruisers** | None of its own | Up to 4 per bank, faster, bulletproof, half of them with a second officer |
| **Officers** | None of its own | Tactical units with a Kalinga .50 who search the bank on foot |
| **Helicopter** | None of its own | A black one over the bank, and another when you shoot it down |
| **Finding you** | As the game does it | Ours do not cheat: somebody has to see you first |
| **Map icons** | None | Officers who are after you, and the helicopter while it sees you |
| **Snipers at the Big One** | None | At most three officers with an FF-50, one shot every 2 seconds, and you can take their rifle |
| **Reinforcements** | None | At the Big One our officers stay after you until your stars are gone, wherever you go. Who falls is replaced after 60 seconds |
| **Afterwards** | - | They walk back to their cars and drive home |

### The Big One (Sinfrontera National Bank)
The heist itself is the same: security card, alarm on the roof, server card, server room, breaching charge, vault, closed for 3 days.

| | Bank Heist Mod | ZED_BankHeist |
| :--- | :--- | :--- |
| **After the alarm** | 3 stars and the guards | 4 stars, the guards, a red zone, our cruisers, officers and helicopter |
| **Doors** | Locked doors open with the cards. No settings for single doors | 102 doors you can set one by one: card, Snap Gun, kick, ram, alarm |
| **Guards** | Warn you, then attack | Warn you, attack when they see you, look where they lost you, and go back to their posts |
| **What people say** | Written lines as subtitles | The game's own voices, and the game's own notices |
| **Moving to a PC or door** | She is put on the spot | She walks there, turns, puts her weapon away and draws it again |
| **Code puzzle** | Only ends when you win, lose or leave | Five lanes, arrow keys, music and sounds. Any damage closes it and gives you control back. A glitch when it opens and when you leave |
| **Key cards** | Built from your game files by the installer | Models that are in the game already, nothing to build |

### Screen, sound and settings
| | Bank Heist Mod | ZED_BankHeist |
| :--- | :--- | :--- |
| **Notices** | Its own cards and texts | The game's own notices, all in one file |
| **Status badges** | On, at the top right | Off, can be switched on |
| **Settings** | In the script, and many in VISE's menu | One settings file that works as soon as you save it, a few in the menu |
| **Installing** | Installer | Copy one folder |
| **For testing** | A mapping menu | A second folder with labels, map icons and a log. Numpad + opens a menu for them |
| **Files** | 3 scripts | About 40 small ones, sorted by topic |

### What only the original has
If one of these matters to you, the original is the better choice:

- Two extra minigames for the small banks (a code at the PC, mirrors at the server rack), off by default
- Loot in the small lockers of the eight banks. Ours has it only in the vault of the Big One
- Every text in English, German, French and Spanish. Ours translates mostly the Big One
- An installer, a short guide in the game, and a menu entry to let Jason drill

## Files
| Folder | What |
| :--- | :--- |
| `INSTALL_RELEASES/` | The mod for playing. Made by `dev/make_release.py`, never edited by hand |
| `INSTALL_DEVELOPMENT/` | The mod for testing. All changes are made here |
| `extras/cards/` | Optional key card models for the Big One |
| `docs/` | What every file does (`LUAU_FILES.md`), what the game needs (`INSTALL_TREE.md`) |
| `dev/` | Tools and the source of the two plugins |
| `EXTRACTOR/` | Uploads `vise.log`, the launcher's log and the game's crash logs to the repo each time the game closes (Windows) |
| `reference/` | The original mod v1.1.0, only to compare |
| `AI_MODDING_CONTEXT.md` | Rules for modders and AIs. Read it first |

## Found a bug?
Use `INSTALL_DEVELOPMENT`, do it again, and send `vise.log` from your VISE folder with a short description.

## Credit
- **[Bank Heist Mod by SIEMIPIER](https://github.com/SIEMIPIER/Bank-Heist-Mod)** (v1.1.0, with fixes from v1.1.5): the Big One and parts of the
  small banks are adapted from it and changed. Keep this credit wherever the mod is offered.
- **[sanjooo-wav](https://github.com/sanjooo-wav)**: taking the drill from Yasmani's desk. Thank you!
- **[Inter](https://github.com/rsms/inter)** (SIL Open Font License 1.1): the letters in Yasmani's speech bubble.
- **[Kerosene](https://github.com/ACDevkit/Kerosene)** (MIT): reference lists, and the game switch that lets you sprint indoors, found by
  [Daniel210191](https://github.com/Daniel210191).
