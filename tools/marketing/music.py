"""Makes the background music for the promo videos. Written for this project, so
there is nothing to license. Usage: python3 music.py <output.wav>"""
import sys, wave
import numpy as np
R, BPM, LEN = 44100, 104, 40
beat = 60 / BPM
out = np.zeros(R * LEN + R * 4, np.float32)
hz = lambda n: 440 * 2 ** ((n - 69) / 12)
def put(t, x, g):
    i = int(t * R)
    if i + len(x) < len(out): out[i:i + len(x)] += (x * g).astype(np.float32)
def tone(n, d, a, parts):
    t = np.arange(int(d * R)) / R
    return sum(g * np.sin(2 * np.pi * hz(n) * k * t) for k, g in parts) * np.minimum(1, t / a) * np.exp(-t * 3 / d)
rng = np.random.default_rng(4)
chords = [(57, 60, 64, 67), (53, 57, 60, 64), (48, 55, 60, 64), (55, 59, 62, 67)]
bars = int(LEN / (beat * 4))
for b in range(bars):
    c, t0 = chords[b % 4], b * beat * 4
    for n in c: put(t0, tone(n, beat * 4.6, .25, [(1, 1), (2, .25), (1.004, .7)]), .035)
    for s in range(8):
        put(t0 + s * beat / 2, tone(c[[0, 2, 1, 3, 2, 1, 3, 2][s]] + 12, .5, .004, [(1, 1), (2, .4), (3, .15)]), .07)
        put(t0 + s * beat / 2, tone(c[0] - 24 if c[0] > 50 else c[0] - 12, .32, .01, [(1, 1), (2, .3)]), .12 if s in (0, 3, 6) else 0)
    if b >= 1:
        for s in range(4):
            t = np.arange(int(.22 * R)) / R
            put(t0 + s * beat, np.sin(2 * np.pi * (48 * t + 6 * (1 - np.exp(-t * 30)))) * np.exp(-t * 16), .3)
            h = np.diff(rng.standard_normal(int(.05 * R) + 1)) * np.exp(-np.arange(int(.05 * R)) / R * 90)
            put(t0 + (s + .5) * beat, h, .035)
            if s % 2: put(t0 + s * beat, rng.standard_normal(int(.12 * R)) * np.exp(-np.arange(int(.12 * R)) / R * 38), .05)
out = out[:R * LEN]; out = np.tanh(out / np.abs(out).max() * 1.4) * .6
with wave.open(sys.argv[1], 'wb') as w:
    w.setnchannels(1); w.setsampwidth(2); w.setframerate(R); w.writeframes((out * 32767).astype('<i2').tobytes())
