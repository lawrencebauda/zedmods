#!/usr/bin/env python3
"""Makes docs/LUAU_FILES.md: every .luau file of the mod, what it does, what it calls and who calls it. The calls are read from the code itself.
Run it after a file was added, renamed, merged or deleted (python3 dev/make_file_table.py). A new file needs a line in WHAT below."""
import pathlib, re, sys
import check_protected
check_protected.check() # finished parts nobody may change by accident

root = pathlib.Path(__file__).resolve().parent.parent
src = root / "INSTALL_DEVELOPMENT" / "scripts"
WHAT = {
 "The start": {
  "ZED_DLC": "The script VISE starts. Loads everything else and runs the main tick: countdown, red zones, alarm, stars, drilling, far-away sleep",
 },
 "Shared by all": {
  "ZED_Core": "Settings, natives, log and small helpers for every file; the shared table `Core.SLOW`",
  "ZED_Settings": "**The file to edit:** every switch and number, and the door list of the big bank",
  "ZED_Notice": "**Every notice:** words, fonts, seconds, the game's own look or ours",
  "ZED_Debug": "**Everything only for testing, may be deleted:** unit labels, doors, rooms, card finder, bank borders, props, debug menu, position editor, testing times (not in INSTALL_RELEASES)",
  "ZED_Logs": "**Everything that writes to vise.log, may be deleted** (not in INSTALL_RELEASES)",
  "ZED_DoorList": "the list of all doors of the big bank with their objects",
  "ZED_Animation": "Walking to a spot, blending into and out of animations, props in a hand, full hands",
  "ZED_Focus": "Things of ours in the game's Focus view: the glow and the pulsing rings (the bank cards)",
  "ZED_Prompts": "**The words of every prompt**, the names of the cards, what a key does",
  "ZED_CustomPrompt": "How a prompt is shown, also the greyed ones; its words are in `ZED_Prompts`",
  "ZED_Input": "Keyboard and controller",
  "ZED_Sound": "Every sound of the bank robberies",
  "ZED_Hud": "What is drawn on the screen: status, badges, drill rings, countdown, Yasmani's bubble, helicopter marker",
  "ZED_BubbleFont": "The letters of Yasmani's speech bubble (made by `dev/make_bubble_font.py`)",
  "ZED_Props": "Every object of the mod (drill, charge, vault money, cards, readers): made, moved and deleted only here",
  "ZED_SquadMoves": "a part of ZED_DeathSquad: officers take the elevator to the roof of the big bank, throw flash grenades; damage of their cruisers; the helicopter of the big bank and the two in it",
  "ZED_SpikeStrip": "a police cruiser in front of the player drops a spike strip from its rear",
 },
 "Police, people, alarm": {
  "ZED_DeathSquad": "**All of our own units:** officers, cruisers, helicopter, weapons, FF-50, replacements, map icons, pursuit, clean-up",
  "ZED_RuntimeMapPlacements": "The red zones: making, blinking, ending them, the circle on the map",
  "ZED_RuntimeAlarms": "Sets off the alarm of a small bank",
  "ZED_NPC": "**How everybody in the banks behaves:** customers, tellers, office workers, guards, witnesses, in the small banks and the big one",
 },
 "The eight small banks": {
  "ZED_Vaults": "Where vaults, PCs and borders are; opening and closing vault doors",
  "ZED_Drilling": "The drill on the vault door and the mini-game with the rings",
  "ZED_RuntimeDrills": "The drill in her hands and the drilling animations",
  "ZED_BankState": "Robbed banks, cooldown, getaway, the first robbery, loaded saves, pause in story missions",
 },
 "Yasmani's shop": {
  "ZED_Shop": "Kit, drill charges, paying, his messages, the drill on the counter",
  "ZED_Pickup": "She walks to the counter and takes the drill (by sanjooo-wav)",
 },
 "The big bank (Big One)": {
  "ZED_BigAdapter": "Connects the big bank with the rest: its settings, language, music keys, its tick",
  "ZED_BigHeist": "Loads the parts below; lift and vault music",
  "ZED_BigData": "Where everything is: doors, readers, cards, people, rooms",
  "ZED_BigDoors": "What the door list says: locked, card, kick, ram, alarm; using the PC and the camera rack",
  "ZED_BigCards": "Keycards, card readers, the alarm box on the roof",
  "ZED_BigPuzzles": "The three puzzles: code (PC), wires (roof), mirrors (cameras)",
  "ZED_BigRooms": "Which room she is in and who may be there; the badges",
  "ZED_BigBreach": "The breaching charge on the vault door",
  "ZED_BigLoot": "Money and gems in the vault",
  "ZED_BigWords": "German, French and Spanish texts",
 },
 "The VISE menu": {
  "ZED_Menu": "The mod's pages, changing keys, moving borders, saving that",
  "ZED_MenuMission": "Page: mission", "ZED_MenuInventory": "Page: vault kit", "ZED_MenuAudio": "Page: volumes",
  "ZED_MenuControls": "Page: keys and buttons",
 },
 "Fallback values (only used when a line is missing in ZED_Settings)": {
  "ZED_Alarms": "Alarm and red zone", "ZED_Drills": "Drill and kit", "ZED_CopDeployments": "Police units and helicopter",
 },
}
code = {p.stem: re.sub(r"--[^\n]*", "", p.read_text(encoding="utf-8")) for p in src.rglob("*.luau")}
known = {n for group in WHAT.values() for n in group}
if known != set(code):
    sys.exit(f"WHAT and the files differ: only in WHAT {sorted(known - set(code))}, only on disk {sorted(set(code) - known)}")
calls = {n: [r.split("/")[-1] for r in dict.fromkeys(re.findall(r'require\W{1,4}"([^"]+)"|require, *"([^"]+)"', t)) for r in r if r] for n, t in code.items()}
home = {}
for n, t in code.items():
    for f in re.findall(r"function (?:BIG_)?SLOW\.(\w+)", t):
        home.setdefault(f, n)
short = lambda names: ", ".join(sorted(x.replace("ZED_", "") for x in names)) or "-"
out = ["# Every Luau file of the mod", "", "Made by `dev/make_file_table.py` from the code; do not edit by hand.", "",
       "- **Calls** = loads with `require` and calls directly. Names without `ZED_`; `ui_kit`, `prompt_helpers`, `menu_bridge` and `npc_director` belong to VISE.",
       "- **Through Core.SLOW** = uses functions that those files put on the shared table.", "- **Called by** = the files that `require` it. "
       "`Core` is left out under Calls and `all` stands for it: almost every file uses it.", "",
       "All of them are in `scripts/lib/ZED_Core/`, only `ZED_DLC.luau` is in `scripts/`.", ""]
for group, files in WHAT.items():
    out += [f"## {group}", "", "| File | What it does | Calls | Through Core.SLOW | Called by |", "|---|---|---|---|---|"]
    for n, what in files.items():
        slow = {home[f] for f in re.findall(r"SLOW\.(\w+)\s*\(", code[n]) if f in home} - {n} - set(calls[n])
        by = [m for m in code if n in calls[m]]
        out.append(f"| `{n}` | {what} | {short(set(calls[n]) - {'ZED_Core'})} | {short(slow)} | {'all' if n == 'ZED_Core' else 'VISE' if n == 'ZED_DLC' else short(by)} |")
    out.append("")
(root / "docs" / "LUAU_FILES.md").write_text("\n".join(out), encoding="utf-8")
print(f"docs/LUAU_FILES.md: {len(code)} files")
