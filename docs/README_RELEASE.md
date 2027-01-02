> **This is the guide of the first release, 1.0 (build 229).** The current one: [INSTALL_RELEASES/README.md](../INSTALL_RELEASES/README.md).

# 💰 ZED MOD - BANK HEIST Enhanced

**A bank robbery mod for Grand Theft Auto VI (single-player).** Official release 🎆 *My New Year's welcome gift to you!*

Rob **8 small banks** and **1 huge one**, and get away from police who really hunt you.

### [⬇️ Download INSTALL_RELEASES.zip](https://github.com/lawrencebauda/zedmods/releases/download/RELEASE/INSTALL_RELEASES.zip)

> 🥚 **There's an Easter egg.** I won't tell you what, though.

[What's in it](#whats-in-it) · [Install](#install) · [Your first robbery](#your-first-robbery) · [The Big One](#the-big-one) ·
[Tactical Response Unit](#tactical-response-unit) · [Controls](#controls) · [Settings](#settings) · [Help](#help) · [Credits](#credits)

## What's in it
### 🔧 Get the gear
Yasmani now has something new for you.
**You must unlock Yasmani in the story first**, otherwise you can't enter his shop.

### 🏦 Rob the small banks
- The game's bank vaults can now be robbed **whenever you want**, without waiting for the Securicar or calling Yasmani.
- Drill the vault open, grab the cash and run.

### 🏛️ The Big One
The **Sinfrontera National Bank** has active guards, cameras and a vault in the basement.
- Normally you can only visit it during Raul's mission, and after that it's closed. Now you can go back.
- This isn't a bank you can easily rob.
- Find your way into the vault, blow it open and make it rain.

### 🚔 Tactical Response Unit
- Not just a normal NPC squad: fast cruisers that bullets don't stop, and tactical officers with enhanced driving skills.
- A black police helicopter over the bank.
- They don't cheat, they are just better: somebody has to see you first.
- You may see them on the minimap once they respond to the scene.
- At the Big One they are far tougher, more tactical, and some carry a sniper rifle. They keep coming **until you lose your stars**.

### 🎬 Feels like part of the game
It uses the game's own animations, notifications, button prompts, cars and props. No ugly new models: everything should look as native as the game itself.

### 🛡️ Nothing special to do
The mod is completely separate from your game files. Install it, remove it, and your game is as it was. [More about your saves](#is-it-safe-for-my-game-and-my-saves)

## Install
**You need**
- Grand Theft Auto VI, version **1.0.2.1**
- [VISE](https://github.com/letilav0/VISE), version **1.2.0 or newer**
- Yasmani unlocked in the story, or you can't enter his shop

**Download [INSTALL_RELEASES.zip](https://github.com/lawrencebauda/zedmods/releases/download/RELEASE/INSTALL_RELEASES.zip)** (build 229). It is the only file you need, not "Source code". **Build 228 does not start**, replace it if you have it.

1. **Install VISE first**, if you don't have it: get it from **[github.com/letilav0/VISE](https://github.com/letilav0/VISE)** and follow its install steps. The mod can't run without it.
2. **Find your launcher's folder.** It is the right one if you see `vise.ini`, a `scripts` folder and a `plugins` folder next to the launcher's `.exe`.
3. Open `INSTALL_RELEASES.zip` and go into the folder `INSTALL_RELEASES`. Put the files in the matching folders:

   | From the ZIP | Into your launcher's folder |
   | :--- | :--- |
   | everything inside `scripts` | `scripts` |
   | everything inside `plugins` | `plugins` |

   Choose **Replace** if Windows asks.
4. Start the game and walk a few steps. About 20 seconds later Yasmani writes to you.

<details>
<summary><b>Check that your download is the real one</b> (build 229)</summary>

Open PowerShell in the folder with the ZIP and run:
```powershell
Get-FileHash INSTALL_RELEASES.zip -Algorithm SHA256
```
It has to say this (capital letters are fine). If it doesn't, delete the file and download it again from the release page:
```
668ac26a9ccfc82eee2c9c010bc92a16ce96731caa01372846739e61df1d741e
```
</details>


| I want to… | Do this |
| :--- | :--- |
| **Update** | Close the game and do the same steps again. Your progress is kept. If you changed `ZED_Settings.luau`, write down your numbers first, the file is replaced |
| **Remove the mod** | Close the game. Delete `scripts/ZED_DLC.luau`, `scripts/lib/ZED_Core/`, the folders `ZED_Images`, `ZED_Sounds` and `ZED_Licenses` in `scripts/`, and `ZED_DLC.asi` in `plugins/` (older versions: `ZED_Bank.asi` and `ZED_BigBank.asi`) |
| **Start over from zero** | Close the game and delete `scripts/.data/ZED_DLC.json`. That deletes your whole inventory of this mod (drill, drill charges, breaching charges), your progress and the settings you changed in its menu. There is no way back. Your GTA VI save is not touched |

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

- The **red zone** around the bank stays for 5 minutes, at the Big One for 10.
- You can rob the **same bank again** after 5 minutes.
- Robbing the big bank can take your criminal profile down to **Psycho**, but never to Irredeemable.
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
2. **Cut the alarm on the roof.** Now you have **3 minutes**.
3. **Find the blank card** and write it into a **server card** at the PC. That is a puzzle.
4. **Wipe the recordings** in the server room.
5. **Place the charge on the vault door** and run.
6. **Take the money and get away.**

**Good to know**
- Every puzzle gives you 3 tries. Taking damage closes the code puzzle, and so does walking away.
- Guards who see you in a restricted room warn you first. Every warning is shorter than the last.
- You can kick doors in, but on most doors that sets off the alarm.
- When the 3 minutes are over, the alarm goes off without a siren, but the guards and the TRU come for you, and you get stars if you are still there.
- Opening the last door before the vault with explosives sets off the alarm at once.
- Afterwards the bank stays closed for 3 days in the game.

## Tactical Response Unit
When the alarm rings, the TRU comes on top of the game's own police: up to 4 fast cruisers and a black helicopter at a small bank, more at the Big One.
Neither bullets nor crashes stop their cruisers. **Crashes only damage one that you drive yourself**, until the engine dies.

**When you drive away, they chase you**
- They **ram** you and go for the rear corner of your car to **spin you out** (a PIT manoeuvre).
- They try to pass you and drop a **spike strip** right in front of you. Watch the car in front of you, and steer around it!
- At a small bank, **5 stars bring them back**: if you have not lost the first chase, one new cruiser every 30 seconds.
- When they fall behind they catch up, but not forever: **you can escape them**.
- If they are on foot, they run back to their cars and come after you.

**On foot**
- They don't just know where you are: somebody has to **see you** first.
- They throw **flash grenades** at where they see you, or have just seen you.

**At the Big One they are far tougher**
- Every 45 seconds you stay inside, they aim better, push harder and get one more officer.
- Officers who fall are replaced, and they open locked doors. Hiding on the roof? They take the elevator.
- Up to three carry a heavy **FF-50 sniper rifle**. You can take it from them.
- Their helicopter carries **two snipers**, stays on you in a chase, and comes back 2 minutes after you shoot it down.
- They keep coming **until you lose all your stars**.

**Steal one of their cruisers:** you get their spike strips. Press **B** to deploy one behind you, 3 per car.

**How to get rid of them:** lose your stars. Then they walk back to their cars and drive home.

## Controls
| What | Keyboard | Controller |
| :--- | :--- | :--- |
| Yasmani's desk, security PC | **E** | **Y** |
| Drill (hold) | **F** | **Y** |
| Stop drilling | **X**, Backspace, or walk away | **B** |
| In a stolen TRU cruiser: deploy a spike strip | **B** | Set it with `pad_spikes` |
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

**In a file:** open `scripts/lib/ZED_Core/ZED_Settings.luau` with Notepad. Change a number and save, it works right away. What every setting does is explained [here](https://github.com/lawrencebauda/zedmods/blob/main/DEVELOPMENT/scripts/lib/ZED_Core/ZED_Settings.luau).
These are the ones most players want:

| Setting | Normal | What it does |
| :--- | :--- | :--- |
| `heist_seconds` | 80 | Seconds until the alarm after you used the security PC |
| `big_heist_seconds` | 180 | The same at the Big One, after you cut the alarm |
| `red_zone_seconds` | 300 | How long the red zone stays |
| `big_red_zone_seconds` | 600 | The same at the Big One |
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
| `zone_spikes` | true | false: they drop no spike strips | true |
| `strength_cruiser` | 1.0 | 0.5: their cruisers break sooner | 2.0 |
| `zone_far_speed` | 300 | 0: no fast catching up | 300 |
| `zone_flash` | true | false: no flash grenades | true |
| `zone_big_harder` | true | false: the Big One stays the same | true |

You may also change the texts in `ZED_Notice.luau` and `ZED_Prompts.luau` (same folder), and the sounds in `scripts/ZED_Sounds/`.
Keep the file names.

## Is it safe for my game and my saves?
- **It doesn't replace any game files.** Everything is in your VISE folder, and removing the mod takes it out again.
- **Its own progress is in its own file,** separate from the game's saves.
- What you do in the game still counts: money you rob is in your save if you save afterwards. As with any mod, keep a **backup** of your saves.
- **It is light:** it mostly uses what is already in your game. If your PC struggles, see [Help](#help).

## Help
<details>
<summary><b>Nothing happens in the game</b></summary>

- Is `ZED_DLC.luau` in your VISE `scripts` folder, and not in `scripts/INSTALL_RELEASES/scripts`?
- Do you have build 229 or newer? Build 228 does not start. `scripts/ZED_Licenses/BUILD.txt` says which build it is.
- Is your VISE 1.2.0 or newer, and your game 1.0.2.1?
- Walk a few steps, then wait about 20 seconds. During a story mission the mod stays out of the way.
</details>

<details>
<summary><b>I can't drill</b></summary>

- You have to play as **Lucia**.
- You need the drill and at least one charge from Yasmani. Unlock him in the story first, or you can't enter his shop.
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

Set `zone_cruisers_max` to 2 and `zone_helicopter_enabled` to false in the settings file.
</details>

<details>
<summary><b>I found a bug</b></summary>

1. Close the game, so that VISE finishes its file `vise.log`. The mod itself writes nothing into it, but VISE writes its errors there.
2. Open an [issue](https://github.com/lawrencebauda/zedmods/issues) here. Say what you did and what went wrong, which build you have (`scripts/ZED_Licenses/BUILD.txt`), and add the file `vise.log` from your VISE folder.
   Look through the log first: it can contain folder names from your PC.
</details>

## Want to contribute?
Let me know, we can work together on future versions. Open an [issue](https://github.com/lawrencebauda/zedmods/issues) and tell me what you have in mind.

The scripts are readable, but they are still my work: please don't copy or re-upload them. See the [license](#license).

## License
Free to use in your own single-player game. You may **not** upload it again, sell it, copy the scripts or parts of them, or publish a changed version.
The settings, texts and sounds named above are yours to change. The full text is in the [End User License Agreement](../LICENSE). All rights reserved.

**Want to share it?** Please share the link to this page, not the files.

## Credits
This mod is adapted from the **[Bank Heist Mod by SIEMIPIER](https://github.com/SIEMIPIER/Bank-Heist-Mod)** and changed. The Big One and parts of the
small banks come from it. It is a great mod and worth playing on its own.

- **[sanjooo-wav](https://github.com/sanjooo-wav)**: the animation for picking up the drill, hand-coded
- **@l…**: the idea for the Tactical Response Unit's snipers
- **[VISE](https://github.com/letilav0/VISE)**: what the mod runs on
- **[Kerosene](https://github.com/ACDevkit/Kerosene)**: reference lists, and sprinting indoors, found by [Daniel210191](https://github.com/Daniel210191)
- **[Inter](https://github.com/rsms/inter)**: the letters in Yasmani's speech bubble

Their licenses are in [THIRD-PARTY-NOTICES.md](../THIRD-PARTY-NOTICES.md).

**Made with love** ❤️

---
*An unofficial fan-made mod. Not made, supported or approved by Rockstar Games or Take-Two Interactive.*
