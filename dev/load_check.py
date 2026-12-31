#!/usr/bin/env python3
"""Does the mod still load? VISE stops a script that takes 120000 steps in one go, also while it loads. Loads a scripts folder with the real Luau and counts them.
dev/make_release.py runs it and stops the release over MOST.   By hand: python3 dev/load_check.py DEVELOPMENT/scripts
The first time it fetches Luau and VISE's script library and builds the checker (about a minute), into ~/.cache/zed_tools."""
import io, pathlib, re, subprocess, sys, tarfile, urllib.request

MOST = 100000  # VISE: 120000; the rest is for what a saved game or other settings add
LUAU = ("luau-0.751", "https://codeload.github.com/luau-lang/luau/tar.gz/refs/tags/0.751")
VISE = ("VISE-main", "https://codeload.github.com/letilav0/VISE/tar.gz/refs/heads/main")
HERE, CACHE = pathlib.Path(__file__).resolve().parent / "load_check", pathlib.Path.home() / ".cache" / "zed_tools"


def fetch(what):
    folder = CACHE / what[0]
    if not folder.exists():
        CACHE.mkdir(parents=True, exist_ok=True)
        with tarfile.open(fileobj=io.BytesIO(urllib.request.urlopen(what[1], timeout=120).read())) as t:
            t.extractall(CACHE, filter="data")
    return folder


def checker():
    exe, src = CACHE / "load_check", HERE / "load_check.cpp"
    if not exe.exists() or exe.stat().st_mtime < src.stat().st_mtime:
        L = fetch(LUAU)
        files = [str(p) for d in ("VM", "Compiler", "Ast", "Common", "Bytecode") for p in sorted((L / d / "src").glob("*.cpp"))]
        inc = [f"-I{L / d / 'include'}" for d in ("VM", "Compiler", "Ast", "Common", "Bytecode")] + [f"-I{L / 'VM' / 'src'}"]
        subprocess.run(["g++", "-O1", "-std=c++17", *inc, str(src), *files, "-o", str(exe), "-lpthread"], check=True)
    return exe


def check(folder):
    r = subprocess.run([str(checker()), str(folder), str(fetch(VISE) / "scripts"), "120000", str(HERE / "mock.luau")], capture_output=True, text=True)
    out = "\n".join(l for l in r.stdout.splitlines() if not l.startswith("LOG "))
    m = re.search(r"RESULT loaded \| steps (\d+)", out)
    # what else VISE refuses: more than eight vise.on_tick (build .231 did not start because of that), a file over 256 KiB, more than 64 modules, 16 MiB of memory
    h = re.search(r"HANDLERS (\d+) of 8, modules (\d+) of 64", out)
    mem = re.search(r"memory peak ([0-9.]+) MiB", out)
    big = [p.name for p in pathlib.Path(folder).rglob("*.luau") if p.stat().st_size > 256 * 1024]
    if m and (big or not h or int(h[1]) > 8 or int(h[2]) > 64 or float(mem[1]) > 12):
        sys.exit(f"{folder}: VISE would refuse the mod: files over 256 KiB {big}\n{out}")
    if not m or int(m[1]) > MOST:
        sys.exit(f"{folder}: THE MOD WOULD NOT LOAD, or only just (at most {MOST} steps):\n{out}")
    print(f"  {pathlib.Path(folder).parent.name}: {h[1]} of 8 tick handlers, {h[2]} of 64 modules, {mem[1]} of 16 MiB while loading")
    return int(m[1])


if __name__ == "__main__":
    print("loads,", check(sys.argv[1]), "steps of 120000")
