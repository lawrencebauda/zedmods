#!/usr/bin/env python3
"""Takes everything that is only for testing out of the scripts of INSTALL_RELEASES/ (wished by the user, 2027-01-01: readable, but without ESP and log).
dev/make_release.py runs it, never by hand. INSTALL_DEVELOPMENT/ keeps it all.
  - ZED_ESP.luau becomes ZED_DoorList.luau: only the list of the big bank's doors, which the doors themselves need
  - every line that writes to vise.log, but the one with the build and the one with the version
  - the debug page and the position editor of the menu, the debug settings
  - our notes (comments), but not in the files players edit
Every piece has to be found exactly as it is written here: if the code has changed, the release stops instead of leaving half of it in."""
import pathlib, re, sys
from obfuscate import HEAD, KEEP, TOKEN

LOGS = {"log_", "big_log", "wlog", "pad_log", "lift_say", "gun_say", "state_say", "flash_say"}  # what they are called in the files; "say" is one in ZED_SpikeStrip.luau only (in ZED_Hud.luau it draws)
# What a log line may ask while it is written: these only read or make text. Anything else in it stops the release, it could be doing something (it gave the snipers their rounds once)
READS = set("""string format tostring tonumber math floor type table concat max min clamp round sqrt upper lower sub deg abs acos atan2 sin cos if and or not then else elseif joaat
nat gar_call readf32 door_name name weapon_name dist first_need clock q handle_valid hex16 evac_alone left j32 money stand_back away turn_left areas gait_flag door_words locked_words
door_native door_rule door_rings bang_ratio lift_floor lift_doors card_look model_key evac_is_exempt words hard read clip_read officer_current_weapon metres_from_her gear_of heli_altitude vm_need engine""".split())
SETS = re.compile(r"\bnat\((?:SLOW\.|Squad\.)?N?\.?(?:SET_|CLEAR|GIVE|REMOVE|DELETE|CREATE|ADD_|TASK)")
SETTINGS = """debug_esp logging dev_keys native_call_audit debug_overlay esp_key xyz_esp prop_esp prop_esp_range xyz_save_key debug_key redzone_esp show_officer_count
responding_unit_esp zone_esp_max_labels zone_helicopter_path_esp zone_helicopter_path_segments door_esp door_esp_same_floor door_scan_key door_scan_radius door_scan_auto
door_esp_label_range card_esp room_esp room_esp_range door_esp_range""".split()


def tokens(text):
    return [m[0] for m in TOKEN.finditer(text)]


def space(t): return t.isspace() or t.startswith("--")


OPERATOR = {"=", "(", ",", "{", "[", "+", "-", "*", "/", "%", "^", "#", "<", ">", "~", "?", ":", ".", "&", "|"} | {"and", "or", "not", "return", "function", "local", "in", "if", "elseif", "while", "until"}


def no_logs(text, name):
    T, out, i, prev, n = tokens(text), [], 0, "", 0
    while i < len(T):
        t = T[i]
        if space(t):
            out.append(t); i += 1; continue
        j, call = i, False
        if (t in LOGS or t == "say" and name == "ZED_SpikeStrip.luau") and prev not in OPERATOR and i + 1 < len(T) and T[i + 1] == "(":
            j, call = i + 1, True
        elif prev not in OPERATOR and "".join(T[i:i + 4]) in ("Core.log(", "vise.log(", "SLOW.log("):
            j, call = i + 3, True
        if call:
            deep, k = 0, j
            while True:
                deep += T[k] in "([{" and len(T[k]) == 1
                deep -= T[k] in ")]}" and len(T[k]) == 1
                if deep == 0:
                    break
                k += 1
            what = "".join(T[i:k + 1])
            if "BUILD 20" in what or "vault(s)" in what:  # these two stay
                out.append(what)
            else:
                n += 1
                W = [w for w in T[j + 1:k] if not space(w)]
                bad = [w for w, nxt in zip(W, W[1:]) if nxt == "(" and re.match(r"[A-Za-z_]\w*$", w) and w not in READS]
                if bad or SETS.search("".join(W)):
                    sys.exit(f"strip_debug: {name}: a log line does more than write, take it out of there: {bad} in {what[:160]}")
            prev, i = ")", k + 1
            continue
        out.append(t); prev = t; i += 1
    return "".join(out), n


def no_comments(text):
    out = "".join("" if t.startswith("--") else t for t in tokens(text))
    out = re.sub(r"[ \t]+(?=\r?\n)", "", out)
    return HEAD.rstrip() + "\n" + re.sub(r"(\r?\n){3,}", "\n\n", out).lstrip()


def cut(text, start, end, name):  # from start up to (not with) end
    if text.count(start) != 1 or end not in text[text.index(start):]:
        sys.exit(f"strip_debug: {name}: not found any more: {start[:80]}")
    a = text.index(start)
    return text[:a] + text[text.index(end, a):]


def swap(text, old, new, name, n=1):
    if text.count(old) != n:
        sys.exit(f"strip_debug: {name}: stands there {text.count(old)} times, not {n}: {old[:80]}")
    return text.replace(old, new)


def function(text, head):
    a = text.index(head)
    return text[a:text.index("\nend\n", a) + 5]


def run(out):
    lib = pathlib.Path(out) / "scripts" / "lib" / "ZED_Core"
    main = pathlib.Path(out) / "scripts" / "ZED_DLC.luau"
    files = {p.name: p.read_bytes().decode("utf-8").replace("\r\n", "\n") for p in [main, *sorted(lib.glob("*.luau"))]}

    # 1. the ESP file: the list of the doors stays, and the faded prompts, which are drawn in front of everything
    E = files.pop("ZED_ESP.luau")
    files["ZED_DoorList.luau"] = '''local Core = require("ZED_Core/ZED_Core")
local Hud = require("ZED_Core/ZED_Hud")
local SLOW, UI = Core.SLOW, Hud.UI :: any
local ESP = {} :: any
function ESP.start(): ()
	if not UI then return end
	pcall(function()
		local CustomPrompt = require("ZED_Core/ZED_CustomPrompt")
		UI.hud(function(dt: number)
			if SLOW.big_puzzle then return end
			if (UI.busy and UI.busy()) then return end
			pcall(CustomPrompt.draw, UI.draw, dt)
		end)
	end)
end
function ESP.big_one(E: any): ()
local CFG, LOGN, N, SLOW = E.CFG, E.LOGN, E.N, E.SLOW
local dist, log_, nat = E.dist, E.log_, E.nat
ESP.DOORS = { list = {}, all = nil, by = {}, models = {}, kind = 0, wait = 0, extra = 0, passes = 0 } :: any
''' + function(E, "function ESP.doors_build(): ()") + cut(function(E, "function ESP.door_bind("), "	-- compare the handle point of the settings list", "\nend\n", "door_bind") + '''end
return ESP
'''
    # 2. where it was called
    D = files["ZED_DLC.luau"]
    for a in ("ESP.overlay(nearest_vault) -- borders, CFG.debug_key\n", "	if ESP.borders then return false end\n", "			ESP.units_empty()\n", "	ESP.frame(dt)\n", "SLOW.xyz_load()\n",
              "		if CFG.redzone_esp == true then ESP.circles() end\n"):
        D = swap(D, a, "", "ZED_DLC")
    D = swap(D, " and not ESP.awake()", "", "ZED_DLC")
    files["ZED_DLC.luau"] = D
    B = files["ZED_BigDoors.luau"]
    B = cut(B, "		if SLOW.FR.n % 15 == 7 then ESP.rooms_fill(x, y, z) end\n", "	end\n	if C.t <= 0 then\n		C.t = 60\n", "ZED_BigDoors")
    files["ZED_BigDoors.luau"] = B
    A = files["ZED_BigAdapter.luau"]
    A, n = re.subn(r"(?m)^\t*if Core\.CFG\.debug_esp ~= true then [^\n]*\n", "", A)
    if n != 1:
        sys.exit("strip_debug: ZED_BigAdapter: debug_esp not found")
    files["ZED_BigAdapter.luau"] = A
    files["ZED_RuntimeMapPlacements.luau"] = swap(files["ZED_RuntimeMapPlacements.luau"], "		ESP.units_clear()\n", "", "ZED_RuntimeMapPlacements")
    files["ZED_RuntimeMapPlacements.luau"] = re.sub(r'(?m)^local ESP = require\("ZED_Core/ZED_ESP"\)[^\n]*\n', "", files["ZED_RuntimeMapPlacements.luau"])
    S = files["ZED_DeathSquad.luau"]
    S, n = re.subn(r"(?m)^\t*(?:if CFG\.responding_unit_esp == true and Z\.i ~= 99 then )?Squad\.esp\.(?:un)?mark\([^)\n]*\)(?: end)?[^\n]*\n", "", S)
    if n != 4:
        sys.exit(f"strip_debug: ZED_DeathSquad: {n} marks, not 4")
    files["ZED_DeathSquad.luau"] = S

    # 3. the menu: no debug page, no position editor
    M = files["ZED_Menu.luau"]
    del files["ZED_MenuDebug.luau"]
    M = re.sub(r'(?m)^local ESP = require\("ZED_Core/ZED_ESP"\)[^\n]*\n', "", M)
    for a in ('			local debug = bridge:add_menu("ZED_Bank_cat_debug", "ZED_BankHeist: Debug & Visuals", "Diagnostic overlays and visual debugging.")\n',
              '			local DebugMenu = require("ZED_Core/ZED_MenuDebug")\n', "			DebugMenu(debug)\n", "			SLOW.xyz_menu(bridge)\n", "	ESP.borders = CFG.debug_overlay == true\n"):
        M = swap(M, a, "", "ZED_Menu")
    M = swap(M, ",\n		debug_overlay = ESP.borders == true })", " })", "ZED_Menu")
    M = cut(M, "SLOW.PAGES = {\n", "do\n	local okd, saved = pcall(vise.storage.get", "ZED_Menu")
    files["ZED_Menu.luau"] = M

    # 4. the switches: gone from the settings, off for good in the code
    C = files["ZED_Core.luau"]
    C = swap(C, "if CFG.debug_esp ~= true then\n", "CFG.logging = false\ndo\n", "ZED_Core")
    C = re.sub(r'(?m)^pcall\(vise\.log, "\[ZED_BankHeist\] debug ESP[^\n]*\n', "", C)
    a = "local function log_(msg: string): ()\n"
    C = swap(C, function(C, a), a + "end\n", "ZED_Core")
    files["ZED_Core.luau"] = C
    s, gone = files["ZED_Settings.luau"], 0
    for key in SETTINGS:
        s, n = re.subn(rf"(?m)^\t+{key} = [^\n]*\n(?:\t+--  [^\n]*\n)*", "", s)
        gone += n
        if n > 1:
            sys.exit(f"strip_debug: {key} stands {n} times in the settings")
    s = re.sub(r"(?m)^\t+-- =+ (?:ALL DEBUG ESP|LOG), ONE SWITCH =+\n", "", s)
    s = re.sub(r"(?m)^\t+-- ={40,}\n(?=\t+(?:mapping_menu))", "", s)
    s = s.replace(" (metres); ESP uses the same", " (metres)").replace("is what the ESP and the log show.", "is only for finding it.").replace(", the ESP only shows it", "")
    s = re.sub(r"(?m)^\t+-- BOUNDARY ESP:[^\n]*\n(?:\t+--  [^\n]*\n)*", "", s)
    files["ZED_Settings.luau"] = s
    files["ZED_Notice.luau"] = re.sub(r"(?m)^\t(?:esp_on|esp_off|xyz_saved) = [^\n]*\n", "", files["ZED_Notice.luau"])

    # 5. the log lines, our notes, the name of the file
    lines = 0
    for name in files:
        t = files[name]
        t, n = no_logs(t, name)
        lines += n
        t = t.replace("ZED_Core/ZED_ESP", "ZED_Core/ZED_DoorList")
        if name not in KEEP:
            t = re.sub(r"\bESP\b", "DoorList", no_comments(t))
        files[name] = t
    for name in ("ZED_ESP.luau", "ZED_MenuDebug.luau"):
        (lib / name).unlink()
    for name, t in files.items():
        (main if name == "ZED_DLC.luau" else lib / name).write_text(t, encoding="utf-8", newline="\n")
    left = [f"{n}: {m[0]}" for n, t in files.items() if n not in KEEP for m in re.finditer(r"DoorList\.(?!start\b|big_one\b|DOORS\b|doors_build\b|door_bind\b)\w+|\bCFG\.(?:debug_esp|xyz_esp|prop_esp|redzone_esp)\b", t)]
    if left:
        sys.exit("strip_debug: still there: " + ", ".join(left))
    return lines, gone
