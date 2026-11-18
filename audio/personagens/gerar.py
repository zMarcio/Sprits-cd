"""Sintetiza Foley e motivos curtos originais, sem amostras externas."""
import array
import math
import random
import sys
import wave
from pathlib import Path

RATE = 44100
OUT = Path(sys.argv[1])
OUT.mkdir(parents=True, exist_ok=True)
TAU = 2 * math.pi


def write(name, duration, voice):
    samples = array.array("h")
    for index in range(round(RATE * duration)):
        time = index / RATE
        edge = min(1.0, time / 0.002, (duration - time) / 0.014)
        samples.append(round(max(-1, min(1, voice(time) * edge)) * 32760))
    with wave.open(str(OUT / f"{name}.wav"), "wb") as track:
        track.setparams((1, 2, RATE, 0, "NONE", "not compressed"))
        track.writeframes(samples.tobytes())


for surface, body, grit, decay in [
    ("calcada", 104, 0.20, 45),
    ("quadra", 78, 0.09, 64),
    ("cultural", 157, 0.12, 50),
    ("praca", 93, 0.26, 40),
]:
    for foot in range(2):
        rng = random.Random(body * 10 + foot)
        state = [0.0]

        def shoe(time):
            noise = rng.uniform(-1, 1)
            state[0] = state[0] * 0.79 + noise * 0.21
            impact = math.sin(TAU * (body + foot * 11) * time) * 0.10 * math.exp(-time * 75)
            grit_sound = state[0] * grit * math.exp(-time * decay)
            scuff = math.sin(TAU * 392 * time) * 0.016 * math.exp(-time * 64)
            return impact + grit_sound + scuff

        write(f"passo_{surface}_{foot}", 0.115, shoe)


def plucked(name, notes, level=0.15, ring=0.20, decay=13):
    duration = max(start for start, _ in notes) + ring

    def voice(time):
        result = 0.0
        for start, pitch in notes:
            age = time - start
            if 0 < age < ring:
                phase = TAU * pitch * age
                attack = min(1, age / 0.005)
                color = math.sin(phase) + 0.31 * math.sin(phase * 2.01) + 0.13 * math.sin(phase * 3.02)
                result += color * attack * math.exp(-age * decay) * level
        return result

    write(name, duration, voice)


plucked("collect", [(0, 587.3), (0.045, 880.0)], ring=0.14, decay=20)
plucked("take", [(0, 440.0), (0.04, 659.3), (0.09, 880.0)], ring=0.15, decay=19)
plucked("deposit", [(0, 196.0), (0.025, 392.0)], level=0.16, ring=0.11, decay=27)
plucked("craft", [(0, 392.0), (0.065, 493.9), (0.13, 587.3), (0.19, 784.0)], ring=0.24)
plucked("correct", [(0, 523.3), (0.055, 659.3), (0.12, 784.0), (0.205, 1046.5)], level=0.17, ring=0.27, decay=11)
plucked("health", [(0, 392.0), (0.04, 523.3), (0.12, 659.3)], level=0.12, ring=0.32, decay=8)
plucked("discard", [(0, 392.0), (0.048, 261.6)], level=0.13, ring=0.12, decay=24)
plucked("error", [(0, 246.9), (0.075, 185.0)], level=0.13, ring=0.15, decay=20)
