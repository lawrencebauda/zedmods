# ZED_BankHeist (GTA VI single-player, built on VISE)

Rob eight small banks and one big one in story mode: buy the drill from Yasmani, cut the alarm, drill the vault and get past police who really hunt you.

> **An added Easter egg awaits.** Your very first bank robbery is not like the others. We are not going to tell you why. Keep your eyes open when things
> go wrong, and see what Yasmani has to say afterwards.

**Contents:** [Install](#install-drag-and-drop) · [How it plays](#how-it-plays) · [Every scenario](#every-scenario) · [What we changed](#what-we-changed) ·
[Controls](#controls) · [Settings](#settings) · [What is where](#what-is-where) · [Credit](#credit)

## Install (drag and drop)
1. Download the repo as a ZIP and open it.
2. Pick **one** of the two folders, it is the same mod:
   **`INSTALL_RELEASES`** = for playing: every debug ESP and the log are off (better performance).
   **`INSTALL_DEVELOPMENT`** = for testing: debug ESPs on, everything the mod does goes to `vise.log`.
   Open it and drag **its contents** (`scripts` and `plugins`) onto your **VISE folder**
   (the one holding `vise.ini` and `plugins\`, e.g. `C:\GAMES\Grand Theft Auto VI\VODKA\`) and choose **Merge / Replace**.
   Updating from before 2026-12-30: our files moved to `scripts/lib/ZED_Core/`. Delete the old `scripts/lib/ZED_Bank_*.luau` files (they are not used
   any more); your own settings go into `scripts/lib/ZED_Core/ZED_Settings.luau`. Do not delete `scripts/ZED_Bank.luau`.
3. Start the game. In `vise.log` look for `ZED_BankHeist v... loaded` and
   `ZED_Bank_alarm_guard: vault alarm hook active`.

Needs GTA VI 1.0.2.1 and VISE 0.9+ (https://github.com/letilav0/VISE). Nothing outside these two folders goes in the game folder.

## How it plays

### 1. Yasmani
1. Yasmani sends you a message: *"Got something for you to pick up at the store."*
2. Walk up to his desk and take the vault kit: the **drill, yours to keep, and 2 drill charges**.
3. Every vault costs **one charge**. He sells more:

| Pack | Price |
| :--- | :--- |
| 2 drill charges | $2,500 |
| 4 drill charges | $4,800 |
| 8 drill charges | $9,000 |
| Breaching charge (once he offers them) | $20,000, the first one is free |

### 2. The eight small banks
Fleeca, Lombank and Shorefront branches across the map. Only **Lucia** can drill.

1. **Security PC (your choice):** 4 seconds there cut the alarm and wipe the cameras. From then on a **13 second countdown** runs.
2. **Vault door:** hold the drill key for about 15 seconds. Let go to pause, move to stop. Your progress on that door stays.
3. **Take the money and get out.** A robbed vault can be drilled again after 5 minutes.

### 3. The Big One: Sinfrontera National Bank
The city's main bank, with staff, customers, guards, cameras, 102 doors and a vault in the basement.

1. Get a **breaching charge** from Yasmani. He only has one for you when he thinks you are ready for it.
2. Find the **security card**. It opens most locked doors.
3. **Cut the alarm** on the roof (wire puzzle).
4. Find the **blank card**, write it into a **server card** at the computer (code puzzle) and **wipe the recordings** in the server room (mirror puzzle).
5. Place the charge on the vault door, run (10 seconds), take what you can carry and get away.

Do it quietly with cards and the Snap Gun, or kick the doors in and live with the noise. After a robbery the bank stays closed for 3 days of game time.

## Every scenario

### Taking the drill
| What you do | What happens |
| :--- | :--- |
| Empty hands | She walks to the desk, turns, reaches, and puts the drill in her bag |
| Weapon in hand | The game puts it away on the way to the desk and draws it again afterwards |
| One bag in hand | She keeps the bag and takes the drill |
| **Two bags** | The prompt is **greyed out** until you put one down |
| You move her on the way or while she reaches | It is cancelled at once, she walks on, the drill stays on the desk |
| You cannot reach the desk | "Get closer to the desk", the drill stays there |

### Buying charges
| What you do | What happens |
| :--- | :--- |
| Enough money | "+N Drill Charges" with a sound, the list stays open for the next purchase |
| Not enough money | "Not enough funds" in red with an error sound, nothing is taken |
| You walk a step away | The list fades out |
| You look at him (right mouse button / LT) | The list fades out while the game shows its own choices, nothing can be bought by accident |

### The alarm at a small bank
| What you do | What happens |
| :--- | :--- |
| **You use the security PC** | The alarm stays silent for 13 seconds, the cameras have nothing on you |
| **You skip the PC** | It is not required. The alarm goes off at 5 % of the drilling: red zone, 4 stars, police |
| Countdown ends, you are **inside** the bank's zone | Alarm, red zone, 4 stars, police |
| Countdown ends, you are **already out** | Alarm and police at the bank, but **no stars** for you, unless you shoot or go back in |
| Somebody is about to report you | The alarm may ring early. Stop that person in time and it stays silent |
| You walk back into the active red zone | 4 stars and the alarm again, every time you enter without stars |
| You stay away | The red zone ends after 60 seconds, it blinks before it goes |

### The people inside
| Who | What they do when the alarm goes off |
| :--- | :--- |
| Customers | Run away |
| Bank tellers | Come over and look at what is going on |
| Security guards | Fight you |
| Anyone knocked down, hurt or dead | Stays on the floor |

### The police
| Situation | What happens |
| :--- | :--- |
| The alarm rings | Up to 4 cruisers drive to the bank, every second one or so with a partner, and a helicopter circles above it |
| They do not see you | They search. Nobody knows where you are just because you robbed the bank |
| They recognize you | The game's own police AI takes over the chase, on the ground and in the air |
| You shoot the helicopter down | The next one comes about 12 seconds later |
| You get more than 600 m away | The units that were after you are gone |
| You lose your stars | They give up after about 8 seconds, drive back and leave |

### At the Big One
| What you do | What happens |
| :--- | :--- |
| You are somewhere you should not be | You are warned and get a few seconds to leave, less with every warning |
| You leave in time, or they lose sight of you | They go back to work |
| You do not leave | They call it in |
| A gun, a shot, a body, a blast | Whoever notices it calls it in |
| You lose the guards after the alarm | They check where they last saw you and later walk back to their posts |
| Card door, right card | Opens quietly |
| Card door, Snap Gun | The game's own Snap Gun mini-game, where the door allows it |
| Door kicked in | It stays open and **the alarm goes off** |
| Door that can only be rammed | Opens, closes and locks itself again |
| Garage door | Uses the game's own wall button once you have one of the two cards |
| Three failed tries at a puzzle | It locks, and at some of them the alarm goes off |

### Everything around it
| Situation | What happens |
| :--- | :--- |
| Several banks robbed | Each has its own countdown and red zone, you see the nearest countdown |
| You switch between Jason and Lucia | Countdowns and red zones keep running |
| You load an older save | Kit and charges go back to that save |
| A story mission starts | The mod steps aside and comes back afterwards |
| Clean getaway | The game counts the bank as robbed too, and closes it |

## What we changed
Compared with the Bank Heist Mod by SIEMIPIER, which the Big One is adapted from, and with our own first version.

### The first robbery
- **An added Easter egg awaits.** Finding out is the mission.

### Yasmani and the shop
- His message comes as a **phone-style pop-up with his picture**. The speech bubble fits its text, and the sound plays the moment it pops up.
- His list was redrawn. It shows keyboard keys to keyboard players and controller buttons to controller players, and stays open after buying.
- New messages in the game's own style: "+N Drill Charges", "Bank drill added.", "Not enough funds". No subtitles, no big title cards.
- He sells **breaching charges** for the Big One.
- His prompts appear at 1.5 m and no longer flicker at the edge of that distance.

### Taking the drill
- The **game itself walks and turns her** to the desk and plays its own pick-up animation. No teleporting, no gliding.
- She stops a little away from the desk, so she no longer pushes against it.
- **Two drills:** the one on the desk vanishes in the same frame as the one in her hand appears, in a position set by hand.
- Moving her cancels the scene cleanly.
- Weapons are put away and drawn again, one bag stays in her hand, two bags grey the prompt out.

### Robbing the small banks
- The security PC is **optional**. Skipping it means a loud robbery.
- The alarm stays silent during the countdown, unless a witness reports you.
- **Out before the countdown ends = no stars.** Four stars on every walk into the active red zone, after that the game decides.
- Every bank has its own countdown, red zone and cooldown.
- Vault doors swing open through the game's own door system and close again after you left.

### Police
- Cruisers with one or two officers, stronger bodies, bulletproof tyres and more power. Officers carry a Fairview Kalinga .50.
- A police helicopter that patrols low, circles, and **only knows what the police have seen**.
- After recognizing you, the game's own police AI takes over. When it is over they walk back, get in and drive off instead of vanishing in front of you.
- Officers sent to a small bank get their own map icon when the alarm caught you there.

### People
- Customers flee, tellers come to look, guards fight, all with the **game's own behaviour** instead of forced animations.
- People on the floor stay on the floor. The alarm no longer makes them jump up.

### The Big One
- **All 102 doors can be set up** in one file: locked, card, Snap Gun, kick, ram, already open, own words on the prompt.
- Doors use the **game's own prompts** and the Snap Gun mini-game. What you cannot use yet is shown faded ("BANK CARD NEEDED").
- Guards behave like the police: they warn, fight only while they see you, search, and calm down again. They speak with their own game voices.
- Customers walk around the lobby.
- In English, German, French and Spanish (F10 switches).

### Stability and speed
- The mod **deletes only what it made itself**. Taking away the game's own objects could crash it later.
- Two game calls that froze or crashed the game at the alarm are gone.
- A mistake in the settings file no longer breaks a running game: the old settings stay active and `vise.log` names the line.
- Settings take effect when you save the file, without a restart.
- Two versions to download: one for playing without debug help and log, one for testing.

### For modders
- One big script became small files in `scripts/lib/ZED_Core/`, each with a short guide at the top.
- `ZED_Animation.luau`: walk somebody to where an animation starts, stand back from furniture, swap props in the hand, deal with full hands.
- `ZED_CustomPrompt.luau` (prompts, normal and faded), `ZED_Input.luau` (keyboard and controller), `ZED_Own.luau` (what belongs to the mod).

## Controls
| Action | Keyboard | Controller |
| :--- | :--- | :--- |
| Yasmani's desk, security PC | E | Y |
| Drill (hold) | F | Y |
| Stop drilling | X, Backspace, or move | B |
| Big One: language / vault music / next song | F10 / F11 / F12 | |

Vault music is off, and no song is included: put your own `vault_song.wav` into `scripts/ZED_Bank_sounds/`.

## Settings
- **In the game:** VISE's menu (F4) > Extensions & Custom Menus > Bank Heist Mod.
- **In the file:** `scripts/lib/ZED_Core/ZED_Settings.luau`. Every switch has its explanation next to it. Popular ones:

| Setting | Now | What it does |
| :--- | :--- | :--- |
| `heist_seconds` | 13 | Countdown after the alarm is cut |
| `drill_seconds` | 15 | How long a vault takes |
| `drill_minigame` | false | true = two-needle minigame instead of holding the key |
| `red_zone_seconds` | 60 | How long the red zone lasts |
| `robbery_cooldown_seconds` | 300 | Until the same vault can be drilled again |
| `zone_cruisers_max` | 4 | Most cruisers at a bank |
| `zone_helicopter_enabled` | true | Police helicopter |
| `shop_radius` | 1.5 | How close to Yasmani for his prompts |
| `jason_can_drill` | false | true = Jason drills too (untested, the animations are Lucia's) |

A new version replaces this file. Write down your own numbers before updating.

## Found a bug?
Use `INSTALL_DEVELOPMENT`, do it again, and send `vise.log` from the VISE folder with a short description. A line with `BUILD` in it tells which version you have.

## What is where
| Folder | What |
| :--- | :--- |
| `INSTALL_DEVELOPMENT/` | **the mod, ready to drop in**: `scripts/` (ZED_Bank.luau, lib/, images, sounds) and `plugins/` (2 `.asi`) |
| `INSTALL_RELEASES/` | the same files with every debug ESP and the log off; made from `INSTALL_DEVELOPMENT/` by `dev/make_release.py`, never edited by hand |
| `INSTALL_DEVELOPMENT/scripts/lib/ZED_Core/ZED_Settings.luau` | every switch and adjustment, grouped by scene |
| `extras/cards/` | optional custom keycard models for the Big One (`vicerpf.exe` + `bhm-cards.bin`) |
| `docs/` | `INSTALL_TREE.md` (what the game needs), `ZED_Bank_BIG_ONE_SETUP.txt` (Big One notes) |
| `dev/plugin-src/` | sources of the two plugins and `build.sh` (MinGW) |
| `reference/` | upstream Bank Heist Mod v1.1.0, **reference only**, never ship or edit |
| `backups/` | the stable pre-merge zip |
| `AI_MODDING_CONTEXT.md` | rules for AIs and modders (read first) |
| `vise.log` | written by the game; stays at the repo root |

## Thanks to our contributors
**[sanjooo-wav](https://github.com/sanjooo-wav)**, thank you for providing commits to this mod
([sanjooo-wav/zedmods](https://github.com/sanjooo-wav/zedmods)): taking the vault drill from Yasmani's counter, from the walk up to the
desk to putting it in the bag (`ZED_Pickup.luau`).

## Credit
The Big One is adapted (and changed) from **Bank Heist Mod by SIEMIPIER**,
https://github.com/SIEMIPIER/Bank-Heist-Mod (v1.1.0, with fixes taken over from v1.1.5). Keep this credit wherever the mod is offered.
The letters of Yasmani's speech bubble are Inter (https://github.com/rsms/inter, SIL Open Font License 1.1).
Kerosene (https://github.com/ACDevkit/Kerosene) is only a reference database.
