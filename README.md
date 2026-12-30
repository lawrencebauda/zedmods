# ZED_BankHeist (GTA VI single-player, built on VISE)

Rob eight small banks and one big one in story mode: buy the drill from Yasmani, cut the alarm, drill the vault and get past police who really hunt you.

> **An added Easter egg awaits.** Your very first bank robbery is not like the others. We are not going to tell you why. Keep your eyes open when things
> go wrong, and see what Yasmani has to say afterwards.

**Contents:** [Install](#install-drag-and-drop) · [How it plays](#how-it-plays) · [Every scenario](#every-scenario) · [Compared with the original](#compared-with-the-bank-heist-mod-by-siemipier) ·
[What we changed](#what-we-changed) · [Controls](#controls) · [Settings](#settings) · [What is where](#what-is-where) · [Credit](#credit)

## Install (drag and drop)
1. Download the repo as a ZIP and open it.
2. Pick **one** of the two folders, it is the same mod:
   **`INSTALL_RELEASES`** = for playing: every debug ESP and the log are off (better performance), 80 s until the alarm, red zone 300 s.
   **`INSTALL_DEVELOPMENT`** = for testing: debug ESPs on, everything the mod does goes to `vise.log`.
   Open it and drag **its contents** (`scripts` and `plugins`) onto your **VISE folder**
   (the one holding `vise.ini` and `plugins\`, e.g. `C:\GAMES\Grand Theft Auto VI\VODKA\`) and choose **Merge / Replace**.
   **Updating from an older build: first delete these, or the mod runs twice:**

   | Delete | It is now |
   |---|---|
   | `scripts/ZED_Bank.luau` | `scripts/ZED_DLC.luau` |
   | `plugins/ZED_Bank_alarm_guard.asi` | `plugins/ZED_Bank.asi` |
   | `plugins/ZED_Bank_big_heist.asi` | `plugins/ZED_BigBank.asi` |
   | `scripts/ZED_Bank_images/`, `scripts/ZED_Bank_sounds/` (move your own `vault_song*.wav` first) | `scripts/ZED_Images/`, `scripts/ZED_Sounds/` |
   | the whole folder `scripts/lib/ZED_Core/` (keep your `ZED_Settings.luau`) and `scripts/lib/ZED_Bank_*.luau` | `scripts/lib/ZED_Core/` |

   Keep `scripts/.data/ZED_Bank.json`: that is your progress. `ZED_Bank.asi` copies it to `ZED_DLC.json` at the first start.
3. Start the game. In `vise.log` look for `ZED_BankHeist v... loaded` and
   `ZED_Bank: vault alarm hook active`.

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

1. **Security PC (your choice):** 4 seconds there cut the alarm and wipe the cameras. From then on an **80 second countdown** runs.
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
| **You use the security PC** | The alarm stays silent for 80 seconds, the cameras have nothing on you |
| **You skip the PC** | It is not required. The alarm goes off at 5 % of the drilling: red zone, 4 stars, police |
| Countdown ends, you are **inside** the bank's zone | Alarm, red zone, 4 stars, police |
| Countdown ends, you are **already out** | Alarm and police at the bank, but **no stars** for you, unless you shoot or go back in |
| Somebody is about to report you | The alarm may ring early. Stop that person in time and it stays silent |
| You walk back into the active red zone | 4 stars and the alarm again, every time you enter with fewer |
| You stay away | The red zone ends after 300 seconds (5 minutes), it blinks before it goes |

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
| The police come | More of them than at a small bank, about a third of them with a heavy sniper rifle, and every one who falls is replaced after 60 seconds |
| You lose the guards after the alarm | They check where they last saw you and later walk back to their posts |
| Card door, right card | Opens quietly |
| Card door, Snap Gun | The game's own Snap Gun mini-game, where the door allows it |
| Door kicked in | It stays open and, where the door has `alarm = true`, **the alarm goes off** |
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

## Compared with the Bank Heist Mod by SIEMIPIER
The [Bank Heist Mod by SIEMIPIER](https://github.com/SIEMIPIER/Bank-Heist-Mod) is where this mod comes from. The Big One is adapted from it, and so are
Yasmani, the drill and other parts of the small banks. It is a great mod and worth playing on its own.

**In short:** the original is a heist you can do cleanly, and it leaves the police to the game. ZED_BankHeist builds a police force of its own around the
same banks, runs against a clock, and does as much as possible with the game's own animations, notices and prompts.

Compared with **version 1.1.0**, the one kept in `reference/`, with the settings both mods come with. Newer versions of the original may differ. Ours is
`INSTALL_RELEASES`. Both mods change the same banks, so **use only one of them at a time**.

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
| **Staff and customers** | Left to the game | Customers flee, tellers come and look, guards fight |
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
| **Reinforcements** | None | At the Big One a fallen officer is replaced after 60 seconds |
| **Afterwards** | - | They walk back to their cars and drive home |

### The Big One (Sinfrontera National Bank)
The heist itself is the same: security card, alarm on the roof, server card, server room, breaching charge, vault, closed for 3 days.

| | Bank Heist Mod | ZED_BankHeist |
| :--- | :--- | :--- |
| **After the alarm** | 3 stars and the guards | 4 stars, the guards, a red zone, our cruisers, officers and helicopter |
| **Doors** | Locked doors open with the cards. No settings for single doors | 102 doors you can set one by one: card, Snap Gun, kick, ram, alarm |
| **Guards** | Warn you, then attack | Warn you, attack only while they see you, look where they lost you, and go back to their posts |
| **What people say** | Written lines as subtitles | The game's own voices, and the game's own notices |
| **Moving to a PC or door** | She is put on the spot | She walks there, turns, puts her weapon away and draws it again |
| **Code puzzle** | Only ends when you win, lose or leave | Any damage closes it and gives you control back. It opens with a glitch |
| **Key cards** | Built from your game files by the installer | Models that are in the game already, nothing to build |

### Screen, sound and settings
| | Bank Heist Mod | ZED_BankHeist |
| :--- | :--- | :--- |
| **Notices** | Its own cards and texts | The game's own notices, all in one file |
| **Status badges** | On, at the top right | Off, can be switched on |
| **Settings** | In the script, and many in VISE's menu | One settings file that works as soon as you save it, a few in the menu |
| **Installing** | Installer | Copy one folder |
| **For testing** | A mapping menu | A second folder with labels, map icons and a log. Numpad + hides them |
| **Files** | 3 scripts | About 40 small ones, sorted by topic |

### What only the original has
If one of these matters to you, the original is the better choice:

- Two extra minigames for the small banks (a code at the PC, mirrors at the server rack), off by default
- Loot in the small lockers of the eight banks. Ours has it only in the vault of the Big One
- Points toward "Professional" for a clean getaway at a small bank. Ours gives them only at the Big One
- Every text in English, German, French and Spanish. Ours translates mostly the Big One
- An installer, a short guide in the game, and a menu entry to let Jason drill

## What we changed
The complete list, down to the small things: compared with the Bank Heist Mod by SIEMIPIER, which the Big One is adapted from, and with our own first version.

**Topics:** [First robbery](#the-first-robbery) · [Yasmani's message](#yasmanis-message) · [Shop](#the-shop) · [Taking the drill](#taking-the-drill-from-the-desk) ·
[Small banks](#the-small-banks) · [Stars and getaway](#stars-red-zone-and-getaway) · [Officers](#police-officers) · [Cruisers](#police-cruisers) ·
[Helicopter](#police-helicopter) · [People](#people-in-the-bank) · [Big One: doors](#the-big-one-doors) · [Big One: cards and puzzles](#the-big-one-cards-puzzles-and-vault) ·
[Big One: people](#the-big-one-guards-staff-and-customers) · [Prompts and screen](#prompts-and-screen) · [Sound](#sound) · [Saves](#saves-reloads-and-missions) ·
[Speed](#speed) · [Crash fixes](#crash-and-bug-fixes) · [Settings and testing](#settings-and-testing-tools) · [Files](#files-and-folders)

### THE FIRST ROBBERY
- **An added Easter egg awaits.** Finding out is the mission.

### YASMANI'S MESSAGE

| What | How it works now |
| :--- | :--- |
| **Pop-up with his picture** | His picture and a speech bubble at the bottom right, like a phone message, instead of a plain notice |
| **Bubble fits its words** | Drawn, not a picture: as wide and high as the words need. It pops out of its tail with a small swing and goes back after about 8 seconds |
| **Sharp on every screen** | Lettering made for 720p to 2160p. Words with letters it does not have use the game's font |
| **Sound at the right moment** | It plays when the bubble pops up, not before |
| **Good timing** | He waits while the screen is black, fading, loading, or changing to the other character. After a robbery he only writes once you have lost all your stars |
| **Longer messages** | Several texts one after the other in the same bubble, typed letter by letter, with a typing sound |
| **Never lost** | If the pictures cannot be loaded, the plain notice comes instead |
| **Your own words** | He writes after about 20 seconds (`yasmani_text_after`), the text is `yasmani_words` |

### THE SHOP

| What | How it works now |
| :--- | :--- |
| **New list** | One card with title, your charges, and a row per offer with key, name and price. The row fills while you hold the key |
| **Keys** | Hold **1, 2, 3** (A, X, Y) for drill charges, the next key (RB) for a breaching charge, **Backspace** (B) to leave |
| **Stays open** | After buying, and also when the money is short |
| **Closes when you leave** | Half a metre further away than you stood (`shop_walk_away`) |
| **Looking at him** | Right mouse button or LT fades the list out for the game's own choices. A short tap plays the whole fade. Nothing can be bought meanwhile |
| **Keyboard or controller** | Everyone sees their own keys. Shift, Space, F and Q no longer buy things by accident |
| **"+N Drill Charges"** | In the game's own message line, with a sound, instead of a big card |
| **"Not enough funds"** | Same place, font and size as the game's messages, in its red with a black outline and an error sound. Moves down a row when "+N" is still there |
| **Breaching charges** | $20,000 each, the first one is free. The free one can now really be picked up, its prompt used to be more than a kilometre away |
| **One thing at a time** | While a breaching charge lies on the counter, buying drill charges waits, both used the same key |
| **Prompt distance** | Shows within 1.5 m and stays for another 0.3 m, so it does not flicker at the edge |
| **No subtitles** | All his subtitle lines are gone |

### TAKING THE DRILL FROM THE DESK

| What | How it works now |
| :--- | :--- |
| **A real drill on the desk** | She walks up and takes it. First version by sanjooo-wav |
| **The game walks her** | Its own walk and turn. No teleporting, no sliding, no slowed walking |
| **Finds her way** | Around furniture from far away, and a second try when something is in the way |
| **Room to the desk** | She stops a little away from it (`kit_pickup_stand_back`) and no longer pushes against it |
| **The game's animation** | The pick-up plays forward and blends into the put-away. Before, a put-down ran backwards, pose by pose |
| **No waiting** | The animations load while she walks |
| **Two drills** | One on the desk, one invisible in her hand. They swap in the same frame when her hand is there |
| **Hand-set grip** | How the drill sits in her hand was set by eye, for lifting and for putting away. In between it turns instead of flipping |
| **Move to cancel** | W A S D or the left stick, until she has the drill. Keys still held from walking up do not count for 0.6 seconds |
| **Nothing lost** | After a cancel the drill lies on the desk again, no charges lost and none doubled |
| **Weapon in hand** | The game puts it away and draws it again, also after a cancel, unless you chose another one meanwhile |
| **One bag** | Stays in her hand |
| **Two bags** | The prompt is greyed out, and back within a quarter of a second when you put one down |
| **Quiet finish** | "Bank drill added." in the game's own message line. No ring on the screen, no fanfare |
| **Do it again** | The menu can put the kit back on the counter |

### THE SMALL BANKS

| What | How it works now |
| :--- | :--- |
| **Security PC is optional** | Skipping it means a loud robbery: the alarm goes off at 5 % of the drilling |
| **PC does both** | 4 seconds cut the alarm **and** the cameras |
| **Countdown** | 80 seconds (13 in the testing version). It fades away from the bank and while you aim or look at somebody, but goes on counting. Warning sound when 10 seconds are left |
| **Silent alarm** | Quiet during the countdown, inside and outside the bank, unless a witness is about to report you. Stop that person and it is silent again |
| **No outrunning it** | Driving away no longer cancels the countdown |
| **Charge** | Taken when the drilling starts, not at the end |
| **Pause and stop** | Let go to pause, move to stop. The progress on that door stays |
| **Drilling scene** | She puts her weapon away before kneeling down, and the drill shakes slightly while it runs |
| **Minigame** | Optional, two needles instead of holding the key (`drill_minigame`), with overheating and jamming |
| **Vault doors** | Swing open through the game's door system and close again once you are gone |
| **Rob it again** | After 5 minutes. That wait never ended before |
| **Bank closed** | After a clean getaway the game itself counts the bank as robbed |

### STARS, RED ZONE AND GETAWAY

| What | How it works now |
| :--- | :--- |
| **Red zone** | 300 seconds (60 in the testing version). Blinks twice when it appears and again in the last 4 seconds |
| **Red zone at the Big One** | From the alarm on, for as long as you are wanted near the bank (`zone_big_hold`) |
| **Inside at zero** | Four stars |
| **Already outside at zero** | None, and no more than you had before |
| **Losing that protection** | By shooting or going back in |
| **Walking into the zone** | Four stars and the alarm again, every time you have fewer than four |
| **Losing the stars** | Only the game decides when they go |
| **Several banks** | Each has its own zone and countdown. An old zone does not take police away from the robbery you are doing now |
| **Civilians** | Kept out of the zone while it is active |
| **Pursuits** | Go on when the red zone ends |

### POLICE OFFICERS

| What | How it works now |
| :--- | :--- |
| **Tactical units** | Light and heavy, a different mix at every robbery |
| **Weapon** | Only the **Fairview Kalinga .50**, their usual weapons are taken away first |
| **On the scene** | They search the bank on foot at a jogging pace |
| **They do not cheat** | **Nobody knows where you are.** Only an officer who sees you goes after you, then the game's own police AI takes over |
| **Units on the way** | Follow you when you leave, instead of parking at the bank |
| **In sight means on duty** | Officers who see a wanted player are never sent home |
| **Going home** | 8 seconds after your stars are gone they walk back to their cars and drive off |
| **Officer down** | Gets no more orders, his partner takes the wheel |
| **Far away** | Beyond 600 m those who were after you are taken away. Stuck units after 2 minutes, when you are not looking |
| **Map icons** | Officers sent to a small bank have their own, when the alarm caught you there or you walked into the zone. Until they are down or gone. At the Big One only officers with the FF-50 have one |
| **More at the Big One** | Four extra officers. Everyone sent there has a 35 % chance of a **Fairview FF-50**, a heavy sniper rifle, three at the same time at most. Who loses it goes on with the Kalinga .50 |
| **Every alarm counts** | At the Big One our units come at every alarm, also when you cut the alarm or used the PC first, already have stars, or set it off a second time |
| **Never out of thin air** | Cars and the helicopter only appear where your camera does not look |
| **Reinforcements at the Big One** | Every officer sent by the mod who falls is replaced after 60 seconds (never the bank's guards or the game's own police), as long as you are wanted near the bank |

### POLICE CRUISERS

| What | How it works now |
| :--- | :--- |
| **How many** | Up to **4 per bank** (was 3), each with a 50 % chance of a second officer |
| **Driving** | Fast, ignores traffic lights, swerves around cars |
| **Power** | 60 % more |
| **Protection** | Stronger body and axles, bulletproof run-flat tyres, protected fuel tank, and the game's own bulletproof glass, tyre and body armour |
| **Parking** | Close to the bank, 15 m apart |
| **Getting back in** | Works now. Some officers restarted the animation every frame and never boarded |
| **Partner** | The driver waits up to 12 seconds for him |
| **Stuck** | Reverses and finds another way out |

### POLICE HELICOPTER

| What | How it works now |
| :--- | :--- |
| **It does not cheat** | **Only knows what the police have seen.** The pilot has to see you clearly for 1.5 seconds |
| **Chasing** | With the game's own police behaviour |
| **Patrol** | About 18 m above the bank instead of 60 to 90 m |
| **Keeps flying** | Shots made it hang still in the air before |
| **Always black** | Whatever colours the game puts on it |
| **Shot down** | Icon and marker go at once, the wreck later when you are not looking |
| **Next one** | After 12 seconds, and one more after the red zone while you have stars and are near the bank |
| **Marker** | Marker and map icon only show while the pilot sees you, for example not deep under the Big One. The marker shrinks with distance |
| **Pilot stays** | The evacuation of the bank no longer orders him to get out and run |

### PEOPLE IN THE BANK

| What | How it works now |
| :--- | :--- |
| **Customers** | Flee, from chairs and counters too, with the game's own way of getting up and running |
| **Tellers** | Come to you, stop a few metres away and look. A shot scares them off |
| **Guards** | Fight you or check the vault |
| **On the floor** | Knocked down, hurt, fallen or crouching in fear: **left alone**. They used to snap back onto their feet |
| **No repeated orders** | Who is running keeps running. Who finds no way out in 12 seconds is shown the door once |
| **Everybody counts** | All people in the bank are found, not only the nearest |
| **Second robbery** | Evacuates the bank again |

### THE BIG ONE: DOORS

| What | How it works now |
| :--- | :--- |
| **102 doors** | All of them can be set up one by one: 25 heist doors (D) and 77 others (X), floor by floor |
| **Switches per door** | `modded` (false = the mod leaves this door alone), `locked`, `is_open`, `keycard`, `card`, `snap_gun`, `kick`, `rammable`, `alarm`, `prompt`, `button`, `locked_prompt`, and where the prompt sits |
| **Card** | Tap it at the reader: security card, server card, or either one |
| **Snap Gun** | The game's own mini-game. The door stays open without an alarm |
| **Alarm per door** | `alarm = true`: forcing that door sets off the bank's alarm. `false`: it stays silent. The right card and the Snap Gun are always silent |
| **Kicked in** | Stays open. On most doors the bank's own alarm goes off |
| **Rammed** | Closes and locks itself again after a second, every time |
| **Sealed** | Cannot be broken open at all |
| **Garage door** | The game's own wall button, with one of the two cards. A sticky bomb or breaching charge opens it as well |
| **No false alarm** | Doors that move out of sight no longer raise one |
| **Change while playing** | Saving the settings changes the doors at once. Opened doors, your cards and the alarm stay as they are |

### THE BIG ONE: CARDS, PUZZLES AND VAULT

| What | How it works now |
| :--- | :--- |
| **Cards** | Security card and blank card lie in the building. The blank one becomes the server card at a computer |
| **Help** | "BLANK CARD NEEDED" also tells you where it is |
| **Three puzzles** | Find the code (server card), cut the wires (alarm), turn the mirrors (cameras). Three tries each, again after you left the area |
| **Using the PC, the rack, the roof alarm and the vault door** | She walks up and turns, the game puts her weapon away and draws it again, and the animation blends in and out. No more jumping onto the spot. Walk on to cancel |
| **Code puzzle** | Opens with a short glitch. Any damage closes it at once and gives you back full control; the time you had left is kept |
| **Puzzle controls** | W A S D and Enter, Backspace to leave (controller: D-pad, A, B) |
| **Caught at a puzzle** | You get less time to leave when somebody notices you there |
| **Breaching charge** | On the vault door, with a 10 second countdown on the screen |
| **Loot** | Marked bills and gems. None is built during a puzzle or when the game has no room for more objects |
| **Vault music** | Optional, your own files (F11, F12) |
| **Closed afterwards** | 3 days of game time, with a message at the door |
| **Map** | The bank has its own mark |

### THE BIG ONE: GUARDS, STAFF AND CUSTOMERS

| What | How it works now |
| :--- | :--- |
| **Customers** | Walk around the lobby |
| **Tellers** | Stay at their posts |
| **Notices** | The game's own notices, one line each. All words in one file, `ZED_Notice.luau`: `text` is what it says, `seconds` how long it stays |
| **Restricted areas** | The game's own notice when you walk in ("You are now in a restricted area."), then a second one that anyone who sees you can report you |
| **Smooth people** | Customers, staff and guards end one pose before the next begins, finish their steps, walk back to their place and turn there. No more jumping |
| **Guards warn first** | In restricted rooms, with less time at every warning |
| **Fair fights** | After the alarm they fight only **while they see you**, no more shooting at walls and floors |
| **Lost you** | After 12 seconds they check the last place they saw you |
| **Calming down** | 8 seconds after your stars are gone they walk back to their posts |
| **Guard at the desk** | Can stand up now, he used to sit frozen |
| **Punched guards** | Fight back instead of crossing their arms again |
| **Guard on the floor** | Cannot call the alarm any more |
| **Voices** | **Their own game voices.** Made-up lines and subtitles are gone, greeting and provoking is left to the game |
| **Fresh start** | After you die or load an older save, everybody starts over |
| **Faster** | People appear sooner when you walk in |

### PROMPTS AND SCREEN

| What | How it works now |
| :--- | :--- |
| **One look** | For all prompts of the mod |
| **Faded prompts** | What you cannot use yet looks faded like the game's own and gets darker while you hold the key |
| **Steady** | Faded prompts show within 1.5 m, do not blink, and are gone when you leave |
| **No doubles** | Where the game has its own prompt (BREAK OPEN, USE SNAP GUN, OPEN) the mod adds none |
| **Right buttons** | Keyboard or controller is recognized by what you really use, not by what is plugged in |
| **Minigame rings** | Drawn in the game's own style |
| **Clean screen** | No subtitles, no big title cards, no status badges unless you switch them on |
| **Languages** | The Big One speaks English, German, French and Spanish (F10) |

### SOUND

| What | How it works now |
| :--- | :--- |
| **Own sounds** | Drill start, drilling, strain and jam, the PC, success, countdown, bank alarm, "Not enough funds" |
| **Volumes** | All in the settings file, the drill and the PC also in the menu |
| **Stopping** | Sounds end when the mod is reloaded or a story mission starts |

### SAVES, RELOADS AND MISSIONS

| What | How it works now |
| :--- | :--- |
| **Loading a save** | An older one brings back its drill and charges, a newer one its own |
| **Switching characters** | Countdowns and red zones go on between Jason and Lucia |
| **Story missions** | Pause the mod: no prompts, no police of ours. A robbery already running goes on |
| **Reloading the mod** | It recognizes its own objects and people, and cleans up when it stops |
| **Saved** | Your drill, charges and cooldowns |

### SPEED

| What | How it works now |
| :--- | :--- |
| **Police sight** | Checks are shared for about 0.2 seconds instead of asked every frame |
| **Officers' weapons** | Changed over several frames. That was a 43 ms stutter for every cruiser |
| **Useless calls** | Some the game does not know were tried all the time, now gone |
| **Doors** | Only the ones that matter are checked, not all 1,250 in the city |
| **Far away** | The mod nearly sleeps when no bank and no shop is near |
| **Pictures on the screen** | Labels and dots stay within the game's limit of 400 |
| **Release version** | `INSTALL_RELEASES` has every debug help and the log off |

### CRASH AND BUG FIXES

| What | How it works now |
| :--- | :--- |
| **Deleting** | The mod **deletes only what it made itself**. People, cards, money or tools of the game could be deleted before, and it could crash later |
| **Freeze at the alarm** | Two game calls that caused it are gone |
| **Big One** | Starts reliably. A missing value had stopped its cards, money, vault and people |
| **Missing things** | Keycards, card readers and vault money are found again |
| **Left behind** | Doors, wrecks, officers and prompts are cleaned up |
| **Officer icons** | No longer mixed up when a second bank rings |
| **Puzzles at the Big One** | They were never shown and never ended, so there was no server card, the garage stayed locked and other prompts in the bank disappeared |
| **One part fails** | The rest of the Big One goes on |

### SETTINGS AND TESTING TOOLS

| What | How it works now |
| :--- | :--- |
| **One file** | Sorted in groups, with explanations |
| **Works at once** | Save the file, no restart. A mistake is refused, the old settings stay, and `vise.log` names the line |
| **Two main switches** | `debug_esp` for all debug help, `logging` for the log |
| **Debug help, all at once** | **Numpad +** switches every label, marker and debug icon off and on while you play (testing version only, `esp_key`) |
| **Debug help** | Labels and icons on police units, bank borders (F10), helicopter route, the Big One's doors, rooms in colours, and markers for the cards |
| **Mapping tools** | For vaults (F9) and for finding doors, both off |
| **Menu** | Get the kit, put it back, skip the story check, change keys, drill and PC volume, show borders |
| **Build number** | In the log at the start, to match a log or video to a version |

### FILES AND FOLDERS

| What | How it works now |
| :--- | :--- |
| **Small files** | One big script became small ones in `scripts/lib/ZED_Core/`, each with a short guide at the top |
| **Names** | Everything of ours is called `ZED_*` |
| **Two folders** | `INSTALL_RELEASES` for playing, `INSTALL_DEVELOPMENT` for testing, the same mod |
| **Original mod** | In `reference/`, only to compare |
| `ZED_Animation.luau` | For modders: walk somebody to where an animation starts, stand back from furniture, a whole scene at a place, stop when the player moves, swap props in the hand, full hands |
| `ZED_CustomPrompt.luau` | For modders: prompts, normal and faded |
| `ZED_Input.luau` | For modders: keyboard and controller |
| `ZED_Own.luau` | For modders: what belongs to the mod |
| `ZED_NPC.luau` | For modders: how everybody in the banks behaves |
| `AI_MODDING_CONTEXT.md` | The rules, and what is proven to work in GTA VI |

## Controls
| Action | Keyboard | Controller |
| :--- | :--- | :--- |
| Yasmani's desk, security PC | E | Y |
| Drill (hold) | F | Y |
| Yasmani's list (hold) | 1, 2, 3 for charges, 4 breaching charge, Backspace to leave | A, X, Y, RB, B |
| Stop drilling | X, Backspace, or move | B |
| Big One: language / vault music / next song | F10 / F11 / F12 | |
| All debug labels off / on (testing version) | Numpad + | |

Vault music is off, and no song is included: put your own `vault_song.wav` into `scripts/ZED_Sounds/`.

## Settings
- **In the game:** VISE's menu (F4) > Extensions & Custom Menus > **ZED_BankHeist**, with pages for mission, inventory, audio, debug and controls.
- **In the file:** `scripts/lib/ZED_Core/ZED_Settings.luau`. Every switch has its explanation next to it. Popular ones:

| Setting | Now | What it does |
| :--- | :--- | :--- |
| `heist_seconds` | 80 (testing version: 13) | Countdown after the alarm is cut |
| `drill_seconds` | 15 | How long a vault takes |
| `drill_minigame` | false | true = two-needle minigame instead of holding the key |
| `red_zone_seconds` | 300 (testing version: 60) | How long the red zone lasts |
| `robbery_cooldown_seconds` | 300 | Until the same vault can be drilled again |
| `zone_cruisers_max` | 4 | Most cruisers at a bank |
| `zone_recognize_range` | 60 | Small banks: an officer who sees you within this many metres while you have stars recognizes you and shows on the minimap, the others only when they see you too (0 = off) |
| `zone_big_hold` | true | Big One: the red zone stays while you are wanted near the bank |
| `zone_big_extra` | 4 | Extra officers at the Big One |
| `zone_big_ff50_chance` | 0.35 | Big One: chance of an FF-50 per officer |
| `zone_big_ff50_max` | 3 | Big One: at most this many officers with the FF-50 at the same time |
| `zone_big_ff50_accuracy` | 80 | Big One: how well officers with the FF-50 aim, 1 to 100 (0 = the game decides) |
| `zone_big_ff50_range_feet` | 350 | Big One: feet from which an officer with the FF-50 shoots at most (0 = the game decides) |
| `zone_big_ff50_shot_seconds` | 2 | Big One: officers with the FF-50 load one round at a time, at least this many seconds between two shots (0 = full magazines) |
| `zone_big_again` | 60 | Big One: seconds until a fallen officer is replaced |
| `zone_helicopter_enabled` | true | Police helicopter |
| `shop_radius` | 1.5 | How close to Yasmani for his prompts |
| `jason_can_drill` | false | true = Jason drills too (untested, the animations are Lucia's) |

A new version replaces this file. Write down your own numbers before updating.

## Found a bug?
Use `INSTALL_DEVELOPMENT`, do it again, and send `vise.log` from the VISE folder with a short description. A line with `BUILD` in it tells which version you have.

## What is where
| Folder | What |
| :--- | :--- |
| `INSTALL_DEVELOPMENT/` | **the mod, ready to drop in**: `scripts/` (ZED_DLC.luau, lib/, images, sounds) and `plugins/` (2 `.asi`) |
| `INSTALL_RELEASES/` | the same files with every debug ESP and the log off; made from `INSTALL_DEVELOPMENT/` by `dev/make_release.py`, never edited by hand |
| `INSTALL_DEVELOPMENT/scripts/lib/ZED_Core/ZED_Settings.luau` | every switch and adjustment, grouped by scene |
| `extras/cards/` | optional custom keycard models for the Big One (`vicerpf.exe` + `bhm-cards.bin`) |
| `docs/` | `LUAU_FILES.md` (**every Luau file: what it does and what it calls**), `INSTALL_TREE.md` (what the game needs), `ZED_Bank_BIG_ONE_SETUP.txt` (Big One notes) |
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
