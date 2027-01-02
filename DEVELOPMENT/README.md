# ZED MOD - BANK HEIST Enhanced — Development Build

> **WARNING: DEVELOPMENT BUILD — DO NOT DOWNLOAD OR USE FOR NORMAL GAMEPLAY.**
>
> This folder is for the maintainer and controlled testing only. It is not the public player package and is not a performance upgrade. It includes debugging, inspection, ESP overlays, position-editing tools and diagnostic logging that are deliberately removed from the optimized release.
>
> The extra instrumentation can substantially increase runtime work and script-memory use. VISE gives scripts a limited **16 MB** memory budget; exhausting that budget can break mod functionality or destabilize the game. Depending on the scene and enabled diagnostics, the development build may cause severe performance problems or a crash.
>
> **Players: install only the official `INSTALL_RELEASES` package from the GitHub Releases page:** https://github.com/lawrencebauda/zedmods/releases

## What this folder is for

Use `DEVELOPMENT/` only when actively developing or diagnosing ZED MOD - BANK HEIST Enhanced. It contains the working source and testing tools. Changes should be made here first; the player package is generated from this source after testing.

The development build includes, among other things:

- `ZED_Debug.luau` — ESP labels and overlays, debug menu, position editor, object inspection and other visual diagnostics.
- `ZED_Logs.luau` — diagnostic output to `vise.log`, including performance summaries and optional native-call auditing.
- Additional comments and development-only instrumentation used to maintain and troubleshoot the mod.

## Development vs. official release

| Build | Intended use | Diagnostics |
| --- | --- | --- |
| `DEVELOPMENT/` | Maintainer testing only | Included |
| `INSTALL_RELEASES/` | Normal gameplay | Removed from the scripts |

The release generator removes the development-only debug and logging modules and strips development comments. The release is the optimized player build.

## About memory and call counts

Do not use a single unqualified “memory calls” number as a comparison between these builds. The development logger reports several distinct measurements:

- **Game-native calls per frame** — the average number of calls made through the mod's native-call wrapper during the reporting interval.
- **Saved answers** — calls avoided through VISE's `performance.share_answers` mechanism.
- **Script memory high-water mark** — the highest `gcinfo()` value observed in the interval, reported against VISE's 16 MB script-memory budget.
- **Native audit** — optional per-native call totals, enabled by setting `Logs.audit = true`; this is a separate five-second audit and only counts calls through the native wrapper.

These measurements are not interchangeable. In particular, a native-call count is not a memory-read count, and a memory high-water mark is not a count of memory API calls. Values also depend on the game scene, player activity, enabled debug features and measurement interval.

The figures **“about 17,000” for the release and “97,000+” for development have not been verified by benchmark logs committed to this repository**. Do not present them as fixed or independently verified counts. To publish a numerical comparison, capture both builds under the same game version, VISE version, save/location, gameplay sequence, duration and logging configuration, then compare the same metric from each run.

## Safe testing procedure

1. Keep a backup of the working player package and your VISE configuration.
2. Use the development build only when you need its diagnostics.
3. Reproduce the same gameplay sequence when comparing performance.
4. Save the complete `vise.log` from each run and record the game version, VISE version, build identifier, scene and test duration.
5. Return to the official `INSTALL_RELEASES` package for normal gameplay.

## Public release

For installation instructions, requirements, controls, gameplay details and the verified player package, read the [official player guide](../INSTALL_RELEASES/README.md).

Download public builds only from the official [GitHub Releases page](https://github.com/lawrencebauda/zedmods/releases). Do not redistribute this development folder as the player release.
