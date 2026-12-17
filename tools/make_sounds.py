"""Synthétise tous les sons et musiques du jeu (créations originales, aucune banque externe)."""
import pathlib
import subprocess
import sys

import numpy as np

SR = 44100
OUT = pathlib.Path(__file__).parent.parent / "mobile" / "assets" / "sounds"
rng = np.random.default_rng(7)


def t(d):
    return np.arange(int(SR * d)) / SR


def env(n, a=0.005, r=0.1, curve=3.0):
    x = np.linspace(0, 1, n)
    e = np.exp(-curve * x)
    k = int(SR * a)
    if k:
        e[:k] *= np.linspace(0, 1, k)
    j = min(n, int(SR * r))
    e[-j:] *= np.linspace(1, 0, j)
    return e


def osc(f, d, kind="sine", det=0.0):
    ph = 2 * np.pi * np.cumsum(np.broadcast_to(f, (int(SR * d),))) / SR
    if kind == "sine":
        return np.sin(ph)
    if kind == "tri":
        return 2 / np.pi * np.arcsin(np.sin(ph))
    out = np.zeros_like(ph)  # dent de scie à bande limitée
    for k in range(1, 12):
        out += np.sin(ph * k + det * k) / k
    return out * 0.6


def noise(d, lo, hi):
    n = int(SR * d)
    sp = np.fft.rfft(rng.standard_normal(n))
    f = np.fft.rfftfreq(n, 1 / SR)
    sp *= np.exp(-((np.log(np.maximum(f, 1)) - np.log(np.sqrt(lo * hi))) / (np.log(hi / lo) / 2)) ** 2)
    x = np.fft.irfft(sp, n)
    return x / (np.abs(x).max() + 1e-9)


def lowpass(x, fc):
    sp = np.fft.rfft(x)
    f = np.fft.rfftfreq(len(x), 1 / SR)
    return np.fft.irfft(sp / (1 + (f / fc) ** 4), len(x))


def mix(d, *parts):
    out = np.zeros(int(SR * d))
    for at, x in parts:
        i = int(SR * at)
        k = min(len(x), len(out) - i)
        if k > 0:
            out[i:i + k] += x[:k]
    return out


def verb(x, d=0.5, wet=0.25):
    n = int(SR * d)
    ir = rng.standard_normal(n) * np.exp(-6 * np.linspace(0, 1, n))
    m = len(x) + n
    y = np.fft.irfft(np.fft.rfft(x, m) * np.fft.rfft(lowpass(ir, 5000), m), m)
    y /= np.abs(y).max() + 1e-9
    return np.concatenate([x, np.zeros(n)]) + wet * y * np.abs(x).max()


def note(m):
    return 440 * 2 ** ((m - 69) / 12)


def pluck(m, d=0.5, bright=0.4):
    a = osc(note(m), d, "tri") + bright * osc(note(m) * 2, d) * env(int(SR * d), curve=8)
    return a * env(int(SR * d), curve=5)


def save(name, x, peak=0.8, stereo=None, q=4):
    x = np.asarray(x) if stereo is None else np.stack([x, stereo], 1)
    x = x / (np.abs(x).max() + 1e-9) * peak
    raw = (np.clip(x, -1, 1) * 32767).astype("<i2").tobytes()
    ch = "1" if stereo is None else "2"
    subprocess.run(
        ["ffmpeg", "-y", "-loglevel", "error", "-f", "s16le", "-ar", str(SR), "-ac", ch, "-i", "-",
         "-c:a", "libvorbis", "-q:a", str(q), str(OUT / f"{name}.ogg")], input=raw, check=True)


def swish(d=0.22, lo=700, hi=5000, up=True):
    x = noise(d, lo, hi)
    s = np.sin(np.linspace(0, np.pi, len(x))) ** 2
    return x * s * (np.linspace(0.4, 1, len(x)) if up else np.linspace(1, 0.4, len(x)))


def thud(f=110, d=0.18):
    return osc(np.linspace(f * 1.8, f * 0.7, int(SR * d)), d) * env(int(SR * d), 0.001, 0.05, 6)


def effects():
    tap = noise(0.03, 1500, 7000) * env(int(SR * 0.03), 0.0005, 0.01, 6)
    save("play", mix(0.3, (0, 0.6 * swish(0.12)), (0.09, thud(130)), (0.09, 0.5 * tap)))
    save("draw", mix(0.28, (0, swish(0.24, 900, 6000))), 0.6)
    save("deal", mix(0.16, (0, swish(0.13, 1200, 7000)), (0.1, 0.3 * tap)), 0.5)
    save("select", mix(0.09, (0, pluck(84, 0.09)), (0, 0.4 * tap)), 0.4)
    save("tap", mix(0.1, (0, pluck(74, 0.1)), (0, 0.5 * tap)), 0.45)
    save("pass", mix(0.2, (0, osc(np.linspace(420, 240, int(SR * 0.16)), 0.16, "tri") * env(int(SR * 0.16)))), 0.4)
    save("error", mix(0.26, (0, 0.6 * osc(170, 0.1, "saw") * env(int(SR * 0.1))),
                      (0.12, 0.6 * osc(140, 0.12, "saw") * env(int(SR * 0.12)))), 0.45)
    save("turn", verb(mix(0.5, (0, pluck(76, 0.35)), (0.09, pluck(83, 0.4))), 0.4), 0.55)
    n = int(SR * 0.6)
    save("attack", verb(np.tanh(2.2 * mix(0.6, (0, swish(0.15, 400, 4000)), (0.1, 1.4 * thud(75, 0.4)),
                                            (0.1, 0.7 * noise(0.35, 150, 1800) * env(int(SR * 0.35), 0.001, 0.1, 6)),
                                            (0.1, 0.4 * osc(np.linspace(300, 60, int(SR * 0.4)), 0.4, "saw")
                                             * env(int(SR * 0.4))))), 0.5), 0.85)
    sh = sum(osc(note(m) * (1 + 0.002 * i), 0.6) / (i + 1) for i, m in enumerate([72, 79, 84, 91]))
    save("shield", verb(sh * env(n, 0.02, 0.2, 3) + 0.3 * noise(0.6, 3000, 9000) * env(n, 0.01, 0.2, 7), 0.6, 0.4), 0.7)
    save("domination", verb(mix(1.1, *[(0.07 * i, pluck(m, 0.7, 0.6)) for i, m in enumerate([60, 64, 67, 72, 76])],
                                (0.28, 0.9 * thud(70, 0.5))), 0.8, 0.4), 0.8)
    w = int(SR * 1.0)
    wob = osc(220 + 160 * np.sin(2 * np.pi * np.linspace(1, 9, w) ** 1.3), 1.0, "saw")
    save("chaos", verb(wob * np.sin(np.linspace(0, np.pi, w)) * 0.5 + 0.5 * swish(1.0, 300, 5000), 0.7, 0.4), 0.7)
    save("reverse", swish(0.4, 400, 3500)[::-1] + 0.4 * osc(np.linspace(300, 900, int(SR * 0.4)), 0.4, "tri")
         * np.sin(np.linspace(0, np.pi, int(SR * 0.4))), 0.6)
    save("block", mix(0.4, (0, thud(160, 0.2)), (0, 0.7 * osc(540, 0.25, "tri") * env(int(SR * 0.25), curve=9)),
                      (0, 0.5 * osc(813, 0.25) * env(int(SR * 0.25), curve=9))), 0.7)
    save("swap", mix(0.6, (0, swish(0.26, 600, 4000)), (0.24, swish(0.3, 900, 6000)), (0.1, 0.5 * pluck(67, 0.3)),
                     (0.3, 0.5 * pluck(74, 0.3))), 0.65)
    save("steal", mix(0.45, (0, swish(0.3, 900, 6000)), (0.02, 0.5 * osc(np.linspace(900, 300, int(SR * 0.3)), 0.3, "tri")
                                                        * env(int(SR * 0.3)))), 0.6)
    save("combo", verb(mix(0.5, *[(0.06 * i, pluck(m, 0.35)) for i, m in enumerate([72, 76, 79, 84])]), 0.4), 0.6)
    save("call", verb(np.tanh(1.5 * mix(0.6, (0, osc(note(67), 0.14, "saw") * env(int(SR * 0.14), curve=2)),
                                          (0.14, (osc(note(74), 0.4, "saw") + osc(note(79), 0.4, "saw"))
                                           * env(int(SR * 0.4), curve=3)))), 0.4), 0.75)
    save("event", verb(mix(1.2, (0, swish(0.7, 200, 4000)), (0.6, thud(60, 0.5)),
                           *[(0.6, 0.35 * pluck(m, 0.6)) for m in (58, 64, 70)]), 0.8, 0.5), 0.8)
    save("tick", mix(0.07, (0, pluck(88, 0.06, 0.8)), (0, tap)), 0.5)
    save("coin", mix(0.5, (0, pluck(88, 0.12, 0.8)), (0.07, pluck(95, 0.4, 0.8))), 0.5)
    save("reward", verb(mix(1.2, *[(0.1 * i, pluck(m, 0.6, 0.6)) for i, m in enumerate([67, 72, 76, 79, 84, 88])]),
                        0.7, 0.4), 0.7)
    save("notify", verb(mix(0.5, (0, pluck(79, 0.3)), (0.11, pluck(86, 0.35))), 0.4), 0.5)

    def brass(m, d):
        return lowpass(osc(note(m), d, "saw") + osc(note(m) * 1.004, d, "saw"), 2400) * env(int(SR * d), 0.02, 0.1, 1.2)
    v = mix(2.4, *[(a, brass(m, d)) for a, d, ms in [(0, .16, (60, 64, 67)), (.2, .16, (60, 64, 67)), (.4, .3, (65, 69, 72)),
                                                       (.75, 1.5, (67, 71, 74, 79))] for m in ms],
            *[(0.8 + 0.07 * i, 0.8 * pluck(m, 0.6, 0.6)) for i, m in enumerate([79, 83, 86, 91, 95])], (0.75, 1.5 * thud(65, 0.6)))
    save("victory", verb(v, 0.9, 0.35), 0.85)
    df = mix(1.8, *[(a, brass(m, d)) for a, d, ms in [(0, .35, (62, 65)), (.4, .35, (60, 63)), (.8, .9, (55, 58, 62))]
                    for m in ms])
    save("defeat", verb(lowpass(df, 1400), 0.8, 0.35), 0.65)

    # Vrais jeux : le dé qui roule, le cheval qui avance, la carte retournée.
    def knock(f, d=0.05):
        return lowpass(noise(d, f * 0.6, f * 2.2), f * 3) * env(int(SR * d), 0.001, 0.02, 14) + 0.5 * thud(f / 6, d)
    save("dice", verb(mix(0.62, *[(a, (1 - a) * knock(f)) for a, f in [(0, 2600), (0.09, 2200), (0.16, 2900), (0.27, 2400),
                                                                     (0.33, 3100), (0.41, 2000), (0.46, 2700)]]), 0.3, 0.15), 0.75)
    save("hoof", mix(0.12, (0, knock(1500, 0.06)), (0, 0.6 * thud(240, 0.08))), 0.55)
    save("flip", mix(0.2, (0, swish(0.1, 1500, 8000)), (0.08, 0.6 * knock(3200, 0.04))), 0.55)


def music(name, bpm, bars, chords, style):
    beat = 60 / bpm
    dur = bars * 4 * beat
    n = int(SR * dur)
    left, right = np.zeros(n + SR * 3), np.zeros(n + SR * 3)

    def put(at, x, g=1.0, pan=0.0):
        i = int(SR * at)
        left[i:i + len(x)] += x * g * (1 - max(0, pan))
        right[i:i + len(x)] += x * g * (1 + min(0, pan))

    kick = osc(np.linspace(150, 42, int(SR * 0.28)), 0.28) * env(int(SR * 0.28), 0.001, 0.05, 5)
    hat = noise(0.05, 6000, 14000) * env(int(SR * 0.05), 0.0005, 0.02, 7)
    clap = noise(0.16, 900, 5000) * env(int(SR * 0.16), 0.001, 0.05, 7)
    for b in range(bars):
        root, tones = chords[b % len(chords)]
        at = b * 4 * beat
        d = 4 * beat + 0.6
        m = int(SR * d)
        fade = np.minimum(1, np.minimum(np.linspace(0, d / 0.7, m), np.linspace(d / 0.7, 0, m)))
        for i, k in enumerate(tones):
            pad = osc(note(k), d, "saw") + osc(note(k) * 1.005, d, "saw", 0.4)
            pad = lowpass(pad, 900 if style == "menu" else 700) * fade
            put(at, pad, 0.075, (-0.5, 0.5, -0.2, 0.2)[i % 4])
        step = beat / 2
        pattern = [0, 2, 1, 3, 2, 1, 3, 2] if style == "menu" else [0, None, 2, None, 1, 3, None, 2]
        for i, p in enumerate(pattern):
            if p is None:
                continue
            k = tones[p % len(tones)] + (12 if style == "menu" else 0) + (12 if b % 4 == 3 and i > 5 else 0)
            put(at + i * step, pluck(k, 0.7, 0.25), 0.17 if style == "menu" else 0.13, 0.5 * (-1) ** i)
            put(at + i * step + 0.75 * beat, pluck(k, 0.6, 0.15), 0.06, -0.6 * (-1) ** i)
        bass = [0, 3, 4, 6] if style == "menu" else [0, 3, 6]
        for i in bass:
            put(at + i * step, lowpass(osc(note(root), step * 1.5, "saw"), 420) * env(int(SR * step * 1.5), 0.005, 0.05, 2), 0.3)
        for q in range(4):
            if style == "menu" or q % 2 == 0:
                put(at + q * beat, kick, 0.5 if style == "menu" else 0.35)
            if q % 2 == 1:
                put(at + q * beat, clap, 0.14 if style == "menu" else 0.07)
            put(at + (q + 0.5) * beat, hat, 0.1, 0.3)
            if b % 2 == 1:
                put(at + (q + 0.75) * beat, hat, 0.05, -0.3)
    for ch in (left, right):  # la fin se replie sur le début : boucle sans coupure
        ch[:SR * 3] += ch[n:n + SR * 3]
    left, right = np.tanh(left[:n] * 1.1), np.tanh(right[:n] * 1.1)
    save(name, left, 0.7, right, q=3)


OUT.mkdir(parents=True, exist_ok=True)
effects()
if "--no-music" not in sys.argv:
    music("music_menu", 104, 16, [(33, [57, 60, 64, 67]), (29, [53, 57, 60, 64]), (36, [55, 60, 64, 67]), (31, [55, 59, 62, 66])], "menu")
    music("music_game", 88, 16, [(33, [57, 60, 64, 71]), (33, [57, 62, 64, 69]), (29, [53, 57, 60, 67]), (28, [52, 56, 59, 62])], "game")
print(sum(f.stat().st_size for f in OUT.glob("*.ogg")) // 1024, "Ko,", len(list(OUT.glob("*.ogg"))), "sons")
