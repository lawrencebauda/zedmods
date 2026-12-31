#!/usr/bin/env python3
"""Makes the scripts of INSTALL_RELEASES/ unreadable; dev/make_release.py runs it, never by hand.
1. darklua takes out comments and types, renames every local variable and function, and writes the whole file dense (no spacing or line breaks
   kept). A player who hits a bug uses INSTALL_DEVELOPMENT/ (the README says so), whose log is readable, so the release needs no line numbers.
2. Texts and native hashes go into one scrambled block per file, unscrambled once when the file loads (costs nothing while playing).
3. The Luau compiler checks every file: one that it refuses stops the release.
Files a player is meant to edit stay readable (KEEP). This hides the code from a quick look; nothing that runs on somebody's PC can be hidden for good."""
import hashlib, io, json, os, pathlib, re, subprocess, sys, tempfile, urllib.request, zipfile

KEEP = {"ZED_Settings.luau", "ZED_Notice.luau", "ZED_Prompts.luau"}  # README.md tells the players to edit these
HEAD = ("--[[ ZED_BankHeist (c) 2026 LAWRENCE BAUDA. All rights reserved: scripts/ZED_Licenses/LICENSE.txt. Parts adapted from Bank Heist Mod by SIEMIPIER, "
        "https://github.com/SIEMIPIER/Bank-Heist-Mod, changed; those and other third-party parts keep their own licenses: THIRD-PARTY-NOTICES.txt ]] ")
TOOLS = {  # fetched once into ~/.cache/zed_tools, the exact version by its checksum
    "darklua": ("https://github.com/seaofvoices/darklua/releases/download/v0.19.0/darklua-linux-x86_64.zip",
                "353b7a7772cec97994fd991fb3c143b39654ff154bd6dabfd7abf9fbe9ab7ea8"),
    "luau-compile": ("https://github.com/luau-lang/luau/releases/download/0.751/luau-ubuntu.zip", "5078ded062b0fbc9a9250974b4bcaa6cd10886c24ca4cefa75ef6ab6bd4af1e9"),
}


def tool(name):
    folder = pathlib.Path.home() / ".cache" / "zed_tools"
    path = folder / name
    if not path.exists():
        url, want = TOOLS[name]
        data = urllib.request.urlopen(url, timeout=60).read()
        if hashlib.sha256(data).hexdigest() != want:
            sys.exit(f"{url} is not the file it was: not used")
        folder.mkdir(parents=True, exist_ok=True)
        path.write_bytes(zipfile.ZipFile(io.BytesIO(data)).read(name))
        path.chmod(0o755)
    return str(path)


TOKEN = re.compile(r'''--\[(=*)\[.*?\]\1\]|--[^\n]*|\[(=*)\[.*?\]\2\]|"(?:\\.|[^"\\])*"|'(?:\\.|[^'\\])*'|`(?:\\.|[^`\\])*`|[A-Za-z_]\w*|\d[\w.]*|\s+|.''', re.S)
WORDS = {"and", "or", "not", "return", "then", "else", "elseif", "in", "if", "while", "until", "do"}
SIMPLE = {"n": 10, "t": 9, "r": 13, "a": 7, "b": 8, "f": 12, "v": 11, "\\": 92, '"': 34, "'": 39, "\n": 10}


def value(lit):
    out, s, i = bytearray(), lit[1:-1], 0
    while i < len(s):
        c = s[i]
        if c != "\\":
            out += c.encode("utf-8"); i += 1; continue
        n = s[i + 1]
        if n in SIMPLE:
            out.append(SIMPLE[n]); i += 2
        elif n == "x":
            out.append(int(s[i + 2:i + 4], 16)); i += 4
        elif n.isdigit():
            m = re.match(r"\d{1,3}", s[i + 1:]); out.append(int(m[0])); i += 1 + len(m[0])
        elif n == "u":
            m = re.match(r"\\u\{([0-9a-fA-F]+)\}", s[i:]); out += chr(int(m[1], 16)).encode("utf-8"); i += len(m[0])
        else:
            return None
    return bytes(out)


def long_value(lit):
    m = re.match(r"\[(=*)\[", lit)
    lvl = len(m.group(1)); body = lit[2 + lvl:-(2 + lvl)]
    if body[:1] == "\n": body = body[1:]
    elif body[:2] == "\r\n": body = body[2:]
    return body.encode("utf-8")


def hide(text, name):
    seed = hashlib.sha256(name.encode()).digest()
    a, b = seed[0] | 1, seed[1]  # odd: every byte has its own partner
    list_, index, out, prev, before = [], {}, [], "", ""
    for m in TOKEN.finditer(text):
        t = m[0]
        if t.isspace() or t.startswith("--"):
            out.append(t); continue
        longstr = t[:2] == "[[" or bool(re.match(r"\[=+\[", t))
        if t[0] in "\"'" or longstr:
            v = long_value(t) if longstr else value(t)
            call = prev in (")", "]") or re.match(r"[A-Za-z_]\w*$", prev) and prev not in WORDS  # f"text" / f[[text]]: a call, must stay
            if v is not None and len(v) >= 6 and b"\0" not in v and not call and not (prev == "(" and before == "require"):
                if v not in index:
                    list_.append(v); index[v] = len(list_)
                t = f"_ZS[{index[v]}]"
                # dense output drops the space after a keyword/name; _ZS starts with a word char, so keep a separator or e.g. return"x" becomes return_ZS[..]
                if out and out[-1] and out[-1][-1].isalnum() or (out and out[-1].endswith("_")):
                    t = " " + t
        before, prev = prev, t
        out.append(t)
    if not list_:
        return text
    back = pow(a, -1, 256)
    # No loops here: VISE counts every turn of a loop, and at 120000 while loading it refuses the whole mod. Up to build .228 256 turns per file and one per text were
    # 180000 steps, so no public build ever loaded. gsub with a table and split are done inside Luau and cost nothing; dev/load_check.py watches over it.
    def esc(c): return chr(c) if chr(c).isalnum() and c < 128 else f"\\{c:03d}"
    pairs = ",".join(f'["{esc(i)}"]="{esc((i * a + b) % 256)}"' for i in sorted(set(((x - b) * back) % 256 for x in b"\0".join(list_))))
    blob = "".join(esc(((x - b) * back) % 256) for x in b"\0".join(list_))
    return f'local _ZS=string.split((string.gsub("{blob}",".",{{{pairs}}})),"\\0") ' + "".join(out)


def run(folder):
    folder = pathlib.Path(folder)
    rules = {"generator": "dense", "rules": ["remove_comments", "remove_types", {"rule": "rename_variables", "include_functions": True}]}
    done = 0
    with tempfile.TemporaryDirectory() as tmp:
        conf = pathlib.Path(tmp) / "c.json"
        conf.write_text(json.dumps(rules))
        for path in sorted(folder.rglob("*.luau")):
            if path.name in KEEP:
                continue
            made = pathlib.Path(tmp) / path.name
            r = subprocess.run([tool("darklua"), "process", "-c", str(conf), str(path), str(made)], capture_output=True, text=True)
            if r.returncode or not made.exists():
                sys.exit(f"{path.name}: darklua: {r.stdout}{r.stderr}")
            text = hide(made.read_text(encoding="utf-8"), path.name)
            path.write_text((HEAD if not text.startswith("--[[ ZED_BankHeist (c)") else "") + text, encoding="utf-8", newline="\n")
            if path.stat().st_size > 256 * 1024:
                sys.exit(f"{path.name}: over 256 KiB, VISE would not load it")
            done += 1
    r = subprocess.run([tool("luau-compile"), "--null", *map(str, sorted(folder.rglob("*.luau")))], capture_output=True, text=True)
    if r.returncode or "Error" in r.stdout + r.stderr:
        sys.exit("the Luau compiler refuses the release:\n" + r.stdout + r.stderr)
    return done
