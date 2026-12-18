#!/usr/bin/env python3
"""Deterministic 1024 icon and synthesized audio for Hidden Ones: The Vermilion Tide."""
import math, os, random, wave
import numpy as np
from PIL import Image, ImageDraw, ImageFilter, ImageFont

ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
ASSETS = os.path.join(ROOT, "assets")
AUDIO = os.path.join(ASSETS, "audio")
FONT_BOLD = os.path.join(ASSETS, "fonts", "DejaVuSerif-Bold.ttf")
FONT_SERIF = os.path.join(ASSETS, "fonts", "DejaVuSerif.ttf")
os.makedirs(AUDIO, exist_ok=True)


def make_icon():
    S = 1024
    rng = random.Random(20261220)
    yy, xx = np.mgrid[0:S, 0:S]
    t = yy / float(S)
    arr = np.zeros((S, S, 3), dtype=np.float32)
    arr[:, :, 0] = 5 + 30 * t
    arr[:, :, 1] = 12 + 12 * t
    arr[:, :, 2] = 22 + 14 * t

    def glow(cx, cy, radius, color, strength):
        d = np.sqrt((xx - cx) ** 2 + (yy - cy) ** 2)
        a = np.clip(1.0 - d / radius, 0, 1) ** 2 * strength
        for i in range(3):
            arr[:, :, i] += (color[i] - arr[:, :, i]) * a

    # Oxblood and copper light bleeding out from the blood moon.
    glow(512, 360, 780, (92, 14, 20), 0.62)
    glow(512, 350, 430, (236, 58, 44), 0.56)
    glow(512, 330, 250, (255, 128, 70), 0.42)
    glow(140, 640, 420, (34, 12, 18), 0.4)
    glow(900, 600, 420, (16, 52, 58), 0.34)
    img = Image.fromarray(np.clip(arr, 0, 255).astype(np.uint8), "RGB").convert("RGBA")
    d = ImageDraw.Draw(img, "RGBA")
    cx, cy = 512, 356

    # Thin stars in the cold upper sky.
    for i in range(90):
        sx = (i * 197 + 31) % S
        sy = (i * 263 + 17) % 520
        if (sx - cx) ** 2 + (sy - cy) ** 2 < 280 ** 2:
            continue
        r = 1.0 + (i % 4) * 0.6
        a = 40 + (i % 5) * 22
        d.ellipse([sx - r, sy - r, sx + r, sy + r], fill=(206, 226, 232, a))

    # Halos and rays behind the blood moon.
    halo = Image.new("RGBA", (S, S), (0, 0, 0, 0))
    hd = ImageDraw.Draw(halo, "RGBA")
    for rr, aa in [(360, 26), (300, 44), (252, 62), (216, 70)]:
        hd.ellipse([cx - rr, cy - rr, cx + rr, cy + rr], fill=(255, 76, 46, aa))
    img.alpha_composite(halo.filter(ImageFilter.GaussianBlur(42)))
    d = ImageDraw.Draw(img, "RGBA")
    for k in range(40):
        ang = k * math.tau / 40.0 + 0.05
        r1, r2 = 250, (430 if k % 4 == 0 else 350)
        d.line([(cx + math.cos(ang) * r1, cy + math.sin(ang) * r1),
                (cx + math.cos(ang) * r2, cy + math.sin(ang) * r2)],
               fill=(255, 136, 84, 46 if k % 4 == 0 else 22), width=7 if k % 4 == 0 else 3)

    # The blood moon disc with layered maria and a bright rim.
    MR = 204
    for rr, col in [(MR + 14, (130, 26, 28, 255)), (MR + 6, (255, 160, 96, 255)), (MR, (228, 52, 44, 255)),
                    (MR - 10, (252, 96, 62, 255)), (MR - 22, (214, 40, 40, 255))]:
        d.ellipse([cx - rr, cy - rr, cx + rr, cy + rr], fill=col)
    # Maria blotches clipped inside the disc.
    moon = Image.new("RGBA", (S, S), (0, 0, 0, 0))
    md = ImageDraw.Draw(moon, "RGBA")
    for i in range(26):
        ang = rng.random() * math.tau
        rr = rng.random() ** 0.7 * (MR - 36)
        px, py = cx + math.cos(ang) * rr, cy + math.sin(ang) * rr
        rx = 16 + rng.random() * 46
        ry = 10 + rng.random() * 26
        md.ellipse([px - rx, py - ry, px + rx, py + ry], fill=(120, 18, 26, 96))
    for i in range(14):
        ang = rng.random() * math.tau
        rr = rng.random() ** 0.6 * (MR - 50)
        px, py = cx + math.cos(ang) * rr, cy + math.sin(ang) * rr
        r = 8 + rng.random() * 22
        md.ellipse([px - r, py - r * 0.8, px + r, py + r * 0.8], fill=(255, 152, 100, 80))
    mask = Image.new("L", (S, S), 0)
    ImageDraw.Draw(mask).ellipse([cx - MR + 12, cy - MR + 12, cx + MR - 12, cy + MR - 12], fill=255)
    img.paste(moon, (0, 0), Image.composite(moon.split()[3], Image.new("L", (S, S), 0), mask))
    d = ImageDraw.Draw(img, "RGBA")
    # Crescent shadow biting the lower-left edge.
    shadow = Image.new("RGBA", (S, S), (0, 0, 0, 0))
    sd = ImageDraw.Draw(shadow, "RGBA")
    sd.ellipse([cx - MR - 56, cy - MR + 26, cx + MR - 108, cy + MR + 6], fill=(30, 10, 16, 150))
    img.alpha_composite(shadow.filter(ImageFilter.GaussianBlur(18)))
    d = ImageDraw.Draw(img, "RGBA")
    d.ellipse([cx - MR, cy - MR, cx + MR, cy + MR], outline=(255, 214, 160, 225), width=5)

    # Storm cloud bands crossing the moon's lower rim.
    cloud = Image.new("RGBA", (S, S), (0, 0, 0, 0))
    cd0 = ImageDraw.Draw(cloud, "RGBA")
    for i in range(9):
        y = 470 + i * 30
        cd0.ellipse([-180 + (i % 3) * 130, y - 24, 660 + (i % 4) * 110, y + 26], fill=(18, 14, 24, 120))
        cd0.ellipse([360 - (i % 3) * 110, y - 8, 1220, y + 40], fill=(36, 24, 32, 96))
    img.alpha_composite(cloud.filter(ImageFilter.GaussianBlur(16)))
    d = ImageDraw.Draw(img, "RGBA")

    # The Ossory Colour Works silhouette on the horizon.
    HOR = 648
    d.rectangle([0, HOR, S, S], fill=(9, 12, 18, 255))
    # Sawtooth main sheds.
    for k in range(5):
        x0 = 250 + k * 108
        d.polygon([(x0, 628), (x0 + 108, 628), (x0 + 108, 590), (x0, 612)], fill=(7, 10, 16, 255))
    d.rectangle([244, 622, 800, HOR + 12], fill=(7, 10, 16, 255))
    # Tall brick chimney at left, second at right.
    d.polygon([(150, HOR + 6), (196, HOR + 6), (188, 238), (160, 238)], fill=(7, 10, 16, 255))
    d.rectangle([150, 232, 198, 252], fill=(9, 13, 20, 255))
    d.line([(196, HOR), (188, 240)], fill=(196, 60, 44, 110), width=4)
    d.polygon([(840, HOR + 6), (882, HOR + 6), (874, 316), (850, 316)], fill=(7, 10, 16, 255))
    d.rectangle([840, 310, 884, 328], fill=(9, 13, 20, 255))
    # Sluice gate arch between the chimneys under the works.
    d.rectangle([438, 596, 592, HOR + 12], fill=(14, 12, 16, 255))
    d.pieslice([438, 540, 592, 660], 180, 360, fill=(14, 12, 16, 255))
    for gx in range(448, 592, 24):
        d.line([(gx, 562), (gx, HOR + 8)], fill=(52, 34, 30, 220), width=5)
    d.arc([438, 540, 592, 660], 180, 360, fill=(226, 84, 52, 210), width=5)
    # Amber furnace windows along the shed.
    for wx in [282, 318, 354, 630, 666, 702, 738]:
        d.rectangle([wx, 636, wx + 16, 652], fill=(255, 178, 82, 225))
        d.ellipse([wx - 8, 628, wx + 24, 660], fill=(255, 140, 60, 22))

    # Vermilion tide pouring from the sluice into the foreground basin.
    tide = Image.new("RGBA", (S, S), (0, 0, 0, 0))
    td = ImageDraw.Draw(tide, "RGBA")
    td.polygon([(470, 650), (560, 650), (640, 760), (520, 860), (390, 760)], fill=(214, 42, 40, 150))
    td.ellipse([380, 700, 660, 850], fill=(248, 86, 54, 110))
    img.alpha_composite(tide.filter(ImageFilter.GaussianBlur(18)))
    d = ImageDraw.Draw(img, "RGBA")
    # River ripples below the works.
    for i in range(11):
        y = 672 + i * 9
        d.line([(40 + (i % 3) * 20, y), (990 - (i % 4) * 26, y + 2)], fill=(232, 82, 54, 34 + (i % 3) * 12), width=3)
    # White hot sluice stream.
    for wdt, col in [(30, (255, 78, 52, 90)), (16, (255, 148, 92, 200)), (6, (255, 228, 190, 245))]:
        d.line([(515, 566), (515, 660), (512, 720)], fill=col, width=wdt, joint="curve")

    # The great pigment basin: five colour ribbons spiralling into vermilion.
    BCX, BCY = 512, 742
    RX, RY = 250, 104
    # Brass and iron elliptical rim.
    for drx, dry, col in [(RX + 22, RY + 16, (28, 18, 16, 255)), (RX + 14, RY + 10, (214, 156, 78, 255)),
                          (RX + 4, RY + 4, (74, 46, 30, 255)), (RX - 8, RY - 6, (14, 12, 16, 255))]:
        d.ellipse([BCX - drx, BCY - dry, BCX + drx, BCY + dry], fill=col)
    d.ellipse([BCX - RX - 16, BCY - RY - 12, BCX + RX + 16, BCY + RY + 12], outline=(255, 214, 148, 220), width=3)
    # Dark dye pool inside.
    d.ellipse([BCX - RX + 6, BCY - RY + 2, BCX + RX - 6, BCY + RY - 2], fill=(40, 8, 14, 255))
    swirl_cols = [(248, 72, 54), (250, 176, 66), (42, 172, 150), (78, 104, 204), (240, 224, 186)]
    # Each ribbon is an elliptical spiral band; ribbon k starts at angle k*tau/5.
    pts_all = []
    for k in range(5):
        pts = []
        for st in range(70):
            u = st / 69.0
            ang = k * math.tau / 5.0 + u * 4.4
            rr = (1.0 - u * 0.86)
            px = BCX + math.cos(ang) * (RX - 22) * rr
            py = BCY + math.sin(ang) * (RY - 16) * rr
            pts.append((px, py))
        pts_all.append(pts)
        wdt = 30
        for ww, alpha in [(wdt + 10, 50), (wdt, 170), (wdt - 12, 235)]:
            d.line(pts, fill=swirl_cols[k] + (alpha,), width=ww, joint="curve")
        # bright centre line
        d.line(pts, fill=tuple(min(255, c + 70) for c in swirl_cols[k]) + (230,), width=4, joint="curve")
    # Core of vermilion where the five pigments vanish.
    for rr, col in [(74, (150, 22, 30, 180)), (52, (238, 54, 44, 235)), (30, (255, 126, 72, 255)), (14, (255, 232, 190, 255))]:
        d.ellipse([BCX - rr, BCY - rr * 0.46, BCX + rr, BCY + rr * 0.46], fill=col)
    core = Image.new("RGBA", (S, S), (0, 0, 0, 0))
    cdr = ImageDraw.Draw(core, "RGBA")
    cdr.ellipse([BCX - 120, BCY - 60, BCX + 120, BCY + 60], fill=(255, 92, 52, 96))
    img.alpha_composite(core.filter(ImageFilter.GaussianBlur(24)))
    d = ImageDraw.Draw(img, "RGBA")
    # Pigment droplets arcing upward from the basin.
    for i in range(30):
        ang = math.pi + 0.2 + (i / 29.0) * (math.pi - 0.4)
        rr = 1.0 + (i % 3) * 0.18
        px = BCX + math.cos(ang) * 310 * rr
        py = BCY + math.sin(ang) * 150 * rr - 12
        col = swirl_cols[i % 5]
        s = 3.0 + (i % 5) * 1.2
        d.ellipse([px - s * 2.4, py - s * 2.4, px + s * 2.4, py + s * 2.4], fill=col + (46,))
        d.ellipse([px - s, py - s, px + s, py + s], fill=tuple(min(255, c + 50) for c in col) + (235,))

    # Wordmark over the dark water.
    try:
        f_small = ImageFont.truetype(FONT_SERIF, 35)
        f_big = ImageFont.truetype(FONT_BOLD, 60)
        f_tiny = ImageFont.truetype(FONT_SERIF, 24)

        def center_text(text, font, y, fill, stroke=None):
            bb = d.textbbox((0, 0), text, font=font)
            d.text((512 - (bb[2] - bb[0]) / 2 - bb[0], y), text, font=font, fill=fill,
                   stroke_width=2 if stroke else 0, stroke_fill=stroke)

        center_text("HIDDEN ONES", f_small, 862, (255, 176, 122, 245))
        center_text("THE VERMILION TIDE", f_big, 898, (255, 240, 216, 255), (16, 8, 14, 230))
        d.line([(148, 974), (876, 974)], fill=(226, 92, 66, 225), width=4)
        d.line([(236, 980), (788, 980)], fill=(226, 92, 66, 110), width=2)
        center_text("THE RIVER REMEMBERS IN RED", f_tiny, 988, (250, 190, 146, 240))
    except Exception as e:
        print("wordmark skipped", e)

    # Vignette + unsharp finish.
    vig = Image.new("L", (S, S), 0)
    vd = ImageDraw.Draw(vig)
    vd.ellipse([-240, -240, S + 240, S + 240], fill=255)
    vig = vig.filter(ImageFilter.GaussianBlur(120))
    black = Image.new("RGBA", (S, S), (8, 4, 8, 255))
    img = Image.composite(img, black, vig)
    img = img.filter(ImageFilter.UnsharpMask(radius=2, percent=85, threshold=3))
    img.convert("RGB").save(os.path.join(ASSETS, "icon.png"))
    img.convert("RGB").resize((512, 512), Image.LANCZOS).save(os.path.join(ASSETS, "icon_512.png"))
    print("icon written")

# ----------------------------------------------------------------- audio synth
SR = 22050


def _write_wav(name, samples):
    samples = np.asarray(samples, dtype=np.float64)
    peak = np.max(np.abs(samples)) if samples.size else 1.0
    if peak > 0:
        samples = samples / peak * 0.82
    n = len(samples)
    fi = min(int(SR * 0.004), n // 4)
    fo = min(int(SR * 0.03), n // 3)
    if fi > 0:
        samples[:fi] *= np.linspace(0, 1, fi)
    if fo > 0:
        samples[-fo:] *= np.linspace(1, 0, fo)
    data = np.clip(samples * 32767.0, -32768, 32767).astype(np.int16)
    with wave.open(os.path.join(AUDIO, name), "wb") as w:
        w.setnchannels(1); w.setsampwidth(2); w.setframerate(SR); w.writeframes(data.tobytes())


def _t(dur):
    return np.arange(int(SR * dur)) / float(SR)


def _bell(freq, dur, amp=1.0, decay=3.0, partials=(1.0, 2.01, 3.02, 4.2)):
    t = _t(dur)
    y = np.zeros_like(t)
    for i, p in enumerate(partials):
        y += np.sin(2 * np.pi * freq * p * t) * (0.62 ** i) * np.exp(-t * decay * (0.65 + i * 0.42))
    return y * amp


def make_audio():
    rng = np.random.default_rng(20261220)
    # Seamless 12 s gale-over-headland ambient bed.
    dur = 12.0
    N = int(SR * dur)
    t = np.arange(N) / float(SR)
    y = np.zeros(N)
    y += 0.42 * np.sin(2 * np.pi * 49.0 * t) * (0.70 + 0.22 * np.sin(2 * np.pi * t * (2 / dur) + 0.4))
    y += 0.25 * np.sin(2 * np.pi * 73.5 * t + 0.8) * (0.64 + 0.26 * np.sin(2 * np.pi * t * (3 / dur) + 1.9))
    y += 0.12 * np.sin(2 * np.pi * 98.0 * t + 2.1) * (0.55 + 0.30 * np.sin(2 * np.pi * t * (5 / dur)))
    y += 0.08 * np.sin(2 * np.pi * 147.0 * t + 0.2) * (0.5 + 0.5 * np.sin(2 * np.pi * t * (4 / dur) + 1.2))
    for k in range(30):
        f = 0.5 * (k + 1) / dur * 3.0 + 0.2
        ph = rng.uniform(0, math.tau)
        env = 0.55 + 0.45 * np.sin(2 * np.pi * t * ((2 + k % 3) / dur) + rng.uniform(0, math.tau))
        y += 0.050 * np.sin(2 * np.pi * f * t + ph) * env / (1.0 + k * 0.06)
    y += 0.030 * np.sin(2 * np.pi * 392.0 * t + 0.3) * (0.45 + 0.35 * np.sin(2 * np.pi * t * (3 / dur) + 2.0))
    y += 0.025 * np.sin(2 * np.pi * 587.33 * t + 1.0) * (0.4 + 0.3 * np.sin(2 * np.pi * t * (2 / dur) + 0.5))
    _write_wav("storm_drone.wav", y * 0.55)

    # Mirror turn: brass clockwork tick + tiny glass ping.
    t = _t(0.24)
    y = np.sin(2 * np.pi * 520 * t) * np.exp(-t * 30) * 0.42
    y += np.sin(2 * np.pi * 1240 * t) * np.exp(-t * 46) * 0.30
    y += np.sin(2 * np.pi * 210 * t) * np.exp(-t * 24) * 0.36
    y += rng.normal(0, 1, len(t)) * np.exp(-t * 110) * 0.14
    _write_wav("set.wav", y)

    # Denied tap: muted wooden thud.
    t = _t(0.20)
    y = np.sin(2 * np.pi * (140 - 38 * t) * t) * np.exp(-t * 27) * 0.9
    y += rng.normal(0, 1, len(t)) * np.exp(-t * 75) * 0.14
    _write_wav("deny.wav", y)

    t = _t(0.08)
    y = np.sin(2 * np.pi * 920 * t) * np.exp(-t * 55) * 0.6 + rng.normal(0, 1, len(t)) * np.exp(-t * 180) * 0.12
    _write_wav("click.wav", y)

    # Print choice: warm paper-press chime arpeggio.
    y = np.zeros(int(SR * 0.66))
    for i, (f, at) in enumerate([(659.25, 0.0), (987.77, 0.07), (1318.5, 0.14)]):
        b = _bell(f, 0.56, 0.55 - i * 0.07, 6.2, (1.0, 2.0, 3.0, 4.08))
        st = int(SR * at)
        y[st:st + len(b)] += b[:len(y) - st]
    _write_wav("clear.wav", y)

    y = np.zeros(int(SR * 0.92))
    for i, (f, at) in enumerate([(783.99, 0.0), (987.77, 0.055), (1174.66, 0.11), (1567.98, 0.17)]):
        b = _bell(f, 0.80, 0.52 - i * 0.05, 5.0, (1.0, 2.0, 3.01, 4.12, 5.4))
        st = int(SR * at)
        y[st:st + len(b)] += b[:len(y) - st]
    _write_wav("combo.wav", y)

    t = _t(0.55)
    y = np.sin(2 * np.pi * 1174.66 * t) * np.exp(-t * 7) * 0.55
    y += np.sin(2 * np.pi * 1760 * t) * np.exp(-t * 10) * 0.30
    y += np.sin(2 * np.pi * 587.33 * t) * np.exp(-t * 8) * 0.22
    _write_wav("hint.wav", y)

    y = np.zeros(int(SR * 0.44))
    for i, (f, at) in enumerate([(622.25, 0.0), (415.3, 0.085)]):
        b = _bell(f, 0.36, 0.55, 9.0, (1.0, 2.0, 3.01))
        st = int(SR * at)
        y[st:st + len(b)] += b[:len(y) - st]
    _write_wav("undo.wav", y)

    y = np.zeros(int(SR * 1.75))
    for f, amp in [(196.0, 0.52), (392.0, 0.38), (587.33, 0.30), (659.25, 0.16), (987.77, 0.12)]:
        b = _bell(f, 1.70, amp, 2.3, (1.0, 2.0, 2.98, 4.05, 5.2))
        y[:len(b)] += b
    shim = np.sin(2 * np.pi * 1567.98 * _t(1.65)) * np.exp(-_t(1.65) * 5.6) * 0.13
    y[:len(shim)] += shim
    _write_wav("print.wav", y)

    y = np.zeros(int(SR * 1.65))
    t = _t(0.38)
    thud = np.sin(2 * np.pi * (88 - 30 * t) * t) * np.exp(-t * 14) * 0.85
    thud += rng.normal(0, 1, len(t)) * np.exp(-t * 38) * 0.20
    y[:len(thud)] += thud
    for f, amp in [(110.0, 0.50), (164.81, 0.32), (220.0, 0.24), (329.63, 0.12)]:
        b = _bell(f, 1.60, amp, 2.6, (1.0, 2.0, 3.0, 4.1))
        st = int(SR * 0.025)
        y[st:st + len(b)] += b[:len(y) - st]
    _write_wav("seal.wav", y)

    y = np.zeros(int(SR * 1.6))
    for i, (f, at) in enumerate([(392.0, 0.0), (523.25, 0.10), (659.25, 0.20), (1046.5, 0.32), (1318.5, 0.44)]):
        b = _bell(f, 1.12, 0.46 - i * 0.035, 3.1, (1.0, 2.0, 3.0, 4.05, 5.3))
        st = int(SR * at)
        y[st:st + len(b)] += b[:len(y) - st]
    _write_wav("chime.wav", y)
    print("audio written:", len(os.listdir(AUDIO)), "files")


if __name__ == "__main__":
    make_icon()
    make_audio()
