"""Synthesises the game's background music (no third-party samples).

Run: python3 tools/generate_music.py assets/music   (needs numpy and ffmpeg
with libvorbis)

A slow, soft loop at 72 beats per minute in C major: a warm pad, an
electric piano picking the chords, a round bass, a music-box melody and a
faint brush. Every note wraps around the end of the loop and the reverb is
a circular convolution, so the loop has no seam. Writes
`terminal_breeze.ogg` (stereo, Ogg Vorbis, plays gaplessly on Android).
"""
import os
import subprocess
import sys
import tempfile
import wave

import numpy as np

SR = 44100
BPM = 72
BEAT = 60 / BPM
BARS = 32
BEATS = BARS * 4
LENGTH = int(round(BEATS * BEAT * SR))
OUT = sys.argv[1]

rng = np.random.default_rng(22)


def hz(midi):
    return 440.0 * 2 ** ((midi - 69) / 12)


def t(d):
    return np.arange(int(SR * d)) / SR


def adsr(n, attack, release):
    """Soft attack and release over n samples (seconds)."""
    env = np.ones(n)
    a = min(n, max(1, int(SR * attack)))
    r = min(n - a, max(1, int(SR * release)))
    env[:a] = np.sin(np.linspace(0, np.pi / 2, a)) ** 2
    if r > 0:
        env[n - r:] *= np.cos(np.linspace(0, np.pi / 2, r)) ** 2
    return env


def add(track, beat, signal, gain=1.0, pan=0.0):
    """Adds a mono signal at [beat], wrapping past the end of the loop."""
    start = int(round(beat * BEAT * SR)) % LENGTH
    left = signal * gain * np.sqrt(0.5 * (1 - pan))
    right = signal * gain * np.sqrt(0.5 * (1 + pan))
    idx = (start + np.arange(len(signal))) % LENGTH
    np.add.at(track[0], idx, left)
    np.add.at(track[1], idx, right)


# Instruments -------------------------------------------------------------


def pad(midi, beats):
    """Warm pad: a few soft harmonics, two voices a few cents apart."""
    d = beats * BEAT + 1.6
    x = t(d)
    out = np.zeros_like(x)
    for cents in (-6, 6):
        f = hz(midi) * 2 ** (cents / 1200)
        for k, a in ((1, 1.0), (2, 0.28), (3, 0.08)):
            out += a * np.sin(2 * np.pi * f * k * x + rng.uniform(0, 6.28))
    swell = 1 + 0.08 * np.sin(2 * np.pi * 0.18 * x)
    return out * swell * adsr(len(x), 1.1, 1.6)


def epiano(midi, beats):
    """Electric piano: two-operator FM whose brightness fades fast."""
    d = beats * BEAT + 1.2
    x = t(d)
    f = hz(midi)
    index = 1.1 * np.exp(-6 * x) + 0.15
    tone = np.sin(2 * np.pi * f * x + index * np.sin(2 * np.pi * f * x))
    tine = 0.12 * np.sin(2 * np.pi * f * 7 * x) * np.exp(-30 * x)
    env = np.exp(-2.2 * x) * adsr(len(x), 0.004, 0.5)
    return (tone + tine) * env


def bass(midi, beats):
    x = t(beats * BEAT + 0.4)
    f = hz(midi)
    tone = np.sin(2 * np.pi * f * x) + 0.18 * np.sin(4 * np.pi * f * x)
    return tone * np.exp(-0.9 * x) * adsr(len(x), 0.02, 0.35)


def bell(midi, beats):
    """Music box: a sine with a quiet octave and a faint glassy partial."""
    x = t(beats * BEAT + 1.8)
    f = hz(midi)
    tone = (
        np.sin(2 * np.pi * f * x)
        + 0.22 * np.sin(2 * np.pi * f * 2 * x) * np.exp(-3 * x)
        + 0.06 * np.sin(2 * np.pi * f * 4.07 * x) * np.exp(-6 * x)
    )
    return tone * np.exp(-1.6 * x) * adsr(len(x), 0.006, 0.6)


def flute(midi, beats):
    """A breathy sine with a slow vibrato, for the second time round."""
    x = t(beats * BEAT + 0.5)
    f = hz(midi)
    vib = 1 + 0.004 * np.sin(2 * np.pi * 5 * x) * np.minimum(1, x * 1.5)
    phase = 2 * np.pi * np.cumsum(f * vib) / SR
    breath = np.convolve(rng.normal(size=len(x)), np.ones(40) / 40, 'same')
    tone = np.sin(phase) + 0.1 * np.sin(2 * phase) + 0.05 * breath
    return tone * adsr(len(x), 0.12, 0.45)


def brush(beats):
    x = t(beats * BEAT)
    noise = rng.normal(size=len(x))
    noise = noise - np.convolve(noise, np.ones(6) / 6, 'same')
    return noise * np.exp(-28 * x) * adsr(len(x), 0.003, 0.05)


# Score -------------------------------------------------------------------

# One chord per bar: (bass root, pad and piano notes).
FMAJ7 = (41, (65, 69, 72, 76))
EM7 = (40, (64, 67, 71, 74))
DM7 = (38, (62, 65, 69, 72))
CMAJ7 = (36, (60, 64, 67, 71))
GSUS = (43, (62, 65, 67, 72))
AM7 = (45, (60, 64, 67, 69))
G6 = (43, (62, 64, 67, 71))
SECTION_A = [FMAJ7, EM7, DM7, CMAJ7, FMAJ7, EM7, DM7, GSUS]
SECTION_B = [AM7, FMAJ7, CMAJ7, G6, AM7, FMAJ7, DM7, GSUS]
CHORDS = (SECTION_A + SECTION_B) * 2

# Melody of one time round, (beat, note, beats), beats from the loop start.
MELODY_A = [
    (0, 76, 1.5), (1.5, 72, 0.5), (2, 69, 2),
    (4, 67, 1), (5, 71, 1), (6, 74, 2),
    (8, 72, 1.5), (9.5, 69, 0.5), (10, 67, 2),
    (12, 64, 1), (13, 67, 1), (14, 72, 2),
    (16, 76, 1), (17, 77, 0.5), (17.5, 76, 0.5), (18, 72, 2),
    (20, 74, 1), (21, 71, 1), (22, 67, 2),
    (24, 69, 1), (25, 72, 1), (26, 77, 1.5), (27.5, 76, 0.5),
    (28, 74, 3),
]
MELODY_B = [
    (32, 76, 1.5), (33.5, 79, 0.5), (34, 76, 1), (35, 74, 1),
    (36, 72, 2), (38, 69, 2),
    (40, 67, 1), (41, 72, 1), (42, 76, 1.5), (43.5, 74, 0.5),
    (44, 74, 2), (46, 76, 1), (47, 74, 1),
    (48, 72, 1.5), (49.5, 69, 0.5), (50, 72, 1), (51, 76, 1),
    (52, 81, 2), (54, 79, 1), (55, 76, 1),
    (56, 77, 1), (57, 76, 1), (58, 74, 1), (59, 72, 1),
    (60, 74, 2.5), (63, 67, 1),
]

# The piano picks each chord: (beat in the bar, chord note, beats).
PICKING = [(0, 0, 1.5), (1, 2, 1), (1.5, 3, 1), (2.5, 1, 1), (3, 2, 1)]


def render():
    pads = np.zeros((2, LENGTH))
    keys = np.zeros((2, LENGTH))
    low = np.zeros((2, LENGTH))
    lead = np.zeros((2, LENGTH))
    kit = np.zeros((2, LENGTH))
    for bar, (root, notes) in enumerate(CHORDS):
        b = bar * 4
        for i, n in enumerate(notes):
            add(pads, b, pad(n - 12 if i == 0 else n, 4), 0.07, (i - 1.5) * 0.3)
        for beat, i, beats in PICKING:
            pan = (-0.35, 0.1, 0.35, -0.1)[i]
            add(keys, b + beat, epiano(notes[i], beats), 0.16, pan)
        add(low, b, bass(root, 2.5), 0.32)
        add(low, b + 2.5, bass(root + 7, 1.5), 0.2)
        if bar % 16 >= 4:
            for beat in (1, 3):
                add(kit, b + beat, brush(0.25), 0.018, 0.4)
            add(kit, b + 3.5, brush(0.2), 0.01, -0.4)
    for beat, n, beats in MELODY_A + MELODY_B:
        add(lead, beat, bell(n, beats), 0.2, 0.15)
    # Second time round: the first half rests, the second sings on a flute.
    for beat, n, beats in MELODY_B:
        add(lead, 64 + beat, flute(n, beats), 0.13, -0.15)
    for beat, n, beats in MELODY_B[::3]:
        add(lead, 64 + beat + 0.5, bell(n + 12, 1), 0.05, 0.4)
    dry = pads + keys + low + 0.9 * lead + kit
    wet = reverb(pads * 0.6 + keys + lead * 1.2)
    return dry * 0.75 + wet * 0.45


def reverb(x, seconds=2.6):
    """A hall: decaying noise, different in each ear, convolved around the
    loop (circular, so the tail of the end rings over the start)."""
    n = int(SR * seconds)
    out = np.zeros_like(x)
    for ch in range(2):
        ir = np.zeros(LENGTH)
        tail = rng.normal(size=n) * np.exp(-6.9 * np.arange(n) / n)
        # Duller as it decays: a running mean that widens.
        tail = np.convolve(tail, np.ones(5) / 5, 'same')
        ir[int(SR * 0.025):int(SR * 0.025) + n] = tail[: LENGTH - int(SR * 0.025)]
        ir /= np.sqrt((ir ** 2).sum())
        out[ch] = np.fft.irfft(np.fft.rfft(x[ch]) * np.fft.rfft(ir), LENGTH)
    return out


def soften(x):
    """Rolls off the top: the loop is for the background."""
    return (np.roll(x, 1, axis=1) + x + np.roll(x, -1, axis=1)) / 3


def save(x, name):
    x = soften(x)
    # Peaks at 0.35 (-9 dB): the sound effects stay above the music at the
    # same volume setting.
    x = np.tanh(x / np.abs(x).max() * 1.2) / np.tanh(1.2) * 0.35
    pcm = (x.T * 32767).astype(np.int16)
    os.makedirs(OUT, exist_ok=True)
    with tempfile.TemporaryDirectory() as tmp:
        wav = os.path.join(tmp, 'music.wav')
        with wave.open(wav, 'wb') as w:
            w.setnchannels(2)
            w.setsampwidth(2)
            w.setframerate(SR)
            w.writeframes(pcm.tobytes())
        subprocess.run(
            ['ffmpeg', '-y', '-loglevel', 'error', '-i', wav, '-c:a',
             'libvorbis', '-q:a', '3', os.path.join(OUT, name)],
            check=True,
        )


save(render(), 'terminal_breeze.ogg')
print('ok')
