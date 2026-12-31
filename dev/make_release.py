#!/usr/bin/env python3
"""Makes INSTALL_RELEASES/ from INSTALL_DEVELOPMENT/: the same files, with every debug ESP and the log switched off,
and the times players get (TIMES below; the testing copy has short ones).
Run it after every change to INSTALL_DEVELOPMENT/ (python3 dev/make_release.py). Never edit INSTALL_RELEASES/ by hand: it is made anew each time."""
import filecmp, pathlib, re, shutil, sys

# the user wants every sound in mono: dev/make_mono.py turns new ones into it
def check_mono():
    import glob, os, sys, wave
    folder = os.path.join(os.path.dirname(os.path.abspath(__file__)), "..", "INSTALL_DEVELOPMENT", "scripts", "ZED_Sounds")
    bad = [os.path.basename(f) for f in glob.glob(os.path.join(folder, "*.wav")) if wave.open(f).getnchannels() != 1]
    if bad:
        sys.exit("not mono: " + ", ".join(bad) + " - run python3 dev/make_mono.py first")
check_mono()

root = pathlib.Path(__file__).resolve().parent.parent
src, out = root / "INSTALL_DEVELOPMENT", root / "INSTALL_RELEASES"
settings = "scripts/lib/ZED_Core/ZED_Settings.luau"
# switch -> value in the release
OFF = {key: "false" for key in ("debug_esp", "logging", "dev_keys", "mapping_menu", "native_call_audit", "responding_unit_esp", "show_officer_count",
                                "zone_helicopter_path_esp", "debug_overlay", "redzone_esp", "xyz_esp", "door_esp", "card_esp", "room_esp")}

# the times of the release, as the user wants them in every release (2026-12-30)
TIMES = {"heist_seconds": "80", "red_zone_seconds": "300", "big_heist_seconds": "300"}

if out.exists():
    shutil.rmtree(out)
shutil.copytree(src, out)
path = out / settings
text = path.read_bytes().decode("utf-8")
for key, value in OFF.items():
    text, n = re.subn(rf"(?m)^(\s*{key}\s*=\s*)(true|false)\b", rf"\g<1>{value}", text)
    if n == 0 and key in ("debug_esp", "logging"):
        sys.exit(f"{key} is not in {settings}")
    print(f"{key} = {value}" if n else f"{key}: not in the settings, skipped")
for key, value in TIMES.items():
    text, n = re.subn(rf"(?m)^(\s*{key}\s*=\s*)[0-9.]+", rf"\g<1>{value}", text)
    if n != 1:
        sys.exit(f"{key} stands {n} times in {settings}")
    print(f"{key} = {value}")
path.write_bytes(text.encode("utf-8"))

files = [p.relative_to(src) for p in src.rglob("*") if p.is_file()]
other = [str(f) for f in files if not filecmp.cmp(src / f, out / f, shallow=False)]
if other != [str(pathlib.Path(settings))]:
    sys.exit(f"more than the settings differs: {other}")
print(f"INSTALL_RELEASES: {len(files)} files, only {settings} differs")
