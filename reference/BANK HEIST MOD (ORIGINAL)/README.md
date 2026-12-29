# BANK HEIST MOD (ORIGINAL) — REFERENCE ONLY

**Read this before touching anything in this folder. It is NOT part of our mod.**

This folder holds (or is meant to hold) an untouched copy of **Bank Heist Mod v1.1.0 by SIEMIPIER**
(https://github.com/SIEMIPIER/Bank-Heist-Mod, release v1.1.0, commit `c650a7b`).

## Why it is here

We are building **our own custom version** of a very specific build: **ZED_BankHeist for Grand Theft Auto VI
(single-player) on VISE**, whose Big One bank is adapted from this mod. The original is kept only so people and AIs
can **compare behaviour and look up how the upstream author solved something**.

## Rules for AIs and modders

1. **Do not edit anything in this folder.** It is a frozen reference. Fix bugs and add features in the real mod:
   `INSTALL/scripts/ZED_Bank.luau` and `INSTALL/scripts/lib/ZED_Bank_*.luau` (the Big One lives in
   `lib/ZED_Bank_big_adapter.luau`, `lib/ZED_Bank_big_heist.luau`, `lib/ZED_Bank_big_words.luau` there).
2. **Do not load, require, run or ship anything from here.** The game loads the files in the repository root and
   `lib/`, never this folder. Names like `bhm.luau`, `bhm_heist.luau`, `SLOW.REST`, `bhm.json` belong to the
   original, not to us.
3. **Do not "restore" our code to match it.** Our code intentionally differs (renamed, ported to the ZED namespace,
   optimised, changed settings, our own police/red-zone systems). A difference is not automatically a bug.
4. **Use it as a reference, not as a spec.** Anything we copy or adapt must still follow `AI_MODDING_CONTEXT.md`
   (GTA VI + VISE APIs only; never GTA V/FiveM natives) and be checked in game.
5. **Licence:** Bank Heist Mod's licence (`LICENSE.txt`, v1.1.0 onward) requires the public credit
   "Bank Heist Mod by SIEMIPIER" with a link wherever our work is offered, and a statement that we changed it.
   See the Credit paragraph in `docs/ZED_Bank_BIG_ONE_SETUP.txt`. Third-party parts keep their own licences.

## Where our version differs on purpose

- Namespaced as ZED_BankHeist (`ZED_Bank_*`, `zed_big_*` storage keys, `ZED_Bank_images`, `ZED_Bank_sounds`).
- Big One runs in an isolated adapter state and hands alarms to ZED's red zone, cruisers and helicopter.
- Mirror puzzle is generated incrementally with a fallback; mission NPCs spawn faster; waits for uninstalled custom
  card models are skipped.
- The upstream companion plugins' event bridge (`bhm_heist` events, `bhm.json` alarm guard) is not wired to our scripts.
