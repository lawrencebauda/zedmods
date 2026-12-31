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

# every object of the mod is made, moved and deleted in ZED_Props.luau alone (wished by the user): another file that calls the game about one is refused
def check_props():
    import glob, os, re, sys
    scripts = os.path.join(os.path.dirname(os.path.abspath(__file__)), "..", "INSTALL_DEVELOPMENT", "scripts")
    names = "CREATE_OBJECT|DELETE_OBJECT|ATTACH|DETACH|REQ_MODEL|MODEL_LOADED|SET_VISIBLE|SET_COLLISION|FREEZE|IS_ATTACHED|ATTACHED_TO|CLOSEST_OBJ|IS_MISSION_ENT"
    text = "".join(open(os.path.join(scripts, "lib", "ZED_Core", f), encoding="utf-8").read() for f in ("ZED_Core.luau", "ZED_Props.luau"))
    hashes = [m.group(2) for m in re.finditer(r'\b(' + names + r') = \{ "([^"]+)"', text)]
    assert len(set(hashes)) == 13, hashes
    bad = []
    for f in sorted(glob.glob(os.path.join(scripts, "**", "*.luau"), recursive=True)):
        if os.path.basename(f) in ("ZED_Props.luau", "ZED_Core.luau"):
            continue
        for n, line in enumerate(open(f, encoding="utf-8"), 1):
            code = line.split("--")[0]
            if re.search(r"\bN\.(" + names + r")\b", code) or any('"' + h + '"' in code for h in hashes):
                bad.append(f"{os.path.basename(f)}:{n}: {code.strip()[:90]}")
    if bad:
        sys.exit("objects are handled outside ZED_Props.luau:\n  " + "\n  ".join(bad))
check_props()
import check_protected
check_protected.check() # finished parts nobody may change by accident

root = pathlib.Path(__file__).resolve().parent.parent
src, out = root / "INSTALL_DEVELOPMENT", root / "INSTALL_RELEASES"
settings = "scripts/lib/ZED_Core/ZED_Settings.luau"
# switch -> value in the release
OFF = {key: "false" for key in ("debug_esp", "logging", "dev_keys", "mapping_menu", "native_call_audit", "responding_unit_esp", "show_officer_count",
                                "zone_helicopter_path_esp", "debug_overlay", "redzone_esp", "xyz_esp", "prop_esp", "door_esp", "card_esp", "room_esp")}

# the times of the release, as the user wants them in every release (2026-12-30)
TIMES = {"heist_seconds": "80", "red_zone_seconds": "300", "big_heist_seconds": "180", "big_red_zone_seconds": "600"}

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

# only for the prop ESP, which the release does not have
(out / "scripts" / "lib" / "ZED_Core" / "ZED_PropNames.luau").unlink()

# the release is published: its scripts cannot be read, and the licenses go with it (wished by the user, 2026-12-31)
import obfuscate
lic = out / "scripts" / "ZED_Licenses"
lic.mkdir()
shutil.copyfile(root / "LICENSE", lic / "LICENSE.txt")
shutil.copyfile(root / "THIRD-PARTY-NOTICES.md", lic / "THIRD-PARTY-NOTICES.txt")
# readable since build .229 (the user, 2027-01-01), but without ESP, log and debug menu. OBFUSCATE = True makes it unreadable again
OBFUSCATE = False
import strip_debug
lines, gone = strip_debug.run(out)
done = obfuscate.run(out) if OBFUSCATE else 0
import load_check  # does it still load in the game? Stops here if not
print("loads in the game:", load_check.check(out / "scripts"), "steps of 120000")
print(f"INSTALL_RELEASES: {len(files)} files; {lines} log lines and {gone} debug settings taken out; {done} scripts obfuscated; licenses added")
