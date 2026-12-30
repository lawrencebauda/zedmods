#!/usr/bin/env bash
# Builds the two ZED_Bank_* companion plugins with MinGW-w64 (the same one-liner the upstream Bank Heist Mod used;
# the results match the upstream builds' size byte for byte). Needs: x86_64-w64-mingw32-g++ (Ubuntu: g++-mingw-w64-x86-64).
# Output goes to ../../INSTALL_DEVELOPMENT/plugins/. Windows users can use CMake + MSVC instead (see README.md).
set -euo pipefail
cd "$(dirname "$0")"
for p in ZED_Bank_big_heist ZED_Bank_alarm_guard; do
  (cd "$p" && x86_64-w64-mingw32-g++ -std=c++20 -O2 -shared -static -s -Iinclude src/main.cpp -o "../../../INSTALL_DEVELOPMENT/plugins/$p.asi")
  echo "built INSTALL_DEVELOPMENT/plugins/$p.asi"
done
