![ZED MOD - BANK HEIST Enhanced 1.2: Lucia shoots at a TRU cruiser that has just dropped a spike strip](media/banner.jpg)

# ZED MOD - BANK HEIST Enhanced 1.2

**Rob the 8 small banks of Leonida and the huge Sinfrontera National Bank, and get away from police who really hunt you.** Get your drill from Renzu, buy
yourself time at the security PC, open the vault, take the cash and be gone before the alarm rings.

**New in 1.2: Renzu.** Somebody you don't know writes to you. He waits in Little Cuba in a black Thrax, and everything you need for a robbery lies in its trunk.
See [Renzu](#renzu).

![A chase with the Tactical Response Unit: through a roadblock, a spike strip, a shootout side by side](media/chase.webp)

### [Download the mod (Releases)](https://github.com/lawrencebauda/zedmods/releases)

> **Requires VISE 1.2.0 or newer.** The mod does nothing without it: install VISE first and check that it runs.
>
> **Only download it from the link above.** Copies on other sites may contain viruses.
>
> **Only Lucia can drill the small vaults.** Everything else, the breaching charge at the big bank too, works with Jason as well.

Single player only. Scripts for VISE and two small plugins. Contains **no game files**, and none of yours is replaced. Animations, prompts, notices, cars and people
are the game's own.

Adapted from the **[Bank Heist Mod by SIEMIPIER](https://github.com/SIEMIPIER/Bank-Heist-Mod)** and changed.

[Requirements](#requirements) · [Install](#install) · [How to play](#how-to-play) · [The Big One](#the-big-one) · [The police](#the-police) · [Renzu](#renzu) ·
[Controls](#controls) · [Settings](#settings) · [Uninstall](#uninstall) · [Known issues](#known-issues) · [License](#license)

## Requirements

- Grand Theft Auto VI **1.0.2.1**. On any other version the plugin switches itself off.
- **[VISE](https://github.com/letilav0/VISE) 1.2.0 or newer**, installed and working.
- Windows 10 or 11.
- No other mod that changes the same banks, such as the original Bank Heist Mod.
- No story progress needed. You don't have to have unlocked Yasmani's shop.

## Install

**The easy way**

1. Close the game and its launcher.
2. Download **`ZED_MOD_Setup.exe`** from the [releases page](https://github.com/lawrencebauda/zedmods/releases).
3. Start it and click through with **Next**. It finds your launcher's folder by itself. If it does not, choose the folder with `vise.ini` in it.
4. Start the game as usual and walk a few steps. About 20 seconds later the first message comes.

Windows may say "Windows protected your PC", because the installer is not signed.

**By hand**

1. Close the game and its launcher, and download **`ZED_MOD.zip`** from the same page.
2. Find your launcher's folder: `vise.ini`, `scripts` and `plugins` are in it.
3. Copy what is inside the ZIP's `scripts` folder into `scripts`, and what is inside `plugins` into `plugins`. Choose **Replace** if Windows asks.

**Updating:** do the same again. Your progress is kept. Your settings file is replaced: the installer puts the old version into `ZED_Backup`, by hand you write down
your own numbers first. Coming from release **1.0** by hand, also delete `plugins/ZED_Bank.asi` and `plugins/ZED_BigBank.asi`.

<details>
<summary><b>Check that your download is the real one</b> (build 2027-01-01.316)</summary>

In PowerShell, in the folder with the file: `Get-FileHash ZED_MOD_Setup.exe` or `Get-FileHash ZED_MOD.zip`. It has to show exactly this, in capital letters. If not, delete the file.

```text
ZED_MOD_Setup.exe  661ca7400f22cb75c8c1042364827a2624e83f607518046c24e180ac552bfadc
ZED_MOD.zip        470eb76b60b981a39e28f0942bc39f273752868a17a81f60b222d01c3cdaa6bb
```
</details>

**Virus scan:** [`ZED_MOD.zip` at VirusTotal](https://www.virustotal.com/gui/file/470eb76b60b981a39e28f0942bc39f273752868a17a81f60b222d01c3cdaa6bb)

## How to play

1. **Get your drill.** Wait for the messages and follow the icon on the minimap to Little Cuba. Open the trunk of the black Thrax, which is in the front of the car, and take the
   drill. It comes with 2 charges. Every small vault costs one.
2. **Go into one of the eight small banks** as Lucia.
3. **Use the security PC.** It takes 4 seconds, switches off the cameras and gives you **80 seconds** until the alarm rings. Without it, the alarm rings soon after you
   start to drill.
4. **Drill the vault.** Hold the drill key for about 15 seconds. You can let go and go on later.
5. **Take the cash and get out.** Gone before the time is up means no stars.

| What happens | What you get |
| :--- | :--- |
| You are gone when the time is up | Alarm and police at the bank, no stars for you |
| You are still there when the time is up | Alarm, police and 4 stars |
| You walk back into the red zone | 4 stars |
| Somebody is about to report you | Stop them, or the alarm rings early |
| You die or get arrested | It is over: red zone, countdown and our police are gone |

The red zone around a small bank stays for 5 minutes. After 5 minutes you can rob the same bank again. Getting away without any stars counts toward "Professional" in
the game's criminal profile.

## The Big One

The **Sinfrontera National Bank** is a robbery of its own: guards, cameras, key cards, more than 100 doors and a vault in the basement.

**First you need a breaching charge.** Renzu offers it once you have shown what you can do: either rob one bank the loud way, take out 3 of the officers and get 300 metres
away, or rob 3 different banks. The first charge is free.

1. **Find the security card.** It opens most of the locked doors and lies somewhere else each time. Cards glow in the game's Focus view.
2. **Cut the alarm on the roof.** From then on you have **3 minutes**.
3. **Find the blank card** and write it into a **server card** at the PC.
4. **Wipe the recordings** in the server room.
5. **Place the breaching charge on the vault door** and step back. Nothing else opens it.
6. **Take the money and get away.** One press takes a whole pile, and a bag holds $140,000.

**Good to know**

- C4 opens the garage gate. It also tells everybody that you are there.
- With the alarm **not** cut, the red zone reaches **2 miles**, and you cannot lose your stars inside it. With the alarm cut, it is only the bank itself.
- You can have at most 5 stars for the first 30 minutes after you reach them.
- Once the vault is open, the police come down to you much faster.
- Kicking or blowing open a door rings the bank's alarm.
- Afterwards the bank is closed for 3 days in the game. Its doors are locked and nobody is inside.

## The police

On top of the game's own police, the mod sends its **Tactical Response Unit (TRU)**.

![Three black TRU cruisers behind Jason and Lucia](media/tru_cruisers.jpg)

- **At a small bank:** up to 4 fast cruisers and a black helicopter. Still wanted with 5 stars? They come back.
- **At the Big One:** more officers the longer you stay, some with sniper rifles. They patrol the basement and take the elevator to the roof. Two snipers sit in the
  helicopter. Shoot it down and the next one comes, sooner each time.
- **In a chase:** they ram you, spin you out and drop spike strips in front of you.

![On bare rims after a spike strip, sparks flying](media/blown_tyres.jpg)

- **On foot:** they throw flash grenades to where they last saw you.
- **They don't cheat.** Somebody has to see you first, and you can always escape.
- **Steal one of their cruisers:** it is bulletproof, has the best parts and 3 spike strips for you to drop. Look into its trunk.
- **Switch between Jason and Lucia** in a chase and they go on after the one you are now.

![Side by side with a TRU cruiser, the officer leans out of the window](media/side_by_side.jpg)

## Renzu

He sits in his black Thrax by the black market in Little Cuba, with his music on.

| In his trunk | Price |
| :--- | ---: |
| The drill with 2 charges | Free |
| 2 drill charges | $2,500 |
| 4 drill charges | $4,800 |
| 8 drill charges | $9,000 |
| Breaching charge for the Big One | $250,000, the first one is free |

**Don't touch him or his car.** He gets out, he is faster than you think, and one punch is enough.

## Controls

| Action | Keyboard | Controller |
| :--- | :--- | :--- |
| Renzu's trunk, open and close | **F** | **Y** |
| In the open trunk: take the drill, the shop | **E** | **D-pad right** |
| Choose and leave in the shop | **1** to **4**, **Backspace** | **A**, **X**, **Y**, **RB**, **B** |
| Security PC | **E** | **Y** |
| Drill (hold), stop | **F**, **X** | **Y**, **B** |
| Puzzles | **W A S D** or arrow keys, **Enter** | **D-pad**, **A** |
| Spike strip from a stolen TRU cruiser | **B** | none, set `pad_spikes` |
| The Big One: language, music, next song | **F10**, **F11**, **F12** | |

## Settings

**In the game:** VISE's menu (**Insert**, on older installs **F4**) > *Extensions & Custom Menus* > **ZED MOD ‑ Enhanced**.

- **Mission:** skip the check for the story mission, and a switch for slower PCs.
- **Inventory:** get the drill at once, complete the first mission, play the missions again, or delete everything you have from this mod.
- **Audio:** how loud the sounds of the mod are.
- **Controls:** your own keys and buttons.

**In the file:** `scripts/lib/ZED_Core/ZED_Settings.luau`. What every line does is explained in [the same file of the testing version](https://github.com/lawrencebauda/zedmods/blob/main/DEVELOPMENT/scripts/lib/ZED_Core/ZED_Settings.luau). Close the game before you change it. Some of them:

| Setting | Default | What it does |
| :--- | ---: | :--- |
| `heist_seconds` | 80 | Seconds until the alarm after the security PC |
| `big_heist_seconds` | 180 | The same at the Big One after the alarm on the roof is cut |
| `drill_seconds` | 15 | How long you drill |
| `drill_minigame` | false | The drill minigame instead of holding the key |
| `zone_cruisers_max` | 4 | Cruisers at a small bank |
| `zone_helicopter_enabled` | true | Our helicopter |
| `big_red_zone_metres` | 3219 | How far the red zone of the Big One reaches when its alarm was not cut |
| `big_closed_days` | 3 | Days in the game the Big One stays closed |
| `renzu_fights` | true | Renzu defends himself and his car |
| `low_spec` | false | For slower PCs: the money in the big vault comes one table at a time |
| `update_notice` | true | Once per start the mod asks GitHub for the newest release. false = it never goes online |

**Music in the big vault:** the mod brings none. Put a song of your own into `scripts/ZED_Sounds/` as `vault_song.wav` and press **F11** at the Big One.

## Uninstall

- **Installed with the setup:** Windows settings > *Apps* > **ZED MOD ‑ Enhanced**.
- **By hand:** delete `scripts/ZED_DLC.luau`, the folders `scripts/lib/ZED_Core`, `scripts/ZED_Images`, `scripts/ZED_Sounds` and `scripts/ZED_Licenses`, and
  `plugins/ZED_DLC.asi` and `plugins/ZED_Update.asi`. A song of your own lies in `ZED_Sounds`, save it first.

Your progress in the mod stays in `scripts/.data/ZED_DLC.json`. Delete that file too if you want to start from zero. Your game's saves are not touched.

## Known issues

- **Closed Big One and your saves:** the 3 days are kept by the mod, not by your save. Load another save from within these days and the bank is still closed. *Inventory > reset
  your mission progress* opens it again.
- **Loading a later save in the middle of a chase:** the red zone of that bank stays until its time is over.
- **The police radio is silent while our helicopter flies.** The game took it for an unidentified aircraft and said so all the time.
- **Jason and the drill:** `jason_can_drill = true` lets him try. Not tested, the animations are made for Lucia.
- **Languages:** the Big One is translated into German, French and Spanish, most other texts are English only.
- The game may hitch once when the mod plays its first sound.
- Made and tested on GTA VI 1.0.2.1 with VISE 1.2.6.

**Found something else?** Open an [issue](https://github.com/lawrencebauda/zedmods/issues), tell me what you did and attach `vise.log` from your launcher's folder. Look through it first, it
can contain folder names from your PC. The number of your build is in `scripts/ZED_Licenses/BUILD.txt`.

## License

© 2027 LAWRENCE BAUDA. All rights reserved. Free for your own single-player game. **No re-uploads, no selling, no copying of the code, no changed versions.** You may change settings, texts and
sounds for yourself. Full text: [LICENSE](https://github.com/lawrencebauda/zedmods/blob/main/LICENSE). Want to share it? Share the
[link to this page](https://github.com/lawrencebauda/zedmods), not the files.

**Credits**

- **[Bank Heist Mod by SIEMIPIER](https://github.com/SIEMIPIER/Bank-Heist-Mod):** this mod is adapted from it and changed.
- **[sanjooo-wav](https://github.com/sanjooo-wav):** the hand-coded animation for picking up the drill.
- **[VISE](https://github.com/letilav0/VISE):** the script extender that makes it possible.
- **[Kerosene](https://github.com/ACDevkit/Kerosene):** reference data, not needed to play.
- **[Inter](https://github.com/rsms/inter):** the typeface in Renzu's messages.

Everything else: [third-party notices](https://github.com/lawrencebauda/zedmods/blob/main/THIRD-PARTY-NOTICES.md).

*An unofficial fan-made mod. Not made, supported or approved by Rockstar Games or Take-Two Interactive.*
