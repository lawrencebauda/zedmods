# ZED_BankHeist (GTA VI single-player, built on VISE)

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
