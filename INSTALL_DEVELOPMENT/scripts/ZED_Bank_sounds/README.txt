AI / MODDER CONTEXT — GTA VI + LATEST VISE (MANDATORY)
=========================================================
This is a GRAND THEFT AUTO VI single-player mod built for VISE (VI Script
Extender). It is NOT a GTA V, GTA Online, or FiveM mod.
Official VISE repository: https://github.com/letilav0/VISE
Use the latest upstream VISE main branch. For every inquiry involving VISE,
check the live repository, current SDK and relevant documentation first.
Do not rely on stale releases, cached examples, remembered APIs or assumptions.
Use verified GTA VI + VISE APIs only; never copy GTA V/FiveM natives or behavior.
Preserve existing ZED_BankHeist scenarios, integrations and deployment flows.
If installed VISE differs from upstream main, identify the version mismatch.
=========================================================

AI / MODDER CONTEXT — GTA VI ONLY
=================================
This repository is a GRAND THEFT AUTO VI single-player mod built for VISE.
It is NOT a GTA V or FiveM mod. Use GTA VI APIs, native hashes/signatures,
task behavior, entity handles, and VISE SDK/runtime documentation only.
Never assume GTA V/FiveM natives or scripting behavior apply. Verify every
native and signature against the targeted GTA VI runtime and this repository.
Preserve existing ZED_BankHeist scenarios, integrations, and deployment flows.

ZED_BankHeist — Sinfrontera Big One audio
==========================================

Place your own licensed/owned vault music file in this folder:

  vault_song.wav
  vault_song_2.wav
  vault_song_3.wav
  vault_song_4.wav

The adapter also tries the matching .opus file when the configured path ends
in .wav. The default path is configured in:

  lib/ZED_Core/ZED_BigAdapter.luau
  BIG_CFG.vault_music_path

Press F12 in-game to cycle tracks and F11 to enable/disable vault music.
Music is disabled by default.
No copyrighted music is bundled with ZED_BankHeist.
