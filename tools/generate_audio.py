#!/usr/bin/env python3
"""Deterministic 8-bit chiptune BGM & SFX WAV generator for Emberfall: Pixel Survivors."""

import os
import math
import wave
import struct
import random

OUT_DIR = os.path.join(os.path.dirname(os.path.dirname(os.path.abspath(__file__))), "assets", "audio")
os.makedirs(OUT_DIR, exist_ok=True)
SR = 22050


def save_wav(filename, samples):
    path = os.path.join(OUT_DIR, filename)
    with wave.open(path, "w") as wf:
        wf.setnchannels(1)
        wf.setsampwidth(2)
        wf.setframerate(SR)
        clamped = [max(-1.0, min(1.0, s)) for s in samples]
        data = struct.pack("<" + "h" * len(clamped), *[int(s * 32767) for s in clamped])
        wf.writeframes(data)


def square(phase, duty=0.5):
    return 1.0 if (phase % 1.0) < duty else -1.0


def triangle(phase):
    p = phase % 1.0
    return 4.0 * p - 1.0 if p < 0.5 else 3.0 - 4.0 * p


def note_freq(midi):
    return 440.0 * (2.0 ** ((midi - 69) / 12.0))


def synth_sweep(dur, f0, f1, wave_fn=square, vol=0.35, noise_mix=0.0):
    n = int(SR * dur)
    out = []
    phase = 0.0
    rng = random.Random(42)
    for i in range(n):
        t = i / n
        f = f0 + (f1 - f0) * t
        phase += f / SR
        env = (1.0 - t) ** 1.4
        sig = wave_fn(phase) * (1.0 - noise_mix) + rng.uniform(-1, 1) * noise_mix
        out.append(sig * env * vol)
    return out


def synth_arpeggio(notes, step_dur, vol=0.32, duty=0.5):
    out = []
    for midi in notes:
        f = note_freq(midi)
        n = int(SR * step_dur)
        phase = 0.0
        for i in range(n):
            t = i / n
            phase += f / SR
            env = min(1.0, i / 120.0) * ((1.0 - t) ** 0.7)
            out.append(square(phase, duty) * env * vol)
    return out


def generate_sfx():
    # Crisp 8-bit combat & UI SFX
    save_wav("shoot.wav", synth_sweep(0.08, 680, 260, lambda p: square(p, 0.25), vol=0.22))
    save_wav("hit.wav", synth_sweep(0.07, 220, 90, square, vol=0.28, noise_mix=0.45))
    save_wav("crit.wav", synth_sweep(0.14, 920, 320, lambda p: square(p, 0.5), vol=0.34, noise_mix=0.2))
    save_wav("xp.wav", synth_arpeggio([76, 83], 0.045, vol=0.22, duty=0.25))
    save_wav("coin.wav", synth_arpeggio([83, 88], 0.06, vol=0.26, duty=0.25))
    save_wav("level_up.wav", synth_arpeggio([64, 68, 71, 76, 80, 83], 0.075, vol=0.30, duty=0.5))
    save_wav("chest.wav", synth_arpeggio([60, 64, 67, 72, 76, 79, 84], 0.08, vol=0.32, duty=0.5))
    save_wav("boss_warn.wav", synth_sweep(0.28, 180, 110, square, vol=0.38, noise_mix=0.15) * 2)
    save_wav("hurt.wav", synth_sweep(0.16, 170, 65, square, vol=0.38, noise_mix=0.5))
    save_wav("lightning.wav", synth_sweep(0.14, 1400, 180, square, vol=0.26, noise_mix=0.6))
    save_wav("frost.wav", synth_sweep(0.22, 1100, 520, triangle, vol=0.28, noise_mix=0.25))
    save_wav("click.wav", synth_sweep(0.04, 620, 780, lambda p: square(p, 0.25), vol=0.20))
    save_wav("victory.wav", synth_arpeggio([62, 66, 69, 74, 71, 74, 78, 86], 0.11, vol=0.32, duty=0.5))
    save_wav("game_over.wav", synth_arpeggio([64, 62, 60, 57, 55, 52], 0.14, vol=0.30, duty=0.5))


def generate_bgm():
    """Energetic dark-fantasy D-minor 8-bit chiptune loop (8 bars, 136 BPM)."""
    bpm = 136
    step = 60.0 / bpm / 2.0  # eighth note
    # 64 eighth notes = 8 bars
    lead = [
        74, 0, 77, 79, 81, 0, 79, 77,
        76, 0, 74, 72, 74, 0, 69, 0,
        74, 0, 77, 81, 84, 0, 81, 79,
        77, 76, 74, 72, 74, 0, 0, 0,
        86, 0, 84, 81, 82, 0, 81, 79,
        77, 0, 79, 81, 76, 0, 72, 0,
        74, 77, 81, 86, 84, 81, 79, 77,
        76, 74, 72, 73, 74, 0, 69, 0,
    ]
    bass = [
        50, 50, 57, 50, 50, 50, 57, 50,
        48, 48, 55, 48, 50, 50, 57, 50,
        46, 46, 53, 46, 48, 48, 55, 48,
        50, 50, 57, 50, 50, 57, 53, 50,
        46, 46, 53, 46, 48, 48, 55, 48,
        45, 45, 52, 45, 48, 48, 55, 48,
        46, 46, 53, 46, 48, 48, 55, 48,
        45, 45, 52, 57, 50, 50, 57, 50,
    ]
    arp_chords = [
        (62, 65, 69), (62, 65, 69), (60, 64, 67), (62, 65, 69),
        (58, 62, 65), (60, 64, 67), (62, 65, 69), (62, 65, 69),
        (58, 62, 65), (60, 64, 67), (57, 61, 64), (60, 64, 67),
        (58, 62, 65), (60, 64, 67), (57, 61, 64), (62, 65, 69),
    ]

    total_samples = int(len(lead) * step * SR)
    samples = [0.0] * total_samples
    rng = random.Random(1337)

    p_lead = 0.0
    p_bass = 0.0
    p_arp = 0.0

    for idx in range(len(lead)):
        s0 = int(idx * step * SR)
        s1 = int((idx + 1) * step * SR)
        n_len = max(1, s1 - s0)

        l_midi = lead[idx]
        b_midi = bass[idx]
        chord = arp_chords[(idx // 4) % len(arp_chords)]

        for i in range(n_len):
            pos = s0 + i
            if pos >= total_samples:
                break
            t = i / n_len
            mix = 0.0

            if l_midi > 0:
                p_lead += note_freq(l_midi) / SR
                env = min(1.0, i / 90.0) * (1.0 - 0.35 * t)
                mix += square(p_lead, 0.25) * 0.14 * env

            p_bass += note_freq(b_midi) / SR
            b_env = (1.0 - 0.5 * t)
            mix += triangle(p_bass) * 0.18 * b_env

            arp_note = chord[(i // (n_len // 3 + 1)) % 3]
            p_arp += note_freq(arp_note) / SR
            mix += square(p_arp, 0.5) * 0.055 * (1.0 - 0.4 * t)

            # Soft retro kick/hat percussion
            if idx % 4 == 0 and t < 0.25:
                k_f = 130.0 * (1.0 - t * 3.0) + 40.0
                mix += math.sin(2.0 * math.pi * k_f * (i / SR)) * 0.16 * (1.0 - t * 4.0)
            elif idx % 2 == 1 and t < 0.15:
                mix += rng.uniform(-1, 1) * 0.045 * (1.0 - t / 0.15)

            samples[pos] = mix

    save_wav("bgm_main.wav", samples)


if __name__ == "__main__":
    generate_sfx()
    generate_bgm()
    files = sorted(os.listdir(OUT_DIR))
    print(f"Generated {len(files)} audio assets in {OUT_DIR}")
