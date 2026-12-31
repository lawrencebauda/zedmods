#!/usr/bin/env python3
"""Guards finished parts of the mod that must not be changed by accident (wished by the owner, 2026-12-31): the drilling animation of the eight small banks
and our police (ZED_DeathSquad.luau with its numbers).
Such a part stands between two comments in INSTALL_DEVELOPMENT/:   -- [PROTECTED: name] ...   and   -- [END PROTECTED: name]
Their code (comments do not count) has to be the one noted in dev/protected.json. dev/make_file_table.py and dev/make_release.py run this and stop if it is not.

  python3 dev/check_protected.py            checks
  python3 dev/check_protected.py --accept   notes the code as it is now: ONLY when the owner asked for the change and has seen it work in the game"""
import hashlib, json, pathlib, re, sys

ROOT = pathlib.Path(__file__).resolve().parent.parent
NOTE = ROOT / "dev" / "protected.json"


def parts():
    found = {}
    for path in sorted((ROOT / "INSTALL_DEVELOPMENT" / "scripts").rglob("*.luau")):
        text = path.read_text(encoding="utf-8")
        for m in re.finditer(r"-- \[PROTECTED: ([^\]]+)\][^\n]*\n(.*?)-- \[END PROTECTED: \1\]", text, re.S):
            code = "\n".join(c for c in (re.sub(r"--.*", "", line).strip() for line in m[2].split("\n")) if c)
            assert m[1] not in found, f"two parts are called {m[1]}"
            found[m[1]] = {"file": path.name, "sha256": hashlib.sha256(code.encode("utf-8")).hexdigest()}
        assert text.count("-- [PROTECTED: ") == text.count("-- [END PROTECTED: "), f"{path.name}: a PROTECTED comment has lost its partner"
    return found


def check():
    want, now = json.loads(NOTE.read_text(encoding="utf-8")), parts()
    bad = [f"  {v['file']}: {k}: " + ("changed" if k in now else "gone, or its comments are") for k, v in want.items() if now.get(k) != v]
    if bad:
        sys.exit("STOP, a protected part of the mod was touched:\n" + "\n".join(bad) + "\nThe owner wants it kept as it is, see AI_MODDING_CONTEXT.md, \"Drilling at the eight small banks\" and \"Our police\"."
                 "\nPut it back (git diff shows the change). Only if the owner asked for the change: python3 dev/check_protected.py --accept")
    print(f"protected parts: {len(want)} unchanged")


if __name__ == "__main__":
    if "--accept" in sys.argv:
        NOTE.write_text(json.dumps(parts(), indent=1) + "\n", encoding="utf-8")
        print("noted:", ", ".join(parts()))
    else:
        check()
