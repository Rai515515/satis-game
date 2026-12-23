#!/usr/bin/env python3
"""Makes assets/sounds/*.wav from two public-domain (CC0) packs.
Usage: build_sounds.py <sfx-kit folder> <kenney.nl mirror folder>
  https://github.com/wyzowl/sfx-kit    https://github.com/ETdoFresh/kenney.nl
A sound is a list of versions; a version is a list of layers: (file, dB, speed, max seconds)."""
import sys, os, glob, subprocess, wave
import numpy as np
KIT, KEN = sys.argv[1], sys.argv[2]
OUT = os.path.join(os.path.dirname(__file__), "..", "assets", "sounds")
RATE = 32000
index = {os.path.basename(f)[:-4]: f for f in glob.glob(KIT + "/sounds/*/*.wav")}
index.update({os.path.basename(f)[:-4]: f for f in glob.glob(KEN + "/**/*.ogg", recursive=True)})

def load(name, speed=1.0):
    raw = subprocess.run(["ffmpeg", "-v", "error", "-i", index[name], "-ac", "1", "-ar", str(int(RATE / speed)), "-f", "f32le", "-"], capture_output=True, check=True).stdout
    a = np.frombuffer(raw, np.float32).copy()
    loud = np.flatnonzero(np.abs(a) > 0.02 * np.abs(a).max())
    return a[max(0, loud[0] - 60):loud[-1] + 600]

def imp(kind, n): return "impact%s_%03d" % (kind, n)
def L(name, db=0, speed=1.0, cut=9.0): return (name, db, speed, cut)

S = {
 # hits
 "slap": [[L("click-clap-firm"), L(imp("Punch_medium", i), -5)] for i in range(4)],
 "thwack": [[L(imp("Punch_heavy", i)), L("swish-hard", -8), L("click-clap-firm", -9)] for i in range(4)],
 "punch": [[L(imp("Punch_heavy", i), 0, .9), L("impact-heavy-hard", -2)] for i in range(4)],
 "thud": [[L(imp("Soft_heavy", i)), L("impact-heavy-soft", -3)] for i in range(3)],
 "pillow": [[L(imp("Soft_medium", i)), L("cloth%d" % (i + 1), -4)] for i in range(3)],
 "wood": [[L(imp("Wood_medium", i)), L(imp("Plank_medium", i), -6)] for i in range(4)],
 "pot": [[L("metalPot%d" % (i + 1)), L(imp("Plate_heavy", i), -3)] for i in range(3)],
 "gong": [[L(imp("Bell_heavy", i), 0, 1, 1.8)] for i in range(3)],
 "clang": [[L(imp("Metal_heavy", i)), L(imp("Tin_medium", i), -4)] for i in range(3)],
 "glass": [[L(imp("Glass_heavy", i)), L("impact-medium-hard", -4)] for i in range(3)],
 "keys": [[L("keyboard-typing-quick-short"), L(imp("Plate_light", 1), -2), L("impact-medium-firm", -2)]],
 "plastic": [[L("impact-medium-firm"), L("foley-plastic-touch", 0), L(imp("Plate_light", i), -9)] for i in range(3)],
 "crunch": [[L("foley-paper-touch", 0, 1.1), L(imp("Wood_light", i), -3), L(imp("Mining", i), -7, 1.2, .4)] for i in range(3)],
 "splat": [[L(imp("Soft_heavy", i), 0, .85), L("pop-large-bubble", -2, .8), L("props-splash", -9, 1.2, .35)] for i in range(3)],
 "splash": [[L("props-splash")], [L("props-splash", 0, .88), L("pop-large-bubble", -8)]],
 "squirt": [[L("transform-morph", 0, 1.4), L("props-splash", -8, 1.3, .3)]],
 "paper": [[L("foley-paper-touch")], [L("bookFlip2")]],
 "crash": [[L("cinematic-slam-big", 0, 1, 1.3), L(imp("Plank_medium", i)), L(imp("Glass_medium", i), -6)] for i in range(2)],
 "thunder": [[L("cinematic-thunder-big", 0, 1, 2.6)]],
 "stampede": [[L("bass-rumble-short"), L("cinematic-drum-big", -6, 1, 1.0)]],
 "burst": [[L("celebration-popper")]],
 "balloon": [[L("click-clap-firm", 0, 1.25), L("pop-large-out", -2)]],
 "poof": [[L("appear-poof")]],
 "spray": [[L("appear-dissolve", 0, 1.5)]],
 # movement and cartoon
 "whoosh": [[L("whoosh-fast-medium")], [L("whoosh-fast-hard")], [L("whoosh-medium-medium", 0, 1.2)]],
 "bigwhoosh": [[L("whoosh-slow-medium")]],
 "boing": [[L("move-spring")]],
 "bounce": [[L("move-bounce", 0, 1.1)]],
 "stretch": [[L("transform-stretch")]],
 "inflate": [[L("transform-inflate")]],
 "burp": [[L("transform-empty", 0, .8, .8), L("pop-large-bubble", 0, .7)]],
 "spin": [[L("move-spin")]],
 "rise": [[L("riser-1s-soft")]],
 "rewind": [[L("reverse-whoosh-medium-strong"), L("mechanical-ratchet-light", -6)]],
 "steam": [[L("notification-failure-deflate", -3, 1.1), L("appear-dissolve", 0, 1.1)]],
 "horn": [[L("jingles_SAX00", 0, .8)]],
 "alarm": [[L("time-alarm", 0, 1, 1.1)]],
 "ring": [[L("phone-vibrate-table", 0, 1, .7), L("tone-ding-mid", -8)]],
 "snap": [[L("click-clip-firm")], [L("click-snap-firm")]],
 "scribble": [[L("writing-marker-tick")], [L("writing-pen-tick", 0, .9)]],
 # interface
 "tap": [[L("pop-small-in")]], "talk": [[L("pop-small-bubble", 0, 1.1)], [L("pop-small-bubble", 0, .9)]],
 "pop": [[L("pop-medium-in")], [L("pop-medium-bubble")]], "bubble": [[L("pop-large-bubble")]],
 "ding": [[L("tone-ding-mid", 0, 1, .8)]], "ready": [[L("notification-success-clear")]],
 "twinkle": [[L("shimmer-short-sparkle")]], "combo": [[L("notification-success-flourish")]],
 "win": [[L("notification-success-sparkle")]], "fanfare": [[L("jingles_STEEL07")]],
 "applause": [[L("celebration-applause-small", 0, 1, 2.2)]],
 "fail": [[L("notification-failure-wobble")]], "failbig": [[L("jingles_SAX07")]],
 # instruments for the background tunes (all play a C)
 "m_lead": [[L("tone-step-1")]],
 "m_tick": [[L("click-snap-soft")]], "m_knock": [[L("foley-wood-touch")]],
}
QUIET = {"tap": .3, "talk": .35, "scribble": .35, "whoosh": .55, "bigwhoosh": .6, "rise": .5, "applause": .5, "spray": .5, "pop": .6, "steam": .55, "horn": .5, "alarm": .4, "failbig": .5, "stretch": .5, "inflate": .5, "squirt": .6, "talk": .35, "spin": .6}
total = 0
for f in glob.glob(OUT + "/*.wav"): os.remove(f)
for key, versions in S.items():
    for i, layers in enumerate(versions):
        parts = []
        for name, db, speed, cut in layers:
            a = load(name, speed)[:int(cut * RATE)]
            a = a / np.abs(a).max() * 10 ** (db / 20)
            tail = min(len(a), 1600); a[-tail:] *= np.linspace(1, 0, tail)
            parts.append(a)
        mix = np.zeros(max(map(len, parts)), np.float32)
        for a in parts: mix[:len(a)] += a
        mix = np.tanh(mix / np.abs(mix).max() * 1.25) / np.tanh(1.25) * .85 * QUIET.get(key, 1.0)
        path = "%s/%s_%d.wav" % (OUT, key, i)
        with wave.open(path, "wb") as w:
            w.setnchannels(1); w.setsampwidth(2); w.setframerate(RATE); w.writeframes((mix * 32767).astype("<i2").tobytes())
        total += os.path.getsize(path)
        rms = np.sqrt((mix ** 2).mean()); atk = np.argmax(np.abs(mix) > .5 * np.abs(mix).max()) / RATE
        sp = np.abs(np.fft.rfft(mix)); fr = np.fft.rfftfreq(len(mix), 1 / RATE)
        print("%-12s %.2fs  attack %3d ms  rms %.2f  centre %5d Hz" % (key + str(i), len(mix) / RATE, atk * 1000, rms, (sp * fr).sum() / sp.sum()))
print("%.1f MB" % (total / 1e6))
