# ZED_BankHeist

**A bank robbery mod for Grand Theft Auto VI (single-player).**

Buy a drill, rob eight small banks and one big one, and get away from police who chase, ram and hunt you.

> 🥚 **There is an Easter egg.** Your very first bank robbery is not like the others. We won't tell you why.

[What's in it](#whats-in-it) · [Install](#install) · [Your first robbery](#your-first-robbery) · [The Big One](#the-big-one) · [Police](#police) ·
[Controls](#controls) · [Settings](#settings) · [Help](#help) · [Credit](#credit)

## What's in it
- 🏦 **Eight small banks** with a vault to drill
- 💰 **One big bank** with guards, cameras, key cards, puzzles and an underground vault
- 🚓 **Our own police units:** cruisers, tactical officers and a helicopter
- 💥 **Real car chases:** they ram you, spin you out and catch up when you think you lost them
- ⏱️ **A clock that runs against you** and a red zone around every robbed bank
- 🙋 **People who react:** customers flee, tellers duck, guards fight or search for you
- ⚙️ **Easy to adjust:** every setting is in one file, with an explanation next to it

## Install
**You need**
- Grand Theft Auto VI, version **1.0.2.1**
- [VISE](https://github.com/letilav0/VISE), version **1.2.0 or newer**

**Steps**
1. Click the green **Code** button at the top of this page, then **Download ZIP**.
2. Open the ZIP and go into the folder `INSTALL_RELEASES`.
3. Drag the two folders inside it, `scripts` and `plugins`, into your VISE folder. That is the folder with `vise.ini` in it.
4. If Windows asks, choose **Replace**.
5. Start the game.

About 20 seconds after you start playing, Yasmani writes to you. Then the mod works.

| I want to… | Do this |
| :--- | :--- |
| **Update** | Close the game and do the same steps again. Your progress is kept. If you changed `ZED_Settings.luau`, write down your numbers first, the file is replaced |
| **Remove the mod** | Close the game. Delete `scripts/ZED_DLC.luau`, `scripts/lib/ZED_Core/`, the folders `ZED_Images`, `ZED_Sounds` and `ZED_Licenses` in `scripts/`, and `ZED_Bank.asi` and `ZED_BigBank.asi` in `plugins/` |
| **Start over from zero** | Close the game and also delete `scripts/.data/ZED_DLC.json`. That is your progress |

⚠️ Don't use it together with another mod that changes the same banks, such as the original Bank Heist Mod.

## Your first robbery
**1. Get your drill.** Go to Yasmani's store and take the drill from his desk. It comes with **2 charges**. Every vault costs one.

**2. Pick one of the eight small banks.** Only **Lucia** can drill.

**3. Use the security PC first.** It takes 4 seconds, switches off the cameras and gives you **80 seconds** until the alarm rings.

**4. Drill the vault.** Hold the drill key for about 15 seconds. You can let go to pause, your progress stays.

**5. Take the money and get out** before the time is up. If you are gone when the alarm rings, you get no stars for it.

| What happens | What you get |
| :--- | :--- |
| You skip the security PC | The alarm rings soon after you start drilling: 4 stars |
| You are still inside when the time is up | Alarm, police and 4 stars |
| You are gone when the time is up | Alarm and police at the bank, but no stars for you |
| You walk into the red zone | 4 stars |
| Somebody is about to report you | Stop them, or the alarm rings early |

- The **red zone** around the bank stays for 5 minutes.
- You can rob the **same bank again** after 5 minutes.
- A **clean getaway** without any stars counts toward "Professional" in the game's criminal profile.

### Yasmani's shop
| You get | Price |
| :--- | :--- |
| 2 drill charges | $2,500 |
| 4 drill charges | $4,800 |
| 8 drill charges | $9,000 |
| Breaching charge for the Big One | $20,000, the **first one is free** |

When he offers the breaching charge is for you to find out. 😉

## The Big One
The **Sinfrontera National Bank** has guards, cameras, over 100 doors and a vault in the basement. Bring a breaching charge.

1. **Find the security card.** It opens most locked doors. The cards glow in the game's Focus view.
2. **Cut the alarm on the roof.** Now you have **5 minutes**.
3. **Find the blank card** and write it into a **server card** at the PC. That is a puzzle.
4. **Wipe the recordings** in the server room.
5. **Place the charge on the vault door** and run.
6. **Take the money and get away.**

**Good to know**
- Every puzzle gives you 3 tries. Taking damage closes the code puzzle, and so does walking away.
- Guards who see you in a restricted room warn you first. Every warning is shorter than the last.
- You can kick doors in, but on most doors that sets off the alarm.
- When the 5 minutes are over, the alarm rings without a siren and without stars, but the guards and our officers come for you.
- Afterwards the bank stays closed for 3 days in the game.

## Police
When the alarm rings, our own units come to the bank on top of the game's police: up to 4 fast, armoured cruisers and a black helicopter.
Many cruisers bring a second officer.

**When you drive away, they chase you**
- They **ram** you and shove you from behind.
- They go for the rear corner of your car to **spin you out** (a PIT manoeuvre).
- They take corners well and don't slide off the road easily.
- Far behind and out of your sight they **catch up fast**. Outrunning them once is not enough.
- If they are on foot, they run back to their cars and come after you.
- You can hear them on the game's **police radio**.

**On foot**
- Somebody has to **see you** before they come after you.
- Each of them can throw a **flash grenade**, again and again.
- Officers who recognized you show on your minimap.

**At the Big One it gets harder the longer you stay**
- Every 45 seconds inside they aim better, push harder and get one more officer.
- Officers who fall are replaced.
- They open locked doors, and two of them patrol the basement.
- Up to three carry a heavy **FF-50 sniper rifle**. You can take it from them.
- After the alarm they stay after you **until all your stars are gone**, wherever you go.

**How to get rid of them:** lose your stars. Then they walk back to their cars and drive home.

## Controls
| What | Keyboard | Controller |
| :--- | :--- | :--- |
| Yasmani's desk, security PC | **E** | **Y** |
| Drill (hold) | **F** | **Y** |
| Stop drilling | **X**, Backspace, or walk away | **B** |
| Yasmani's shop (hold to buy) | **1**, **2**, **3**, **4** | **A**, **X**, **Y**, **RB** |
| Leave the shop | **Backspace** | **B** |
| Code puzzle | Arrow keys, Enter | D-pad, A |
| Wire and mirror puzzles | W A S D, Enter | D-pad, A |
| Leave a puzzle | **Backspace** | **B** |
| Big One: language | **F10** | |
| Big One: vault music on or off, next song | **F11**, **F12** | |

No song is included. To hear music in the vault, put your own `vault_song.wav` into `scripts/ZED_Sounds/`.

## Settings
**In the game:** open VISE's menu with **F4**, then *Extensions & Custom Menus* > **ZED_BankHeist**.

**In a file:** open `scripts/lib/ZED_Core/ZED_Settings.luau` with Notepad. Change a number and save, it works right away.
These are the ones most players want:

| Setting | Normal | What it does |
| :--- | :--- | :--- |
| `heist_seconds` | 80 | Seconds until the alarm after you used the security PC |
| `big_heist_seconds` | 300 | The same at the Big One, after you cut the alarm |
| `red_zone_seconds` | 300 | How long the red zone stays |
| `drill_seconds` | 15 | How long you drill |
| `drill_minigame` | false | `true` = drill with a minigame |
| `robbery_cooldown_seconds` | 300 | Seconds until you can rob the same bank again |
| `drill_sound_volume` | 0.5 | How loud the drill is, 0 to 1 |

**Too hard, or too easy?**

| Setting | Normal | Easier | Harder |
| :--- | :--- | :--- | :--- |
| `zone_cruisers_max` | 4 | 2 | 6 |
| `zone_helicopter_enabled` | true | false | true |
| `zone_ramming` | true | false: they don't ram you | true |
| `zone_pit` | true | false: they don't spin you out | true |
| `zone_pit_force` | 1.0 | 0.5 | 2.0 |
| `zone_far_speed` | 300 | 0: no fast catching up | 300 |
| `zone_flash` | true | false: no flash grenades | true |
| `zone_big_harder` | true | false: the Big One stays the same | true |

You may also change the texts in `ZED_Notice.luau` and `ZED_Prompts.luau` (same folder), and the sounds in `scripts/ZED_Sounds/`.
Keep the file names.

## Help
<details>
<summary><b>Nothing happens in the game</b></summary>

- Is `ZED_DLC.luau` in your VISE `scripts` folder, and not in `scripts/INSTALL_RELEASES/scripts`?
- Is your VISE 1.2.0 or newer, and your game 1.0.2.1?
- Wait about 20 seconds after loading. During a story mission the mod stays out of the way.
</details>

<details>
<summary><b>I can't drill</b></summary>

- You have to play as **Lucia**.
- You need the drill and at least one charge from Yasmani.
- You can rob the same bank again only after 5 minutes.
</details>

<details>
<summary><b>I can't take the drill from the desk</b></summary>

You have two bags in your hands. Put one down first.
</details>

<details>
<summary><b>The prompt is grey</b></summary>

Something is missing. The prompt says what, for example a card or a breaching charge.
</details>

<details>
<summary><b>The game runs slower than before</b></summary>

Set `zone_cruisers_max` to 2 and `zone_helicopter_enabled` to false.
</details>

<details>
<summary><b>I found a bug</b></summary>

1. Set `logging = true` in `ZED_Settings.luau` and do it again.
2. Open an [issue](https://github.com/lawrencebauda/ZED_BankHeist/issues) here. Say what you did and what went wrong, and add the file `vise.log` from your VISE folder.
   Look through the log first: it can contain folder names from your PC.
</details>

## License
Free to use in your own single-player game. You may **not** upload it again, sell it, or change and reverse engineer the scripts, which are obfuscated.
The settings, texts and sounds named above are yours to change. The full text is in the [End User License Agreement](LICENSE). All rights reserved.

**Want to share it?** Please share the link to this page, not the files.

## Credit
This mod is adapted from the **[Bank Heist Mod by SIEMIPIER](https://github.com/SIEMIPIER/Bank-Heist-Mod)** and changed. The Big One and parts of the
small banks come from it. It is a great mod and worth playing on its own.

- **[sanjooo-wav](https://github.com/sanjooo-wav)**: taking the drill from Yasmani's desk
- **[VISE](https://github.com/letilav0/VISE)**: what the mod runs on
- **[Kerosene](https://github.com/ACDevkit/Kerosene)**: reference lists, and sprinting indoors, found by [Daniel210191](https://github.com/Daniel210191)
- **[Inter](https://github.com/rsms/inter)**: the letters in Yasmani's speech bubble

Their licenses are in [THIRD-PARTY-NOTICES.md](THIRD-PARTY-NOTICES.md).

---
*An unofficial fan-made mod. Not made, supported or approved by Rockstar Games or Take-Two Interactive.*
