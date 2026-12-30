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
| You walk back into the active red zone | 4 stars and the alarm again, every time you enter with fewer |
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
The complete list, down to the small things: compared with the Bank Heist Mod by SIEMIPIER, which the Big One is adapted from, and with our own first version.

**Topics:** [First robbery](#the-first-robbery) · [Yasmani's message](#yasmanis-message) · [Shop](#the-shop) · [Taking the drill](#taking-the-drill-from-the-desk) ·
[Small banks](#the-small-banks) · [Stars and getaway](#stars-red-zone-and-getaway) · [Officers](#police-officers) · [Cruisers](#police-cruisers) ·
[Helicopter](#police-helicopter) · [People](#people-in-the-bank) · [Big One: doors](#the-big-one-doors) · [Big One: cards and puzzles](#the-big-one-cards-puzzles-and-vault) ·
[Big One: people](#the-big-one-guards-staff-and-customers) · [Prompts and screen](#prompts-and-screen) · [Sound](#sound) · [Saves](#saves-reloads-and-missions) ·
[Speed](#speed) · [Crash fixes](#crash-and-bug-fixes) · [Settings and testing](#settings-and-testing-tools) · [Files](#files-and-folders)

### The first robbery
- **An added Easter egg awaits.** Finding out is the mission.

### Yasmani's message
- A phone-style pop-up at the bottom right with **his picture and a speech bubble**, instead of a plain notice.
- The bubble is drawn, not a picture: it is as wide and high as its words need, pops out of the tip of its tail with a small swing and goes back into it after about 8 seconds.
- Its lettering is made for screens from 720p to 2160p. Words with letters it does not have use the game's font.
- The sound plays the moment the bubble pops up, not before.
- He waits while the screen is black, fading, loading, or changing to the other character.
- If the pictures cannot be loaded, the plain notice comes instead, so the message is never lost.
- He writes about 20 seconds into the game (`yasmani_text_after`), his words can be changed (`yasmani_words`).

### The shop
- **His list was redrawn:** one card with title, the charges you have, and a row per offer with key, name and price. The row fills while you hold the key.
- Hold **1, 2, 3** (or A, X, Y) to buy drill charges, the next key (RB) for a breaching charge, **Backspace** (B) to leave.
- The list **stays open** after buying, and also when the money is short.
- It fades out once you are half a metre further away than you stood (`shop_walk_away`).
- Right mouse button or LT fades it out so the game can show its own choices. A short tap plays the whole fade, soft at both ends. Nothing can be bought meanwhile.
- Keyboard players see keyboard keys. VISE's keyboard plugin acts like a controller, which made Shift, Space, F and Q buy things by accident: fixed.
- **"+N Drill Charges"** in the game's own message line with a sound, instead of a big card.
- **"Not enough funds"** in the same place, font and size, in the game's red with a black outline and an error sound. It moves one row down when a "+N" line is still there.
- **He sells breaching charges** for $20,000 once he has offered the first one, which is free. The free one can now really be picked up: its prompt used to run only near the Big One, more than a kilometre away.
- While a breaching charge lies on his counter, buying drill charges waits, because both used the same key.
- His prompts appear within 1.5 m and stay for another 0.3 m, so they do not flicker at the edge.
- All his subtitles are gone.

### Taking the drill from the desk
- The drill really **lies on his desk** and she walks up and takes it. First version by sanjooo-wav.
- **The game walks and turns her** with its own walking. Gone: teleporting, sliding onto the spot, capped walking speed, orders given again and again.
- She walks around furniture when she comes from far away, and tries once more when something is in the way.
- She stops a little away from the desk (`kit_pickup_stand_back`), so she no longer pushes against it and pauses.
- The game's own pick-up animation plays forward and blends into the put-away. Before, a put-down animation ran backwards, pose by pose.
- The animations are loaded while she walks, so she does not wait for them at the desk.
- **Two drills:** the second one hangs invisible in her hand beforehand. When her hand is at the desk the first vanishes and the second shows in the same frame.
- How the drill sits in her hand was set by eye, by hand, once for lifting and once for putting away. In between it turns the short way instead of flipping.
- **Moving her cancels it** (W A S D or the left stick) until she has the drill. Keys still held from walking up do not count for the first 0.6 seconds. No message, no lost charges, no double charges.
- A **weapon** is put away by the game and drawn again afterwards, also after a cancel, and not if you chose another one meanwhile.
- **One bag** stays in her hand. **Two bags** grey the prompt out, it comes back within a quarter of a second when you put one down.
- "Bank drill added." in the game's own message line. No ring on the screen, no fanfare.
- The menu can put the kit back on the counter, to do it again.

### The small banks
- **The security PC is your choice.** Skipping it means a loud robbery: the alarm goes off at 5 % of the drilling.
- The PC takes 4 seconds and cuts the alarm **and** the cameras.
- The countdown is 13 seconds. It fades out away from the bank and while you aim or look at somebody, but goes on counting. Its warning sound plays when 10 seconds are left.
- **The bank's alarm stays silent during the countdown**, inside and outside the bank, unless a witness is about to report you. Stop that person in time and it is silent again.
- Outrunning the countdown by driving away no longer cancels it.
- The charge is taken when the drilling starts, not at the end.
- Drilling can be paused by letting go of the key and stopped by moving. The progress on that door stays.
- She puts her weapon away before she kneels down. The drill shakes slightly while it runs.
- An optional two-needle minigame instead of holding the key (`drill_minigame`), with overheating and jamming.
- Vault doors swing open through the game's door system and **close again** once you are gone.
- A robbed vault can be drilled again after 5 minutes. That wait never ended before.
- After a clean getaway the game itself counts the bank as robbed and closes it.

### Stars, red zone and getaway
- The red zone lasts 60 seconds, blinks twice when it appears and again in its last 4 seconds.
- **Inside when the countdown ends:** four stars. **Already outside:** none, and no more than you had before.
- Shooting or going back in ends that protection.
- **Every walk into the active red zone** with fewer than four stars gives four and rings the alarm again.
- The game alone decides when stars go away.
- Every bank has its own red zone and countdown, several can run at once. An old zone does not take police away from the robbery you are doing now.
- Civilians are kept out of the zone while it is active.
- The end of the red zone does not end a pursuit.

### Police officers
- Tactical officers, light and heavy, a different mix at every robbery.
- They carry only the **Fairview Kalinga .50**. Their usual weapons are taken away first.
- They search the bank on foot and patrol at a jogging pace.
- **They do not know where you are.** Only an officer who sees you goes after you, and then the game's own police AI takes over, once, without orders from the mod.
- Officers still on their way follow you when you leave, instead of parking at the bank.
- Officers who see a wanted player are never sent home.
- 8 seconds after your stars are gone they walk back to their cars and drive off.
- Officers who are down get no more orders. Their partner takes the wheel.
- Further than 600 m from you, those who were after you are taken away. Units that cannot get away are taken away after 2 minutes, when you are not looking.
- Officers sent to a small bank get **their own map icon** when the alarm caught you there or you walked into the zone. It stays until the officer is down or gone, and is made again when the game drops it. Never at the Big One.

### Police cruisers
- Up to **4 per bank** (was 3), each with a 50 % chance of a second officer.
- Fast emergency driving that ignores traffic lights and swerves around cars.
- Stronger body and axles, 60 % more power, run-flat and bulletproof tyres, a protected fuel tank, and the game's own bulletproof glass, tyre and body armour parts.
- They stop close to the bank but not on top of each other (15 m apart).
- Officers now really get back in. Before, some restarted the animation every frame and never boarded.
- The driver waits up to 12 seconds for his partner.
- A stuck cruiser reverses and finds another way out.

### Police helicopter
- **It only knows what the police have seen.** The pilot has to see you clearly for 1.5 seconds before he reports you.
- After that he flies with the game's own police behaviour.
- It patrols about 18 m above the bank instead of 60 to 90 m.
- It keeps flying when a pursuit starts. Shots made it hang still in the air before.
- **Always black**, whatever colours the game puts on it.
- Shot down: icon and marker go at once, the wreck later when you are not looking. The next one comes after 12 seconds, and one more after the red zone while you still have stars and are near the bank.
- Its marker on the screen shrinks with distance. Marker and map icon no longer vanish while it is still there.
- The evacuation of the bank no longer orders the pilot to get out and run.

### People in the bank
- **Customers flee**, from chairs and counters too, by the game's own way of getting up and running.
- **Tellers come to you**, stop a few metres away and look. A shot scares them off.
- **Guards** fight you or check the vault.
- Whoever is knocked down, hurt, fallen or crouching in fear is **left alone**. They used to snap back onto their feet.
- Nobody who is already running gets the same order again. Who finds no way out in 12 seconds is shown the door once.
- Everybody in the bank is found, not only the person nearest to you.
- A second robbery of the same bank evacuates it again.

### The Big One: doors
- **All 102 doors can be set up** one by one in the settings file: 25 heist doors (D) and 77 others (X), sorted floor by floor.
- For every door: `locked`, `is_open`, `keycard`, `card` (security, server, or any), `snap_gun`, `kick`, `rammable`, `prompt`, `button`, `locked_prompt`, where its prompt sits, and `use` = hands off.
- **Card:** tap it at the reader. **Snap Gun:** the game's own mini-game, the door stays open without an alarm.
- **Kicked in:** it stays open and the bank's own alarm goes off.
- **Rammed:** the door closes and locks itself again after a second, every time.
- Sealed doors cannot be broken open at all.
- **The garage door** works with the game's own wall button, and needs one of the two cards. A sticky bomb or breaching charge opens it as well.
- Doors that move out of sight no longer raise a false alarm.
- **Saving the settings changes the doors at once.** Doors you already opened, your cards and the alarm stay as they are.

### The Big One: cards, puzzles and vault
- Security card and blank card can be found in the building, the blank one becomes the server card at a computer.
- "BLANK CARD NEEDED" also tells you where the blank card is.
- Three puzzles: find the code (server card), cut the wires (alarm), turn the mirrors (cameras). Three tries each.
- Working at a puzzle where you are not allowed gives you less time when somebody notices you.
- Breaching charge on the vault door with a 10 second countdown on the screen.
- Marked bills and gems in the vault. No loot is built during a puzzle or when the game has no room for more objects.
- Optional vault music: your own files, F11 and F12.
- Closed for 3 days of game time after a robbery, with a message at the door.
- The bank has its own mark on the map.

### The Big One: guards, staff and customers
- Customers **walk around the lobby**, tellers stay at their posts.
- Guards **warn you first** in restricted rooms, and give you less time with every warning.
- After the alarm they fight only **while they see you**. They no longer shoot at walls and floors.
- Out of sight for 12 seconds: they check the last place they saw you. Stars gone for 8 seconds: they walk back to their posts.
- The guard at the desk can stand up now. He used to sit frozen.
- Punched guards fight back instead of crossing their arms again.
- A guard on the floor cannot call the alarm any more. You get a message when a second one has noticed you.
- They speak with **their own game voices**. Made-up lines and subtitles are gone, greeting and provoking people is left to the game.
- After you die or load an older save, everybody starts over.
- The people appear faster when you walk in.

### Prompts and screen
- One look for all prompts of the mod. What you cannot use yet is **faded like the game's own** ("BANK CARD NEEDED") and gets darker while you hold the key.
- Faded prompts show within 1.5 m, do not blink, and are gone when you leave.
- Where the game has its own prompt (BREAK OPEN, USE SNAP GUN, OPEN) the mod adds none.
- Keyboard or controller is recognized by what you really use, not by what is plugged in.
- The rings of the drill minigame are drawn in the game's own style.
- No subtitles, no big title cards, no status badges unless you switch them on.
- The Big One speaks English, German, French and Spanish (F10).

### Sound
- Own sounds for drill start, drilling, strain and jam, the PC, success, the countdown, the bank alarm and "Not enough funds".
- Every volume can be set in the settings file, the drill and the PC also in the menu.
- Sounds stop when the mod is reloaded or a story mission starts.

### Saves, reloads and missions
- An **older save** brings back the drill and charges of that save, a **newer one** its own.
- Alarms and red zones survive switching between Jason and Lucia.
- **Story missions** pause the mod: no prompts, no police of ours. A robbery already running goes on.
- When the mod is reloaded it recognizes its own objects and people, and cleans up when it stops.
- Your drill, charges, and cooldowns are saved.

### Speed
- Police line-of-sight checks are shared for about 0.2 seconds instead of asked anew every frame.
- Officers' weapons are changed over several frames. That was a 43 ms stutter for every cruiser.
- Calls the game does not know, tried every frame before, are gone.
- Door checks ask only for the doors that matter, not all 1,250 in the city.
- Far from every bank and the shop the mod nearly sleeps.
- Labels and dots stay within the game's limit of 400 pictures on the screen.
- `INSTALL_RELEASES` has every debug help and the log off.

### Crash and bug fixes
- The mod **deletes only what it made itself**. Before, people, cards, money or tools of the game could be deleted by mistake, and the game could crash later.
- Two game calls that froze the game at the alarm are gone.
- The Big One starts reliably. A missing value had stopped its cards, money, vault and people.
- Keycards, card readers and vault money are found again.
- Vault doors, wrecks, officers and prompts are no longer left behind.
- Officer icons of different banks no longer get mixed up when a second bank rings.
- Starting the camera puzzle no longer causes an error.
- If one part of the Big One fails, the rest goes on.

### Settings and testing tools
- **One settings file** in groups, with an explanation on every line.
- Changes work **as soon as you save**. A mistake is refused, the old settings stay, and `vise.log` names the line.
- One switch for all debug help (`debug_esp`) and one for the log (`logging`).
- Debug help: labels and icons on police units, borders of the banks (F10), helicopter route, the doors of the Big One with their state, its rooms in colours, and markers for the cards.
- Tools for mapping vaults (F9) and for finding doors, both off.
- Menu: give yourself the kit, put it back on the counter, skip the story check, change keys and buttons, set the drill and PC volume, show the borders.
- The log names the build at the start, so a log or video can be matched to a version.

### Files and folders
- One big script became small files in `scripts/lib/ZED_Core/`, each with a short guide at the top.
- Everything of ours is called `ZED_*`.
- Two folders to install from, `INSTALL_RELEASES` for playing and `INSTALL_DEVELOPMENT` for testing, always the same mod.
- The original mod is in `reference/`, only to compare.
- **For modders:** `ZED_Animation.luau` (walk somebody to where an animation starts, stand back from furniture, stop when the player moves, swap props in the hand, deal with full
  hands), `ZED_CustomPrompt.luau` (prompts, normal and faded), `ZED_Input.luau` (keyboard and controller), `ZED_Own.luau` (what belongs to the mod), `ZED_Witness.luau` (who reports you).
- `AI_MODDING_CONTEXT.md` has the rules and what is proven to work in GTA VI.

## Controls
| Action | Keyboard | Controller |
| :--- | :--- | :--- |
| Yasmani's desk, security PC | E | Y |
| Drill (hold) | F | Y |
| Yasmani's list (hold) | 1, 2, 3 for charges, 4 breaching charge, Backspace to leave | A, X, Y, RB, B |
| Stop drilling | X, Backspace, or move | B |
| Big One: language / vault music / next song | F10 / F11 / F12 | |

Vault music is off, and no song is included: put your own `vault_song.wav` into `scripts/ZED_Bank_sounds/`.

## Settings
- **In the game:** VISE's menu (F4) > Extensions & Custom Menus > **ZED_BankHeist**, with pages for mission, inventory, audio, debug and controls.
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
