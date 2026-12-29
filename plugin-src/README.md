# plugin-src: our renamed companion plugins (naming policy: `ZED_Bank*`)

Everything we ship is named `ZED_Bank*`: scripts (`ZED_Bank.luau`, `lib/ZED_Bank_*.luau`), assets (`ZED_Bank_images`,
`ZED_Bank_sounds`), storage keys, **and plugins**. The upstream plugins are renamed the same way:

| Upstream (reference only, do not ship) | Ours | What changed |
| :--- | :--- | :--- |
| `bhm-alarm-guard.asi` | `ZED_Bank_alarm_guard.asi` (source `ZED_Bank_alarm_guard/`) | reads `scripts\.data\ZED_Bank.json` (our script's storage file, key `alarm_guard`); log `ZED_Bank_alarm_guard.log`; plugin name `ZED_Bank_alarm_guard` |
| `bhm-heist.asi` | `ZED_Bank_big_heist.asi` (source `ZED_Bank_big_heist/`) | events `bhm_heist*` -> `ZED_Bank_big`, `ZED_Bank_big_here`, `ZED_Bank_big_mod`, `ZED_Bank_big_stack`, `ZED_Bank_big_stacks`, `ZED_Bank_big_bag`; log lines `ZED_Bank_big_heist:` |

## Status
- Sources are renamed and committed. The upstream `bhm-*.asi` in `plugins/` are **unrenamed upstream builds**: they do
  not work with our scripts (wrong storage file / event names). **Install the rebuilt `ZED_Bank_*.asi` instead and do
  not load both** (two hooks on the same vault-alarm handler).
- Builds must be made on Windows (MSVC): the sandbox that edited this has no `windows.h`. Linux only runs the logic
  test: `cd ZED_Bank_big_heist && g++ -std=c++20 -Iinclude test.cpp -o t && ./t` (passes: ALL OK).
- Build: `cmake -S plugin-src/ZED_Bank_alarm_guard -B <folder outside the repo> -A x64` then
  `cmake --build <folder> --config Release`; same for `ZED_Bank_big_heist`. Copy the `.asi` into the runner's
  `bin\plugins\` (and then into `plugins/` here).
- Our Luau does not send/handle the `ZED_Bank_big*` events yet (the bridge is not ported). `ZED_Bank_alarm_guard`
  works as soon as it is built: `ZED_Bank.luau` already writes `alarm_guard` to its own storage file.

## Credit and licence
Adapted (changed: renamed, retargeted at ZED_BankHeist) from **Bank Heist Mod by SIEMIPIER**,
https://github.com/SIEMIPIER/Bank-Heist-Mod (v1.1.0). Its licence requires public credit wherever this is offered, and
a statement that it was changed; see `BANK HEIST MOD (ORIGINAL)/LICENSE.txt`. `include/` is from VISE (MIT, letilav0).
The `bhm-heist` map card follows SideMissionMarkers and the bag follows IncreasedStashBagSize (MIT, Peron4TheWin).
