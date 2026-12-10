"""Original 'magic logo' sting for the BYEOL STUDIO intro (4.0 s), synced to logo_anim.py.
0.00 sparkle glissando -> 0.35 star bloom (bell chord) -> 0.70-1.10 one bell per letter (e, l, y, b)
-> 1.45 STUDIO soft shimmer -> 2.0-2.9 rising pad while the frame draws -> 3.0 final twinkle + full chord, tail."""
import numpy as np, wave

SR = 48000
DUR = 5.6
OFF = 1.0
N = int(SR * DUR)
rng = np.random.default_rng(7)


def note(f):  # midi -> Hz
    return 440.0 * 2 ** ((f - 69) / 12)


def env(n, a, d):  # attack, exponential decay (seconds)
    t = np.arange(n) / SR
    e = np.minimum(1, t / max(a, 1e-4)) * np.exp(-t / d)
    return e


def bell(freq, dur=2.5, amp=0.25, decay=0.9):
    n = int(SR * dur); t = np.arange(n) / SR
    partials = [(1, 1.0), (2.0, 0.5), (3.01, 0.28), (4.2, 0.18), (5.43, 0.10), (6.8, 0.06)]
    s = np.zeros(n)
    for r, a in partials:
        s += a * np.sin(2 * np.pi * freq * r * t) * np.exp(-t / (decay / (0.6 + r * 0.35)))
    return amp * s * np.minimum(1, t / 0.004)


def pad(freqs, dur, amp=0.12, attack=0.8, release=1.0):
    n = int(SR * dur); t = np.arange(n) / SR
    s = np.zeros(n)
    for f in freqs:
        for det in (-0.12, 0.0, 0.11):  # gentle chorus
            ff = f * 2 ** (det / 12)
            s += np.sin(2 * np.pi * ff * t) + 0.35 * np.sin(2 * np.pi * 2 * ff * t) + 0.12 * np.sin(2 * np.pi * 3 * ff * t)
    s /= (len(freqs) * 3)
    e = np.minimum(1, t / attack) * np.minimum(1, (dur - t) / release)
    return amp * s * np.clip(e, 0, 1)


def sparkle(t0, t1, f0, f1, count, amp=0.06):
    out = []
    for i in range(count):
        x = i / max(1, count - 1)
        tt = t0 + (t1 - t0) * x + rng.uniform(-0.01, 0.01)
        f = f0 * (f1 / f0) ** x * 2 ** (rng.uniform(-0.3, 0.3) / 12)
        out.append((tt, bell(f, 0.6, amp * rng.uniform(0.6, 1.0), 0.25)))
    return out


def place(buf, t, sig):
    i = int(t * SR); j = min(len(buf), i + len(sig))
    if i < len(buf): buf[i:j] += sig[: j - i]


def reverb(x, secs=2.2, mix=0.32):
    n = int(SR * secs); t = np.arange(n) / SR
    ir = rng.standard_normal(n) * np.exp(-t / (secs / 5.5))
    ir[: int(0.012 * SR)] = 0  # predelay
    ir /= np.sqrt((ir ** 2).sum())
    from numpy.fft import rfft, irfft
    L = len(x) + n
    wet = irfft(rfft(x, L) * rfft(ir, L), L)[: len(x)]
    return (1 - mix) * x + mix * wet * 0.9


def build():
    L = np.zeros(N); R = np.zeros(N)
    def both(t, s, pan=0.0, raw=False):
        t = t if raw else t + OFF
        place(L, t, s * (1 - max(0, pan))); place(R, t, s * (1 + min(0, pan)))
    # ---- milky-way shower 0.0-1.2 s: soft airy swell + many tiny chimes, denser toward the star birth
    n = int(SR * 1.6); tt = np.arange(n) / SR
    noise = rng.standard_normal(n)
    from numpy.fft import rfft, irfft
    F = rfft(noise); fr = np.fft.rfftfreq(n, 1 / SR)
    F *= np.exp(-((fr - 6500) / 3000) ** 2)          # airy high band
    air = irfft(F, n); air /= np.abs(air).max()
    air *= np.sin(np.pi * np.clip(tt / 1.5, 0, 1)) ** 2 * 0.05
    both(0.0, air, -0.2, raw=True); both(0.02, air[::-1] * 0.0 + air, 0.3, raw=True)
    scale = [86, 88, 90, 93, 95, 98, 100, 102, 105]   # D major pentatonic-ish, high
    for i in range(70):
        x = (i / 69) ** 0.7
        t0 = 1.15 * x + rng.uniform(-0.03, 0.03)
        m = scale[min(len(scale) - 1, int(rng.random() * len(scale)))]
        both(max(0, t0), bell(note(m), 0.5, 0.018 + 0.03 * x, 0.18), rng.uniform(-0.9, 0.9), raw=True)
    # key: D major (D5 = 74)
    # 0.00-0.30 rising sparkle glissando
    for tt, s in sparkle(0.0, 0.30, note(86), note(98), 9, 0.05):
        both(tt, s, rng.uniform(-0.6, 0.6))
    # 0.35 star bloom: bell chord D-F#-A-D + low shimmer
    for m, a in ((74, 0.22), (78, 0.16), (81, 0.16), (86, 0.12)):
        both(0.35, bell(note(m), 3.0, a, 1.3))
    both(0.30, pad([note(50), note(57)], 1.6, 0.10, 0.25, 1.2))
    # letters rise: e(0.70) l(0.80) y(0.88) b(1.00) -> A5 B5 D6 F#6
    for tt, m, pan in ((0.70, 81, -0.2), (0.80, 83, 0.3), (0.88, 86, -0.35), (1.00, 90, 0.4)):
        both(tt, bell(note(m), 2.0, 0.13, 0.8), pan)
    # STUDIO shimmer, letter by letter, very soft (1.45 + 0.07*j)
    for j in range(6):
        both(1.45 + j * 0.07, bell(note(98 + (j % 3) * 2), 0.7, 0.035, 0.3), -0.5 + j * 0.2)
    # 2.0-3.0 rising warm pad (frame drawing): D -> G -> A swell
    both(1.9, pad([note(62), note(66), note(69)], 1.3, 0.09, 0.9, 0.5))
    both(2.5, pad([note(67), note(71), note(74)], 0.8, 0.08, 0.4, 0.4))
    # sparkle run into the final twinkle
    for tt, s in sparkle(2.55, 2.98, note(90), note(105), 10, 0.04):
        both(tt, s, rng.uniform(-0.7, 0.7))
    # 3.0 final twinkle: high chime + full D-major bloom
    both(3.0, bell(note(98), 1.5, 0.10, 0.6))
    for m, a in ((62, 0.10), (69, 0.10), (74, 0.16), (78, 0.13), (81, 0.12), (86, 0.10), (93, 0.07)):
        both(3.02, bell(note(m), 2.2, a, 1.4))
    both(3.0, pad([note(50), note(57), note(62), note(66)], 1.6, 0.13, 0.15, 1.1))
    L, R = reverb(L), reverb(R)
    st = np.stack([L, R], 1)
    st /= np.abs(st).max() / 0.89  # -1 dBFS peak
    fade = np.minimum(1, (N - np.arange(N)) / (0.25 * SR))[:, None]
    return st * fade


if __name__ == "__main__":
    st = build()
    pcm = (st * 32767).astype("<i2")
    with wave.open("/home/claude/anim/logo_sting.wav", "wb") as w:
        w.setnchannels(2); w.setsampwidth(2); w.setframerate(SR); w.writeframes(pcm.tobytes())
    print("ok", st.shape)
