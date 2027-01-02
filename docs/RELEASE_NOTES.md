![ZED MOD - BANK HEIST Enhanced 1.2](https://raw.githubusercontent.com/lawrencebauda/zedmods/main/docs/media/banner.jpg)

# ZED MOD - BANK HEIST Enhanced 1.2

Rob **8 small banks** and **1 huge one**, and get away from police who really hunt you. And now there is **Renzu**.

> 🛡️ **This download contains no GTA VI files of any kind.** It is only the mod's own scripts, plugins, pictures and sounds. The cars, characters, props and animations you see come from your own copy of the game, and no game file is replaced.

![A chase with the Tactical Response Unit](https://raw.githubusercontent.com/lawrencebauda/zedmods/main/docs/media/chase.webp)

## Install
You need Grand Theft Auto VI **1.0.2.1** and [VISE](https://github.com/letilav0/VISE) **1.2.0 or newer**. Close the game and its launcher first.

- **The easy way:** download **`ZED_MOD_Setup.exe`** and click through with **Next**. It finds your launcher's folder, keeps your progress and puts the old version into `ZED_Backup`. Windows may say "Windows protected your PC", because the installer is not signed.
- **By hand:** download **`ZED_MOD.zip`** and copy what is inside `scripts` and `plugins` into the folders of the same name in your launcher's folder. Choose **Replace** if Windows asks.

Ignore "Source code (zip)" and "Source code (tar.gz)" below: GitHub adds them by itself, and they are not the mod.

**Updating by hand?** Your progress is kept, but `ZED_Settings.luau` is replaced, so write down your own numbers first. Coming from release **1.0**, delete `plugins/ZED_Bank.asi` and `plugins/ZED_BigBank.asi` as well.

<details>
<summary><b>Check that your download is the real one</b> (build 2027-01-01.316)</summary>

In PowerShell, in the folder with the file: `Get-FileHash ZED_MOD_Setup.exe` or `Get-FileHash ZED_MOD.zip`. It has to show exactly this, in capital letters. If not, delete the file.

```text
ZED_MOD_Setup.exe  661ca7400f22cb75c8c1042364827a2624e83f607518046c24e180ac552bfadc
ZED_MOD.zip        470eb76b60b981a39e28f0942bc39f273752868a17a81f60b222d01c3cdaa6bb
```
</details>

**Virus scan:** [`ZED_MOD.zip` at VirusTotal](https://www.virustotal.com/gui/file/470eb76b60b981a39e28f0942bc39f273752868a17a81f60b222d01c3cdaa6bb)

How to play, controls and settings: [README of 1.2](https://github.com/lawrencebauda/zedmods/blob/main/docs/README_RELEASE_1.2.md)

## New: Renzu
- **Somebody you don't know writes to you.** Meet him in Little Cuba: his icon on the minimap shows you the way, wherever you are.
- **He has a song on the car radio**, and his name when you look at him.
- **His trunk is the shop now.** The drill, the drill charges and the breaching charge lie in his black Thrax. You no longer need Yasmani's shop.
- **Don't touch his car.** He gets out, he is faster than you think, and one punch is enough.

## The Big One
- **No more crash in the vault.** The mod reads how much room the game has left and keeps some free, and there is a switch for slower PCs (`low_spec`, also in the menu).
- **Only the breaching charge opens the vault**, and Jason can place it as well now. The first one is free, every other one costs $250,000. C4 opens the garage gate.
- **Alarm not cut? The red zone reaches 2 miles**, and you cannot lose your stars inside it. With the alarm cut it is only the bank itself.
- Forced doors and the blast of the vault always set off the bank's alarm. With the vault open, the police push much faster.
- Its helicopter comes back after you shot it down, sooner each time.
- It closes behind you once you have robbed it or its alarm went off: locked and empty for 3 days in the game.
- The bag holds whole piles again, and no table is filled up with money you already took.
- At most 5 stars, held for 30 minutes.

## Police and chases
- **Die or get arrested and it is over:** the red zone, the countdown and our police are gone when you are back.
- Switch between Jason and Lucia in a chase, and the police stay after the one you are now.
- A stolen TRU cruiser gets the best parts, stays bulletproof, keeps its spike strips, and its trunk holds a Zombix.
- Your car stays on the road in a chase, and cruisers no longer lean on it.

## Also new
- **A notice when a new release is out.** Once per start the mod asks GitHub for the number of the newest release, nothing else. `update_notice = false` switches it off.
- **In the menu, under Inventory:** complete the first mission at once, reset your mission progress, or delete your whole inventory of this mod.

Everything in short: [changelog](https://github.com/lawrencebauda/zedmods/blob/main/CHANGELOG.md)

## Found a bug?
Open an [issue](https://github.com/lawrencebauda/zedmods/issues) and tell me what happened. The number of your build is in `scripts/ZED_Licenses/BUILD.txt`.

## Credits
Adapted from the **[Bank Heist Mod by SIEMIPIER](https://github.com/SIEMIPIER/Bank-Heist-Mod)** and changed. **[sanjooo-wav](https://github.com/sanjooo-wav)**: the hand-coded animation for picking up the drill. All credits: [README](https://github.com/lawrencebauda/zedmods#credit)

© 2027 LAWRENCE BAUDA. All rights reserved. Free for your own single-player game; **no re-uploads, no selling, no copying of the code** ([license](https://github.com/lawrencebauda/zedmods/blob/main/LICENSE)). Please share the link to this page, not the files.

*An unofficial fan-made mod. Not made, supported or approved by Rockstar Games or Take-Two Interactive.*
