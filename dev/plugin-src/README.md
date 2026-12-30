# plugin-src: our renamed companion plugins (naming policy: `ZED_*`)

Everything we ship is named `ZED_*`: scripts (`ZED_DLC.luau`, `lib/ZED_Core/ZED_*.luau`), assets (`ZED_Images`,
`ZED_Sounds`), storage keys, **and plugins**. The upstream plugins are renamed the same way:

| Upstream (reference only, do not ship) | Ours | What changed |
| :--- | :--- | :--- |
| `bhm-alarm-guard.asi` | `ZED_Bank.asi` (source `ZED_Bank/`) | reads `scripts\.data\ZED_DLC.json` (our script's storage file, key `alarm_guard`); log `ZED_Bank.log`; plugin name `ZED_Bank`; copies the save file of the old script name once (0.3.0) |
| `bhm-heist.asi` | `ZED_BigBank.asi` (source `ZED_BigBank/`) | events `bhm_heist*` -> `ZED_Bank_big`, `ZED_Bank_big_here`, `ZED_Bank_big_mod`, `ZED_Bank_big_stack`, `ZED_Bank_big_stacks`, `ZED_Bank_big_bag`; log lines `ZED_BigBank:` |

## Status
- Both plugins are **built and committed**: `INSTALL_DEVELOPMENT/plugins/ZED_Bank.asi` and `INSTALL_DEVELOPMENT/plugins/ZED_BigBank.asi`
  (MinGW-w64, `dev/plugin-src/build.sh`, same flags as upstream; same file sizes as the upstream builds; both export
  `vise_plugin_init`). The unrenamed upstream `bhm-*.asi` were removed from `INSTALL_DEVELOPMENT/plugins/`.
- Not tested in the game from here. Logic test for the heist plugin: `cd ZED_BigBank && g++ -std=c++20
  -Iinclude test.cpp -o t && ./t` (ALL OK).
- Install: copy both `.asi` files into the VISE `plugins\` folder. Expect `ZED_Bank: vault alarm hook active`
  in `vise.log`.
- Rebuild: `dev/plugin-src/build.sh` (MinGW) or `cmake -S plugin-src/<name> -B <folder outside the repo> -A x64` +
  `cmake --build <folder> --config Release` (MSVC).
- Our Luau does not send/handle the `ZED_Bank_big*` events yet (the bridge is not ported), so `ZED_BigBank` stays
  idle. `ZED_Bank` works already: `ZED_DLC.luau` writes `alarm_guard` to its own storage file.
- How upstream ships them: its installer (`Install.ps1`) does not build anything; it copies prebuilt `bin\plugins\*.asi`
  from the release zip next to `vise_core.dll`, and writes a manifest `bhm-install.txt`.

## Credit and licence
Adapted (changed: renamed, retargeted at ZED_BankHeist) from **Bank Heist Mod by SIEMIPIER**,
https://github.com/SIEMIPIER/Bank-Heist-Mod (v1.1.0). Its licence requires public credit wherever this is offered, and
a statement that it was changed; see `reference/BANK HEIST MOD (ORIGINAL)/LICENSE.txt`. `include/` is from VISE (MIT, letilav0).
The `bhm-heist` map card follows SideMissionMarkers and the bag follows IncreasedStashBagSize (MIT, Peron4TheWin).
