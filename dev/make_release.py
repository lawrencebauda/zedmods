#!/usr/bin/env python3
"""Makes INSTALL_RELEASES/ from DEVELOPMENT/: the same files without ZED_Debug.luau (ESP, debug menu, testing times) and ZED_Logs.luau (the log), and the licenses.
Without comments, except the copyright line. (Deleting the two files by hand makes a release as well, only with the comments.) Run it after every change (python3 dev/make_release.py), it takes two seconds. Never edit INSTALL_RELEASES/ by hand."""
import filecmp, pathlib, re, shutil, sys

# the user wants every sound in mono: dev/make_mono.py turns new ones into it
def check_mono():
    import glob, os, sys, wave
    folder = os.path.join(os.path.dirname(os.path.abspath(__file__)), "..", "DEVELOPMENT", "scripts", "ZED_Sounds")
    bad = [os.path.basename(f) for f in glob.glob(os.path.join(folder, "*.wav")) if wave.open(f).getnchannels() != 1]
    if bad:
        sys.exit("not mono: " + ", ".join(bad) + " - run python3 dev/make_mono.py first")
check_mono()

# every object of the mod is made, moved and deleted in ZED_Props.luau alone (wished by the user): another file that calls the game about one is refused
def check_props():
    import glob, os, re, sys
    scripts = os.path.join(os.path.dirname(os.path.abspath(__file__)), "..", "DEVELOPMENT", "scripts")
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
src, out = root / "DEVELOPMENT", root / "INSTALL_RELEASES"
settings = "scripts/lib/ZED_Core/ZED_Settings.luau"
ONLY_TESTING = ("ZED_Debug.luau", "ZED_Logs.luau")

# the times players get, as the user wants them (2026-12-30). They stand in ZED_Settings.luau; the short ones for testing are in ZED_Debug.luau
TIMES = {"heist_seconds": "80", "red_zone_seconds": "300", "big_heist_seconds": "180", "big_red_zone_seconds": "600"}
text = (src / settings).read_text(encoding="utf-8")
for key, value in TIMES.items():
    if re.findall(rf"(?m)^\s*{key}\s*=\s*([0-9.]+)", text) != [value]:
        sys.exit(f"{key} is not {value} in {settings}: a testing time belongs into ZED_Debug.luau")


# without the two files nothing may be missing: only ZED_Core.luau asks for them, and every log line stands behind "if LOGS then" and does nothing but write
def check_optional():
    from lua_tokens import TOKEN
    names = {"log_", "big_log", "wlog", "pad_log", "lift_say", "gun_say", "state_say", "flash_say"}
    before = {"=", "(", ",", "{", "+", "-", "*", "/", "<", ">", "~", ":", "."} | {"and", "or", "not", "return", "function", "local", "if", "elseif", "while", "until"}
    # what may be asked while a log line is put together: it only reads or makes text
    reads = set("""string format tostring tonumber math floor type table concat max min clamp round sqrt upper lower sub deg abs acos atan2 sin cos if and or not then else elseif joaat
        nat gar_call readf32 door_name name weapon_name dist first_need clock q handle_valid hex16 evac_alone left j32 money stand_back away turn_left areas gait_flag door_words locked_words
        door_native door_rule door_rings bang_ratio lift_floor lift_doors card_look model_key evac_is_exempt words hard read clip_read officer_current_weapon metres_from_her gear_of
        heli_altitude vm_need engine""".split())
    bad = []
    for p in sorted((src / "scripts").rglob("*.luau")):
        if p.name in ONLY_TESTING:
            continue
        code = p.read_text(encoding="utf-8")
        T = [m[0] for m in TOKEN.finditer(code) if not m[0].isspace() and not m[0].startswith("--")]
        if p.name != "ZED_Core.luau" and any(t[1:-1].endswith(("ZED_Debug", "ZED_Logs")) and T[i - 1] in ("(", ",") for i, t in enumerate(T) if t[0] == '"'):
            bad.append(f"{p.name}: asks for ZED_Debug or ZED_Logs, only ZED_Core.luau may")
        for i, t in enumerate(T):
            if not (t in names or t == "say" and p.name == "ZED_SpikeStrip.luau") or i + 1 >= len(T) or T[i + 1] != "(" or i and T[i - 1] in before:
                continue
            deep, k = 0, i + 1
            while True:
                deep += (T[k] == "(") - (T[k] == ")")
                if deep == 0:
                    break
                k += 1
            what = "".join(T[i:k + 1])[:110]
            if T[i - 3:i] != ["if", "LOGS", "then"]:
                bad.append(f'{p.name}: not behind "if LOGS then": {what}')
            does = [w for w, after in zip(T[i + 2:k], T[i + 3:k + 1]) if after == "(" and re.match(r"[A-Za-z_]\w*$", w) and w not in reads]
            if does:
                bad.append(f"{p.name}: a log line does more than write, take it out of there: {does} in {what}")
    if bad:
        sys.exit("the mod would not be the same without the two files:\n  " + "\n  ".join(bad))
check_optional()

if out.exists():
    shutil.rmtree(out)
shutil.copytree(src, out)
for name in ONLY_TESTING:
    (out / "scripts" / "lib" / "ZED_Core" / name).unlink()
lic = out / "scripts" / "ZED_Licenses"
lic.mkdir()
shutil.copyfile(root / "LICENSE", lic / "LICENSE.txt")
shutil.copyfile(root / "THIRD-PARTY-NOTICES.md", lic / "THIRD-PARTY-NOTICES.txt")
# No comments in the release (wished by the user, 2027-01-01). Only the first line of a file stays: the copyright, and the credit the license of SIEMIPIER's mod asks for.
# The code itself is not touched: nothing is obfuscated, ever (the user, 2027-01-01).
def no_comments(text):
    from lua_tokens import TOKEN
    words = [m[0] for m in TOKEN.finditer(text.replace("\r\n", "\n"))]
    if not words[0].startswith("--[[ ZED_BankHeist (c)"):
        sys.exit("a script has no copyright line")
    body = "".join("" if w.startswith("--") else w for w in words[1:])
    body = re.sub(r"[ \t]+(?=\n)", "", body) if "[[" not in body else "\n".join(l.rstrip() for l in body.split("\n"))
    return words[0] + "\n" + re.sub(r"\n{3,}", "\n\n", body).lstrip()
for p in (out / "scripts").rglob("*.luau"):
    p.write_text(no_comments(p.read_text(encoding="utf-8")), encoding="utf-8", newline="\n")
import load_check # does it still load in the game? Stops here if not
print("loads in the game: development", load_check.check(src / "scripts"), "and release", load_check.check(out / "scripts"), "steps of 120000")
print("INSTALL_RELEASES:", sum(p.is_file() for p in out.rglob("*")), "files, without", " and ".join(ONLY_TESTING))
