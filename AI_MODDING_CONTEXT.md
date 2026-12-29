# GTA VI + VISE Mod — AI / Modder Context (Authoritative)

**Project:** ZED_BankHeist  
**Game:** Grand Theft Auto VI (GTA VI), single-player  
**Mod framework/runtime:** VISE (VI Script Extender) — use the latest upstream version  
**VISE repository:** https://github.com/letilav0/VISE

## Mandatory project identity

This is a **GRAND THEFT AUTO VI MOD BUILT FOR VISE**. It is NOT a GTA V, GTA Online, or FiveM mod.

This instruction applies to every AI inquiry, code review, debugging session, implementation, refactor, documentation change, and contribution in this repository.

## Mandatory VISE version policy

- Use the **latest version available on the official VISE repository's `main` branch**: https://github.com/letilav0/VISE
- Do not assume an old release, cached SDK, copied API snippet, or remembered VISE behavior is current.
- At the start of each inquiry that depends on VISE behavior, inspect the live upstream VISE repository and its current SDK/docs. Check the current `main` commit and relevant files.
- Treat upstream `main` as the latest development source unless the user explicitly pins the project to a particular release or commit.
- If the local installed VISE runtime differs from upstream `main`, identify the mismatch. Do not silently claim a newer API is available in the user's installed runtime.
- Never invent VISE APIs, Luau globals, native hashes, signatures, task indices, or runtime behavior. Verify them in the current VISE source/SDK and this project's actual integration.
- Record the upstream commit used when a change depends on a specific VISE API. Re-check upstream before future changes; do not treat the recorded commit as permanently latest.

**Upstream snapshot checked for this instruction update:** `d6c6ff2f68edd11b2ecbb37ee2e9849e6f02a056` on `main`, dated 2026-12-29. This is a traceability reference only; always check the live branch for newer commits.

## GTA VI compatibility rules

- Use GTA VI APIs, native hashes, signatures, task behavior, entity handles, memory layouts, and runtime semantics only.
- Use VISE SDK/runtime documentation and this repository's existing wrappers and conventions as primary references.
- Never copy GTA V/FiveM natives, namespaces, hashes, signatures, offsets, scripting assumptions, or examples into this project merely because names look similar.
- Do not assume GTA V compatibility. Independently verify every proposed native and signature against the targeted GTA VI runtime and the current VISE implementation.
- If a requested behavior is described using GTA V terminology, translate the desired behavior—not the GTA V implementation—and establish the correct GTA VI/VISE method first.
- Clearly mark anything that cannot be verified. Do not present guesses as tested facts.

## Preserve the existing mod

- Preserve existing ZED_BankHeist scenarios, deployment flows, integrations, configuration, UI, assets, and working behavior unless the user explicitly requests a change.
- Inspect related source files and existing runtime flows before editing. Keep changes integrated; do not create disconnected replacement implementations.
- Treat **STABLE - BEFORE MERGE - ORIGINAL DESIGN.zip** as a historical behavior reference when relevant, not as evidence of GTA V APIs.
- Distinguish implemented, source-verified, build-tested, and in-game-tested results.

## Official VISE references

- Main repository (latest upstream): https://github.com/letilav0/VISE
- Luau SDK definitions: https://github.com/letilav0/VISE/blob/main/sdk/luau/vise.d.luau
- Modding guide: https://github.com/letilav0/VISE/blob/main/docs/modding-guide.md
- Luau cookbook: https://github.com/letilav0/VISE/blob/main/docs/luau-cookbook.md
- Gameplay libraries: https://github.com/letilav0/VISE/blob/main/docs/gameplay-libs.md
- Changelog: https://github.com/letilav0/VISE/blob/main/CHANGELOG.md

**Instruction to every AI assistant and modder:** Before answering or changing code, recognize this repository as a GTA VI mod that uses VISE, check the latest relevant VISE source/docs, and use GTA VI + VISE-compatible APIs only. Never confuse this project with GTA V/FiveM.


## Kerosene databases (reference data) — KEROSENE DATABASE REFERENCE

Kerosene (https://github.com/ACDevkit/Kerosene, v0.15.0-alpha, GTA VI build 1.0.2.1) publishes game databases as plain text in its `data/` folder.
Use them to look up model names, 64-bit model keys, weapon/item/part hashes and map coordinates. Kerosene is **not** a
dependency of this mod: copy the value you need into the script as a constant and confirm it in game.
Every `.luau` file in this repository carries a header comment pointing here.

| File (raw URL prefix `https://raw.githubusercontent.com/ACDevkit/Kerosene/main/data/`) | Format | Use for |
| :--- | :--- | :--- |
| `peds.txt` | `category\|model name` | ped models (SWAT & Tactical, Service & Workers incl. bank tellers, ...) |
| `vehicles.txt` | `category\|model name` | cruisers, helicopters, getaway cars |
| `weapons.txt` | `0xHASH\|name\|category\|maker\|class\|caliber` + `variant` rows | weapon hashes (e.g. Fairview Kalinga .50 = `0x29EB8AE0`) |
| `items.txt` | `0xHASH\|name\|category\|group` | inventory/loot item hashes |
| `objects.txt` | `category\|prop model name` | prop names (not exhaustive) |
| `vehicle_parts.txt` | `S\|slot\|group\|name`, `P\|item\|name`, `K\|model\|kit\|name\|presets` | mod slots/parts (armour, paint, tyres) |
| `vehicle_model_parts.txt` | `model\|item hashes` | parts each model's kits use |
| `locations.txt`, `locations_surveyed.txt` | `id\|x\|y\|z\|...` | map coordinates, hotel doors |
| `locales/en-US.ini` | `key=English` | display names for every model/weapon/text |
| `research/*.md` | notes | wanted/heat/vehicle/weapon/police behaviour findings |

Rules: treat entries as reference, not proof (some model names are rejected by the game; the armour parts are
refused by the plain VISE add call); never copy Kerosene C++ natives or ViceHook exports into Luau.

## REFERENCE-ONLY WARNING: "reference/BANK HEIST MOD (ORIGINAL)"

`reference/BANK HEIST MOD (ORIGINAL)/` holds an untouched copy of **Bank Heist Mod v1.1.0 by SIEMIPIER**
(https://github.com/SIEMIPIER/Bank-Heist-Mod, commit `c650a7b`). It is a **reference only**. This repository builds a
**custom version of one very specific build (ZED_BankHeist for GTA VI on VISE)**; the Big One is adapted from it.

- Never edit, load, require or ship anything from that folder; never "restore" our code to match it. Differences are
  intentional (see that folder's `README.md`).
- Its names (`bhm.luau`, `bhm_heist.luau`, `bhm.json`, `bhm_*`) are not ours; ours are `ZED_Bank_*` / `zed_big_*`.
- Look things up there when something looks wrong, then fix it in our files. Check its licence (credit "Bank Heist Mod
  by SIEMIPIER" with a link wherever we publish; say we changed it) before adapting code, and never copy GTA V/FiveM
  natives.


## Naming policy: everything is `ZED_Bank*`

Scripts, libs, assets, storage keys and **plugins** use the `ZED_Bank` prefix (`ZED_Bank.luau`, `lib/ZED_Bank_*.luau`,
`INSTALL/scripts/ZED_Bank_images/`, `INSTALL/scripts/ZED_Bank_sounds/`, `INSTALL/plugins/ZED_Bank_*.asi`, events `ZED_Bank_big*`). Names starting `bhm` belong to
the upstream reference mod: never ship them, never wire our scripts to them. Companion plugin sources live in
`plugin-src/` (see its README); built `INSTALL/plugins/ZED_Bank_*.asi` come from `plugin-src/build.sh` (MinGW-w64).
A new file/plugin/event/storage key without the prefix is a bug.

## Shared files: require them, do not copy

`lib/ZED_Bank_core.luau` is the mother file. Any file of the mod gets the same tables with `local Core = require("ZED_Bank_core")`:
`Core.CFG` (settings), `Core.N` + `Core.nat` (natives), `Core.log`, `Core.dist`, `Core.player`, and the shared state `Core.SLOW`,
`Core.S`, `Core.VAULTS`. On top of it stand `ZED_Bank_input` (keyboard, controller), `ZED_Bank_sound`, `ZED_Bank_custom_prompt` (every
prompt the mod shows), `ZED_Bank_hud` (everything else drawn on the screen), `ZED_Bank_evacuation`, `ZED_Bank_shop` (Yasmani),
`ZED_Bank_vaults` (the eight banks), `ZED_Bank_bank_state` (what stays after a robbery or a loaded save), `ZED_Bank_drilling` and
`ZED_Bank_menu`. How each is used is at its top. `ZED_Bank.luau` itself is the main loop: what runs, and in which order.

- Which vaults are paid is not kept over a restart or reload. That is on purpose, do not "fix" it (`Shop.save_kit`).

- VISE caches a module per script, so all files share one state. No circular requires: core requires no file of ours except settings
  and the fallback configs; the shared files never require `ZED_Bank.luau`, a `runtime_*` file or the Big One.
- `ZED_Bank.luau` must stay under 256 KiB and 200 top-level locals: put new shared code into a module.
- The Big One keeps its own settings and native table (`big_one`, `BIG_CFG`, `BIG_N` in the adapter).
- The Big One is cut by topic into `ZED_Bank_big_<data|loot|cards|puzzles|doors|door_esp|rooms|people|breach>.luau`. `ZED_Bank_big_heist.luau`
  loads them in that order; they call each other through the Big One's own `SLOW` table. Door behaviour: `ZED_Bank_big_doors.luau`.
- VISE watches at most 64 modules per script for hot reload; with VISE's own libraries the mod is at 55.
