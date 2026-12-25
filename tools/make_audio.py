"""Fabrique tous les sons du jeu : bruitages, musiques et charabia des suspects.

Aucun échantillon importé : tout est calculé ici.
Usage : python3 tools/make_audio.py   (numpy et ffmpeg requis)
"""
import os
import subprocess
import wave
from concurrent.futures import ThreadPoolExecutor

import numpy as np

SR = 22050
OUT = os.path.join(os.path.dirname(__file__), '..', 'app', 'assets', 'audio')
rng = np.random.default_rng(7)


def tt(d):
    return np.arange(int(d * SR)) / SR


def env(n, a=0.005, r=0.05):
    e = np.ones(n)
    k = max(1, int(a * SR))
    e[:k] = np.linspace(0, 1, k)[: len(e[:k])]
    k = max(1, int(r * SR))
    e[-k:] *= np.linspace(1, 0, k)[-len(e[-k:]):]
    return e


def band(x, lo, hi):
    f = np.fft.rfftfreq(len(x), 1 / SR)
    m = 1 / (1 + (lo / np.maximum(f, 1)) ** 4) / (1 + (f / hi) ** 4)
    return np.fft.irfft(np.fft.rfft(x) * m, len(x))


def noise(d):
    return rng.standard_normal(int(d * SR))


def sweep(f0, f1, d, curve=1.0):
    t = tt(d)
    f = f0 + (f1 - f0) * (t / d) ** curve
    return np.sin(2 * np.pi * np.cumsum(f) / SR)


def put(buf, x, at, g=1.0):
    i = int(at * SR)
    x = x[: max(0, len(buf) - i)]
    buf[i:i + len(x)] += x * g


def norm(x, peak=0.85):
    return x * peak / max(1e-9, np.abs(x).max())


def save(name, x, peak=0.85):
    x = norm(np.tanh(norm(x, 1.15)), peak)
    path = os.path.join(OUT, name + '.wav')
    with wave.open(path, 'wb') as w:
        w.setnchannels(1)
        w.setsampwidth(2)
        w.setframerate(SR)
        w.writeframes((x * 32767).astype('<i2').tobytes())
    return path


# --- Instruments ------------------------------------------------------------------

def hz(m):
    return 440 * 2 ** ((m - 69) / 12)


def pluck(m, d=0.5, bright=6, decay=5.0):
    t = tt(d)
    f = hz(m)
    x = sum(np.sin(2 * np.pi * f * h * t) * np.exp(-t * decay * (0.6 + h * 0.5)) / h for h in range(1, bright) if f * h < SR / 2)
    return x * env(len(t), 0.004, 0.04)


def bass(m, d=0.5):
    t = tt(d)
    x = pluck(m, d, 5, 3.0)
    return x + 0.25 * band(noise(d), 60, 900) * np.exp(-t * 60)


def harpsi(m, d=0.35):
    t = tt(d)
    f = hz(m)
    x = sum(np.sin(2 * np.pi * f * h * t + h) * np.exp(-t * (6 + h)) / h ** 0.6 for h in range(1, 14) if f * h < SR / 2)
    return x * env(len(t), 0.002, 0.04) * 0.6


def kazoo(m, d=0.4, slide=-1.5):
    t = tt(d)
    vib = 0.25 * np.sin(2 * np.pi * 6.2 * t) * np.clip(t * 6 - 0.6, 0, 1)
    f = 440 * 2 ** ((m - 69 + vib + slide * np.exp(-t * 28)) / 12)
    ph = 2 * np.pi * np.cumsum(f) / SR
    x = np.tanh(2.4 * (np.sin(ph) + 0.6 * np.sin(2 * ph + 0.4) + 0.3 * np.sin(3 * ph)))
    x += 0.35 * np.sign(np.sin(ph)) * (0.6 + 0.4 * np.sin(2 * np.pi * 71 * t))
    return band(x, 350, 3600) * env(len(t), 0.02, 0.05)


def tick(d=0.05):
    return band(noise(d), 5000, 9500) * np.exp(-tt(d) * 70)


def snap():
    return band(noise(0.12), 1300, 5200) * np.exp(-tt(0.12) * 45)


def brush(d=0.16):
    t = tt(d)
    return band(noise(d), 2200, 8000) * np.sin(np.pi * t / d) ** 1.5


def kick(d=0.22):
    return sweep(130, 42, d, 0.4) * np.exp(-tt(d) * 13)


def track(bpm, bars, parts, name, swing=0.12):
    """parts : {instrument: (gain, "suite de 8 croches par mesure")}. '.' = silence, '-' = tenue."""
    e = 60 / bpm / 2
    n = int(bars * 8 * e * SR)
    buf = np.zeros(n + SR * 2)
    for fn, gain, seq in parts:
        toks = seq.split()
        toks = (toks * (bars * 8 // len(toks) + 1))[: bars * 8]
        i = 0
        while i < len(toks):
            if toks[i] in '.-':
                i += 1
                continue
            j = i + 1
            while j < len(toks) and toks[j] == '-':
                j += 1
            at = i * e + (swing * e * 2 if i % 2 else 0)
            for note in toks[i].split('+'):
                x = fn() if note == 'x' else fn(int(note), max(0.12, (j - i) * e * 0.95))
                put(buf, x, at, gain)
            i = j
    # La queue du dernier temps retombe sur le début : la boucle est invisible.
    buf[: SR * 2] += buf[n: n + SR * 2]
    path = save(name, buf[:n], 0.6)
    subprocess.run(['ffmpeg', '-v', 'error', '-y', '-i', path, '-b:a', '80k', path[:-4] + '.mp3'], check=True)
    os.remove(path)


def music():
    track(112, 8, [
        (bass, .9, '45 . 48 . 51 . 52 .  45 . 43 . 41 . 40 .  38 . 41 . 44 . 45 .  40 . 44 . 47 . 40 40  45 . 48 . 51 . 52 .  45 . 43 . 41 . 40 .  41 . 45 . 40 . 44 .  45 . 40 . 45 . . .'),
        (harpsi, .32, '. 57+60+64 . 57+60+64 . 57+60+64 . 57+60+64  . 57+60+64 . 57+60 . 57+60+65 . 56+59+64  . 57+62+65 . 57+62+65 . 57+60+64 . 57+60+64  . 56+59+62 . 56+59+62 . 56+59+62 . 56+59'),
        (kazoo, .3, '69 . 72 71 69 . 64 .  69 . 72 71 76 - . .  77 76 74 . 72 . 69 .  71 - 68 - 64 - . .  69 . 72 71 69 . 64 .  69 . 72 71 76 - . .  77 . 76 . 75 . 74 .  72 71 69 - . 69 . .'),
        (snap, .5, '. . x . . . x .'),
        (brush, .22, 'x . x x x . x x'),
        (kick, .55, 'x . . . x . . .'),
    ], 'music_menu')
    track(92, 8, [
        (bass, .85, '45 . . 45 48 . 47 .  45 . . 45 43 . 44 .  41 . . 41 45 . 44 .  40 . 40 . 44 . 46 .'),
        (lambda m, d: pluck(m, 0.3, 4, 9), .5, '69 . 76 . 75 . 76 .  . . 72 . 71 . 69 .  65 . 72 . 71 . 72 .  . . 71 . 68 . 64 .  69 . 76 . 75 . 76 .  . . 81 . 80 . 76 .  77 . 75 . 74 . 72 .  71 . 68 . 71 . . .'),
        (tick, .4, 'x . x x x . x .'),
        (snap, .35, '. . . . . . x .'),
    ], 'music_scene')
    track(120, 8, [
        (bass, .85, '40 40 . 40 . 40 43 .  40 40 . 40 . 39 38 .  36 36 . 36 . 36 40 .  35 35 . 35 . 39 42 .'),
        (harpsi, .22, '. . 64+67 . . . 64+67 .  . . 64+67 . . 63+67 . .  . . 60+64 . . . 60+64 .  . . 59+63 . . 59+63+66 . .'),
        (lambda m, d: pluck(m, 0.2, 3, 12), .4, '. . . . 88 . 87 .  . . . . . . . .  . . . . 84 . 83 .  . . . . . . 82 83'),
        (tick, .4, 'x x x x x x x x'),
        (kick, .5, 'x . . . x . . .'),
        (snap, .28, '. . x . . . x .'),
    ], 'music_grill')
    track(76, 4, [
        (bass, 1, '33 - - . 33 - 34 .  33 - - . 32 - 31 .  29 - - . 29 - 30 .  28 - - . 28 28 28 28'),
        (harpsi, .3, '57+63+69 . . . . . . .  57+62+68 . . . . . . .  53+59+65 . . . . . . .  52+56+62 . . . 53+57+63 . 54+58+64 .'),
        (kick, .9, 'x x . . x x . .'),
        (tick, .3, 'x . x . x . x .'),
    ], 'music_trial')


# --- Bruitages ---------------------------------------------------------------------

def sfx():
    t = tt(.07)
    save('tap', np.sin(2 * np.pi * (520 + 900 * np.exp(-t * 90)) * t) * np.exp(-t * 55), .5)
    t = tt(.16)
    save('pop', sweep(260, 1100, .16, .5) * np.exp(-t * 24), .7)
    save('whoosh', band(noise(.34), 400, 3800) * np.sin(np.pi * tt(.34) / .34) ** 2, .55)
    # Pièce à conviction : papier, puis deux notes.
    b = np.zeros(int(.75 * SR))
    put(b, band(noise(.16), 2500, 8000) * np.sin(np.pi * tt(.16) / .16), 0, .35)
    put(b, harpsi(76, .4), .12)
    put(b, harpsi(83, .5), .22)
    save('clue', b, .7)
    # MYTHO : gros coup de poing sur la table, avec corne.
    b = np.zeros(int(1.1 * SR))
    put(b, sweep(170, 38, .5, .4) * np.exp(-tt(.5) * 8), 0, 1.5)
    put(b, band(noise(.3), 200, 5000) * np.exp(-tt(.3) * 18), 0, .5)
    for m in (52, 58, 64):
        put(b, kazoo(m, .7, -5), .05, .5)
    save('slam', b, .95)
    b = np.zeros(int(.9 * SR))
    put(b, kazoo(60, .3), 0)
    put(b, kazoo(54, .5, 0), .3)
    save('nope', b, .7)
    # Tampon.
    b = np.zeros(int(.5 * SR))
    put(b, kick(.3), 0, 1.6)
    put(b, band(noise(.12), 300, 3000) * np.exp(-tt(.12) * 40), 0, .8)
    save('stamp', b, .95)
    # Roulement de tambour, 3,2 s, qui monte.
    d = 3.2
    b = np.zeros(int(d * SR))
    for i, at in enumerate(np.arange(0, d - .1, .046)):
        hit = band(noise(.09), 180, 4200) * np.exp(-tt(.09) * 38) + .5 * np.sin(2 * np.pi * 190 * tt(.09)) * np.exp(-tt(.09) * 30)
        put(b, hit, at, (.35 + .65 * at / d) * (1 if i % 2 else .8))
    save('drumroll', b, .8)
    # Victoire et défaite.
    b = np.zeros(int(2.6 * SR))
    for m, at, l in [(60, 0, .16), (64, .16, .16), (67, .32, .16), (72, .48, .34), (67, .84, .16), (72, 1.0, 1.3)]:
        put(b, kazoo(m, l), at, .7)
        put(b, kazoo(m - 5 if m != 72 else 64, l), at, .4)
        put(b, harpsi(m + 12, .4), at, .5)
    for at in np.arange(1.0, 2.2, .1):
        put(b, tick(), at, .5)
    put(b, kick(), 0, .8)
    put(b, kick(), 1.0, 1)
    save('win', b, .85)
    b = np.zeros(int(2.7 * SR))
    for m, at, l in [(58, 0, .42), (57, .46, .42), (56, .92, .42)]:
        put(b, kazoo(m, l), at, .8)
    t = tt(1.25)
    wob = 440 * 2 ** ((55 - 69 - t * 3.2 + .7 * np.sin(2 * np.pi * 6 * t)) / 12)
    ph = 2 * np.pi * np.cumsum(wob) / SR
    put(b, band(np.tanh(2.4 * (np.sin(ph) + .6 * np.sin(2 * ph))), 200, 3000) * env(len(t), .02, .4), 1.38, .9)
    save('lose', b, .8)
    # Hurlement du coupable : bien trop long, bien trop aigu.
    d = 1.7
    t = tt(d)
    f = 520 + 480 * np.sin(np.pi * np.clip(t / d, 0, 1)) + 70 * np.sin(2 * np.pi * 8.5 * t)
    ph = 2 * np.pi * np.cumsum(f) / SR
    x = sum(np.sin(h * ph) * np.exp(-((h * f - 1100) / 900) ** 2) for h in range(1, 7)) + .5 * band(noise(d), 1500, 4500) * .4
    save('scream', x * env(len(t), .03, .35), .85)
    # Ooooh du public.
    d = 1.5
    b = np.zeros(int(d * SR))
    t = tt(d)
    for i in range(22):
        f0 = rng.uniform(130, 330)
        f = f0 * (1 + .16 * np.sin(np.pi * t / d * rng.uniform(.8, 1.2))) * (1 + .008 * np.sin(2 * np.pi * rng.uniform(4, 7) * t))
        ph = 2 * np.pi * np.cumsum(f) / SR + rng.uniform(0, 6)
        v = sum(np.sin(h * ph) * (np.exp(-((h * f0 - 430) / 130) ** 2) + .5 * np.exp(-((h * f0 - 850) / 150) ** 2)) for h in range(1, 9))
        put(b, v * np.sin(np.pi * np.clip(t / d, 0, 1)) ** 1.2, rng.uniform(0, .06), .3)
    save('gasp', b, .75)
    # Marteau du tribunal.
    b = np.zeros(int(.9 * SR))
    for at in (0, .22, .44):
        x = (np.sin(2 * np.pi * 420 * tt(.2)) + .7 * np.sin(2 * np.pi * 977 * tt(.2))) * np.exp(-tt(.2) * 38)
        put(b, x, at)
        put(b, band(noise(.05), 800, 6000) * np.exp(-tt(.05) * 90), at, .4)
    save('gavel', b, .85)
    # Achat / déblocage.
    b = np.zeros(int(1.1 * SR))
    for i, m in enumerate((72, 76, 79, 84, 88)):
        put(b, harpsi(m, .5), i * .075)
    put(b, tick(.3), .4, .8)
    save('unlock', b, .7)
    # Compte à rebours.
    save('beep', np.sign(np.sin(2 * np.pi * 660 * tt(.12))) * env(int(.12 * SR), .003, .05), .4)
    # Flash d'appareil photo.
    b = np.zeros(int(.4 * SR))
    put(b, band(noise(.04), 1500, 8000) * np.exp(-tt(.04) * 90), 0)
    put(b, band(noise(.05), 1000, 6000) * np.exp(-tt(.05) * 80), .09, .8)
    put(b, sweep(2500, 6000, .28) * np.exp(-tt(.28) * 8), .1, .12)
    save('camera', b, .7)
    # Boing.
    t = tt(.5)
    f = 180 + 160 * np.sin(2 * np.pi * 11 * t) * np.exp(-t * 5) + 120 * t
    save('boing', np.sin(2 * np.pi * np.cumsum(f) / SR) * np.exp(-t * 6), .7)


# --- Charabia -------------------------------------------------------------------------

VOWELS = {'a': (800, 1250, 2600), 'o': (480, 850, 2500), 'e': (480, 1850, 2600), 'i': (300, 2250, 3000), 'u': (330, 700, 2300)}

# (hauteur en Hz, syllabes par seconde, formants ×, souffle, vibrato, effet)
SPEAKERS = {
    'rosa': (290, 6.0, 1.15, .05, .5, None),
    'kipik': (360, 9.5, 1.35, .04, .1, None),
    'fork': (170, 5.2, 1.0, .03, .25, 'metal'),
    'turbo': (150, 8.6, 1.05, .35, .1, 'drive'),
    'yetina': (220, 4.4, 1.0, 3.0, .1, 'whisper'),
    'carl': (125, 5.4, .95, .22, .2, 'drive'),
    'solange': (330, 4.6, 1.1, .04, 1.6, None),
    'zblorg': (180, 7.0, 1.2, .08, .6, 'gurgle'),
    'bajoues': (250, 7.6, 1.2, .05, .1, 'muffled'),
    'plumeone': (92, 4.6, .85, .25, .2, 'coo'),
    'mamie': (270, 7.0, 1.12, .12, .9, 'creak'),
    'fredo': (110, 5.6, .9, .06, .1, 'buzz'),
}


def babble(name):
    f0, rate, form, breath, vib, fx = SPEAKERS[name]
    r = np.random.default_rng(sum(map(ord, name)))
    d = 3.2
    b = np.zeros(int(d * SR))
    at, k = 0.02, 0
    while at < d - .32:
        l = min(.3, r.uniform(.62, .95) / rate)
        if r.random() < .12:
            at += l * .9
            continue
        t = tt(l)
        p = f0 * 2 ** (r.uniform(-3.5, 4.5) / 12) * (1 + r.uniform(-.12, .2) * t / l)
        p = p * (1 + .02 * vib * np.sin(2 * np.pi * 6 * t))
        ph = 2 * np.pi * np.cumsum(p) / SR
        v1, v2 = VOWELS[r.choice(list('aoeiu'))], VOWELS[r.choice(list('aoeiu'))]
        mix = np.clip(t / l * 1.4 - .2, 0, 1)
        x = np.zeros(len(t))
        fm = [(a * (1 - mix) + c * mix) * form for a, c in zip(v1, v2)]
        for h in range(1, int(min(4500, SR / 2.2) / f0)):
            f = h * p
            amp = sum(g * np.exp(-((f - c) / w) ** 2) for c, w, g in zip(fm, (120, 160, 240), (1, .7, .3)))
            x += np.sin(h * ph) * (amp + .02)
        n = band(r.standard_normal(len(t)), 500 * form, 3600 * form)
        if fx == 'whisper':
            x = n * (1 + np.exp(-((mix - .5) / .4) ** 2)) + .12 * x
        else:
            x = x + breath * n
        # Petite consonne d'attaque, une syllabe sur deux.
        if k % 2 == 0:
            m = min(len(x), int(.022 * SR))
            x[:m] += band(r.standard_normal(m), 1500, 6000) * np.linspace(1.4, 0, m)
        put(b, x * np.sin(np.pi * np.clip(t / l, 0, 1)) ** .55, at)
        at += 1 / rate
        k += 1
    t = tt(d)[: len(b)]
    if fx == 'metal':
        b = b + .35 * b * np.sin(2 * np.pi * 1180 * t)
    if fx == 'drive':
        b = np.tanh(3 * norm(b, 1))
    if fx == 'gurgle':
        b = b * (.55 + .45 * np.sin(2 * np.pi * 19 * t + 3 * np.sin(2 * np.pi * 3 * t)))
        for a in r.uniform(0, d - .15, 9):
            put(b, sweep(320, 900, .08, 1.5) * env(int(.08 * SR), .01, .03), a, .6 * np.abs(b).max())
    if fx == 'muffled':
        b = band(b, 120, 750)
    if fx == 'coo':
        b = b * (.7 + .3 * np.sin(2 * np.pi * 24 * t))
    if fx == 'creak':
        b = b * (.75 + .25 * np.sign(np.sin(2 * np.pi * 43 * t)))
    if fx == 'buzz':
        b = b + .1 * np.abs(b).max() * np.sign(np.sin(2 * np.pi * 50 * t)) * (np.abs(band(b, 1, 30)) > 0)
    save('babble_' + name, b, .7)


if __name__ == '__main__':
    os.makedirs(OUT, exist_ok=True)
    with ThreadPoolExecutor() as pool:
        jobs = [pool.submit(music), pool.submit(sfx)] + [pool.submit(babble, n) for n in SPEAKERS]
        for j in jobs:
            j.result()
    total = sum(os.path.getsize(os.path.join(OUT, f)) for f in os.listdir(OUT))
    print(len(os.listdir(OUT)), 'fichiers,', total // 1024, 'Ko')
