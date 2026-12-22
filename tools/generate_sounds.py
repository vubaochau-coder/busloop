"""Synthesises the game's sound effects (no third-party samples).

Run: python3 tools/generate_sounds.py assets/sounds   (needs numpy)

Adapted from the Akari project's generator; the sounds are new.
"""
import sys
import wave

import numpy as np

SR = 44100
OUT = sys.argv[1]


def t(d):
    return np.arange(int(SR * d)) / SR


def tone(f, d, decay, harm=(1, 0.35, 0.12)):
    x = t(d)
    env = np.exp(-decay * x) * np.minimum(1, x * 300)
    return sum(a * np.sin(2 * np.pi * f * (i + 1) * x) for i, a in enumerate(harm)) * env


def glide(f0, f1, d):
    """A sine whose pitch moves from f0 to f1 over d seconds."""
    fr = np.linspace(f0, f1, int(SR * d))
    return np.sin(2 * np.pi * np.cumsum(fr) / SR)


def square(f, d, soft=6):
    """A rounded square wave (a few odd harmonics), like an old horn."""
    x = t(d)
    return sum(np.sin(2 * np.pi * f * k * x) / k for k in range(1, soft * 2, 2))


def fade_tail(x, ms=8):
    n = int(SR * ms / 1000)
    x = x.copy()
    x[-n:] *= np.linspace(1, 0, n)
    return x


# Effects are short: they sit well above the music (whose loop peaks at
# 0.35, see generate_music.py) at the same volume setting.
LOUDER = 1.9


def save(name, x, peak):
    x = fade_tail(x)
    x = x / max(1e-9, np.abs(x).max()) * min(0.95, peak * LOUDER)
    with wave.open(f'{OUT}/{name}.wav', 'wb') as w:
        w.setnchannels(1)
        w.setsampwidth(2)
        w.setframerate(SR)
        w.writeframes((x * 32767).astype(np.int16).tobytes())


def mix(length, parts):
    """parts: (start seconds, signal, gain)."""
    out = np.zeros(int(SR * length))
    for start, s, gain in parts:
        o = int(SR * start)
        n = min(len(s), len(out) - o)
        out[o:o + n] += s[:n] * gain
    return out


rng = np.random.default_rng(7)
rng_tap = np.random.default_rng(11)

# Tap: a bus pulls out, a short engine "vroom" rising in pitch with a
# light click on top. Above 300 Hz with bright harmonics, so that phone
# speakers (which drop the low end) play it clearly.
x = t(0.16)
rev = np.sin(2 * np.pi * np.cumsum(np.linspace(330, 520, len(x))) / SR)
rev = np.tanh(3 * rev) * (0.75 + 0.25 * np.sin(2 * np.pi * 38 * x))
click = rng_tap.normal(size=len(x)) * np.exp(-260 * x)
save('tap', (rev * np.exp(-14 * x) + 0.35 * click) * np.minimum(1, x * 600), 0.45)

# Refused tap: two short low honks.
honk = square(196, 0.09, 4) * np.minimum(1, t(0.09) * 300)
save('refused', mix(0.24, [(0, honk, 1), (0.12, honk, 1)]), 0.35)

# A passenger boards: a bubbly pop, one pitch per step of a combo
# (pentatonic, going up while passengers keep boarding).
steps = [523.25, 587.33, 659.25, 783.99, 880.0, 1046.5, 1174.66, 1318.5]
for i, f in enumerate(steps):
    x = t(0.09)
    pop = glide(f * 0.7, f * 1.15, 0.09) * np.exp(-40 * x) * np.minimum(1, x * 800)
    save(f'board_{i}', pop + tone(f * 2, 0.09, 50, (0.2,)), 0.45)

# A bus is full: a cheerful "beep-beep" horn and a small bell.
beep = square(523.25, 0.08, 3) * np.minimum(1, t(0.08) * 400)
save('full', mix(0.45, [(0, beep, 0.6), (0.11, beep, 0.6), (0.2, tone(1567.98, 0.25, 12), 0.7)]), 0.45)

# Jam: a falling "wah-wah" on a low horn.
x = t(0.8)
wah = np.sin(2 * np.pi * np.cumsum(np.linspace(220, 140, len(x))) / SR)
wah = (wah + 0.4 * np.sign(wah)) * (0.6 + 0.4 * np.sin(2 * np.pi * 4 * x)) * np.exp(-2 * x)
save('jam', wah * np.minimum(1, x * 200), 0.45)

# Win: a short fanfare going up, then a bright chord.
notes = [523.25, 659.25, 783.99, 1046.5]
parts = [(i * 0.1, tone(f, 0.3, 8), 0.6) for i, f in enumerate(notes)]
parts += [(0.42, tone(f, 0.8, 4), 0.45) for f in (523.25, 659.25, 783.99, 1046.5)]
save('win', mix(1.25, parts), 0.5)

# Booster: an airy whoosh.
x = t(0.4)
noise = np.convolve(rng.normal(size=len(x)), np.ones(12) / 12, 'same')
save('booster', noise * np.sin(np.pi * x / 0.4) ** 2 + glide(300, 900, 0.4) * 0.15
     * np.sin(np.pi * x / 0.4), 0.4)

# Coins: two quick bright dings.
save('coin', mix(0.35, [(0, tone(1975.5, 0.2, 18), 0.8), (0.07, tone(2637.0, 0.28, 14), 0.8)]), 0.4)

# Button: a soft, short pixel "tick", quieter than the game sounds.
x = t(0.05)
tick = np.sin(2 * np.pi * 1760 * x) + 0.3 * np.sin(2 * np.pi * 3520 * x)
save('click', tick * np.exp(-90 * x) * np.minimum(1, x * 2000), 0.2)

print('ok')
