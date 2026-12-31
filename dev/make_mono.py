#!/usr/bin/env python3
"""Makes every .wav in INSTALL_DEVELOPMENT/scripts/ZED_Sounds mono. Run it after adding a sound, then dev/make_release.py.
Left and right are mixed; the loudness stays what it was, unless that would clip. Files that are mono already are not touched. 16 bit only."""
import array, glob, math, os, wave

FOLDER = os.path.join(os.path.dirname(os.path.abspath(__file__)), "..", "INSTALL_DEVELOPMENT", "scripts", "ZED_Sounds")

def rms(v):
    return math.sqrt(sum(x * x for x in v) / max(1, len(v)))

for path in sorted(glob.glob(os.path.join(FOLDER, "*.wav"))):
    with wave.open(path) as w:
        ch, width, rate, data = w.getnchannels(), w.getsampwidth(), w.getframerate(), w.readframes(w.getnframes())
    name = os.path.basename(path)
    if ch == 1:
        print(f"{name}: mono already")
        continue
    if width != 2:
        print(f"{name}: {width * 8} bit, NOT changed")
        continue
    a = array.array("h", data)
    n = len(a) // ch
    before = rms(a)
    mix = [sum(a[i * ch:(i + 1) * ch]) / ch for i in range(n)]
    after = rms(mix)
    # left and right cancel each other out: then the louder side alone is better than a thin mix
    if after < before * 0.35:
        sides = [a[c::ch] for c in range(ch)]
        mix = [float(x) for x in max(sides, key=rms)]
        after = rms(mix)
    peak = max(1.0, max(abs(x) for x in mix))
    gain = min(before / after if after > 0 else 1.0, 32767.0 / peak)
    out = array.array("h", (max(-32768, min(32767, round(x * gain))) for x in mix))
    os.chmod(path, 0o644)
    with wave.open(path, "wb") as w:
        w.setnchannels(1)
        w.setsampwidth(2)
        w.setframerate(rate)
        w.writeframes(out.tobytes())
    print(f"{name}: {ch} channels -> mono, {n / rate:.2f} s, loudness {before:.0f} -> {rms(out):.0f}, gain {gain:.2f}")
