#!/usr/bin/env python3
# -*- coding: utf-8 -*-
"""Générateur complet d'identité visuelle, fonds d'écran et thème GRUB2 pour GulOS.

100 % original pour GulOS.
Génère :
  - Détourage chroma-key de la silhouette unifiée 3/4 sur les 6 éditions
  - Recoloration franche adaptée à chaque édition
  - Fonds d'écran signature GulOS (strates facettées 3D mates + courbes topographiques
    boréales + faisceaux diagonaux de lumière rasante) dans les 6 palettes franches
  - Assets GRUB2 9-slice, icônes SVG -> PNG par édition, polices PFF2 (.pf2)
  - Planches d'aperçu visuel
"""
from __future__ import annotations

import argparse
import base64
import collections
import io
import os
import shutil
import struct
import subprocess
from pathlib import Path

import numpy as np
from PIL import Image, ImageDraw, ImageFilter, ImageFont, ImageOps

ROOT = Path(__file__).resolve().parents[2]
BRANDING = ROOT / "branding"
RAW_DIR = BRANDING / "raw"
FONTS_DIR = BRANDING / "fonts"
LOGOS_DIR = BRANDING / "logos"
EDITIONS_DIR = BRANDING / "editions"
GRUB_DIR = BRANDING / "grub"
GRUB_THEME_DIR = GRUB_DIR / "theme"
GRUB_ICONS_SRC = GRUB_DIR / "icons-src"
GRUB_ICONS_DIR = GRUB_THEME_DIR / "icons"
GRUB_FONTS_DIR = GRUB_THEME_DIR
PREVIEWS_DIR = BRANDING / "previews"


def hex_rgb(h: str) -> tuple[int, int, int]:
    h = h.lstrip("#")
    return (int(h[0:2], 16), int(h[2:4], 16), int(h[4:6], 16))


EDITIONS = {
    "base": {
        "name": "GulOS",
        "raw": "den.jpg",
        "key": "green",
        "accent": "#F59E0B",
        "accent_bar": "#B87206",
        "neutre": "#1E3A5F",
        "dossiers": "orange",
        "tagline": "",
        "bg_base": "#070E1A",
        "bg_mid": "#102038",
        "bg_high": "#1B355C",
        "rim_tint": "#FDE68A",
        "glow_tint": "#F59E0B",
        "glow_strength": 0.24,
        "grain": 1.05,
        "recolor": None,
    },
    "den": {
        "name": "GulOS Den",
        "raw": "den.jpg",
        "key": "green",
        "accent": "#F59E0B",
        "accent_bar": "#B87206",
        "neutre": "#1E3A5F",
        "dossiers": "orange",
        "tagline": "Den",
        "bg_base": "#070E1A",
        "bg_mid": "#102038",
        "bg_high": "#1B355C",
        "rim_tint": "#FDE68A",
        "glow_tint": "#F59E0B",
        "glow_strength": 0.24,
        "grain": 1.05,
        "recolor": None,
    },
    "frenzy": {
        "name": "GulOS Frenzy",
        "raw": "frenzy.jpg",
        "key": "green",
        "accent": "#FF5A00",
        "accent_bar": "#C94100",
        "neutre": "#3A1628",
        "dossiers": "deeporange",
        "tagline": "Frenzy",
        "bg_base": "#10060B",
        "bg_mid": "#1D0B14",
        "bg_high": "#311322",
        "rim_tint": "#FFB88A",
        "glow_tint": "#FF5A00",
        "glow_strength": 0.28,
        "grain": 1.05,
        "recolor": None,
    },
    "hunter": {
        "name": "GulOS Hunter",
        "raw": "hunter.jpg",
        "key": "green",
        "accent": "#00E5FF",
        "accent_bar": "#008FA3",
        "neutre": "#0E3B75",
        "dossiers": "cyan",
        "tagline": "Hunter",
        "bg_base": "#040C18",
        "bg_mid": "#0A1B33",
        "bg_high": "#123059",
        "rim_tint": "#8CEBFF",
        "glow_tint": "#00E5FF",
        "glow_strength": 0.25,
        "grain": 1.05,
        "recolor": None,
    },
    "ghost": {
        "name": "GulOS Ghost",
        "raw": "ghost.jpg",
        "key": "green",
        "accent": "#8B5CF6",
        "accent_bar": "#6333CC",
        "neutre": "#2E1065",
        "dossiers": "violet",
        "tagline": "Ghost",
        "bg_base": "#090514",
        "bg_mid": "#150C2B",
        "bg_high": "#26164D",
        "rim_tint": "#D4C6FF",
        "glow_tint": "#D946EF",
        "glow_strength": 0.24,
        "grain": 1.10,
        "recolor": None,
    },
    "kit": {
        "name": "GulOS Kit",
        "raw": "kit.jpg",
        "key": "magenta",
        "accent": "#10B981",
        "accent_bar": "#0B825B",
        "neutre": "#064E3B",
        "dossiers": "teal",
        "tagline": "Kit",
        "bg_base": "#04100C",
        "bg_mid": "#0A211A",
        "bg_high": "#12382C",
        "rim_tint": "#A7F3D0",
        "glow_tint": "#2DD4BF",
        "glow_strength": 0.23,
        "grain": 0.90,
        "recolor": None,
    },
    "master": {
        "name": "GulOS Master",
        "raw": "master_edition.jpg",
        "key": "green",
        "accent": "#FACC15",
        "accent_bar": "#B58E09",
        "neutre": "#1E1B4B",
        "dossiers": "yellow",
        "tagline": "Master",
        "bg_base": "#070917",
        "bg_mid": "#111530",
        "bg_high": "#1E244F",
        "rim_tint": "#F1F5F9",
        "glow_tint": "#FACC15",
        "glow_strength": 0.24,
        "grain": 1.05,
        "recolor": None,
    },
    "burrow": {
        "name": "GulOS Burrow",
        "raw": "burrow.jpg",
        "key": "green",
        "accent": "#D96B43",
        "accent_bar": "#A84E2C",
        "neutre": "#1C242E",
        "dossiers": "deeporange",
        "tagline": "Burrow",
        "bg_base": "#0B0F14",
        "bg_mid": "#161E28",
        "bg_high": "#2B3644",
        "rim_tint": "#F2C4AD",
        "glow_tint": "#D96B43",
        "glow_strength": 0.24,
        "grain": 1.05,
        "recolor": None,
    },
}


# ---------------------------------------------------------------------------
# 1. Détourage chroma-key chirurgical
# ---------------------------------------------------------------------------
def cutout_chromakey(src_path: Path, key_mode: str = "cobalt") -> Image.Image:
    """Détoure proprement un fond chroma-key (cobalt, green, magenta) et normalise en 1024x1024."""
    img = Image.open(src_path).convert("RGB")
    arr = np.asarray(img, dtype=np.float32)
    h, w, _ = arr.shape
    r, g, b = arr[:, :, 0], arr[:, :, 1], arr[:, :, 2]

    if key_mode == "cobalt":
        excess = b - np.maximum(r, g)
        bg_candidate = (r < 55.0) & (g < 120.0) & (b > 170.0) & (excess > 70.0)
    elif key_mode == "green":
        excess = g - np.maximum(r, b)
        bg_candidate = (g > 155.0) & (r < 120.0) & (b < 120.0) & (excess > 65.0)
    elif key_mode == "magenta":
        excess = np.minimum(r, b) - g
        bg_candidate = (r > 155.0) & (b > 155.0) & (g < 120.0) & (excess > 65.0)
    else:
        raise ValueError(f"Mode chroma-key non supporté : {key_mode}")

    visited = np.zeros((h, w), dtype=bool)
    q: collections.deque[tuple[int, int]] = collections.deque()
    for x in range(w):
        if bg_candidate[0, x]:
            visited[0, x] = True
            q.append((0, x))
        if bg_candidate[h - 1, x]:
            visited[h - 1, x] = True
            q.append((h - 1, x))
    for y in range(1, h - 1):
        if bg_candidate[y, 0]:
            visited[y, 0] = True
            q.append((y, 0))
        if bg_candidate[y, w - 1]:
            visited[y, w - 1] = True
            q.append((y, w - 1))

    while q:
        cy, cx = q.popleft()
        for ny, nx in ((cy - 1, cx), (cy + 1, cx), (cy, cx - 1), (cy, cx + 1)):
            if 0 <= ny < h and 0 <= nx < w and not visited[ny, nx] and bg_candidate[ny, nx]:
                visited[ny, nx] = True
                q.append((ny, nx))

    # Pour green / magenta, retirer aussi les poches internes fermées de fond pur (ex. entre les pattes)
    if key_mode in ("green", "magenta"):
        rem = bg_candidate & ~visited
        seen = np.zeros((h, w), dtype=bool)
        ys_r, xs_r = np.where(rem)
        for sy, sx in zip(ys_r, xs_r):
            if seen[sy, sx]:
                continue
            comp: list[tuple[int, int]] = []
            qq: collections.deque[tuple[int, int]] = collections.deque([(int(sy), int(sx))])
            seen[sy, sx] = True
            exc_sum = 0.0
            while qq:
                cy, cx = qq.popleft()
                comp.append((cy, cx))
                exc_sum += float(excess[cy, cx])
                for ny, nx in ((cy - 1, cx), (cy + 1, cx), (cy, cx - 1), (cy, cx + 1)):
                    if 0 <= ny < h and 0 <= nx < w and not seen[ny, nx] and rem[ny, nx]:
                        seen[ny, nx] = True
                        qq.append((ny, nx))
            if len(comp) >= 12 and (exc_sum / len(comp)) > 85.0:
                for cy, cx in comp:
                    visited[cy, cx] = True

    alpha = np.where(visited, 0.0, 255.0).astype(np.float32)

    bg_img = Image.fromarray((visited * 255).astype(np.uint8))
    dilated_1 = np.asarray(bg_img.filter(ImageFilter.MaxFilter(3))) > 0
    dilated_2 = np.asarray(bg_img.filter(ImageFilter.MaxFilter(5))) > 0
    edge_band = dilated_2 & ~visited

    r_clean, g_clean, b_clean = r.copy(), g.copy(), b.copy()
    if key_mode == "cobalt":
        t = np.clip((excess - 16.0) / 56.0, 0.0, 1.0)
        edge_hit = edge_band & (r < 65.0) & (excess > 24.0)
        alpha = np.where(edge_hit, (1.0 - t) * 255.0, alpha)
        alpha = np.where(dilated_1 & ~visited & (r < 60.0) & (excess > 35.0), alpha * 0.35, alpha)

        cap_b = np.maximum(r, g) + 6.0
        despill = edge_band & (r < 65.0) & (excess > 35.0)
        spill = np.maximum(0.0, b - cap_b)
        b_clean = np.where(despill, np.minimum(b, cap_b), b)
        r_clean = np.where(despill, np.clip(r - spill * 0.12, 0.0, 255.0), r)
        g_clean = np.where(despill, np.clip(g - spill * 0.18, 0.0, 255.0), g)
    elif key_mode == "green":
        t = np.clip((excess - 14.0) / 52.0, 0.0, 1.0)
        edge_hit = edge_band & (excess > 18.0)
        alpha = np.where(edge_hit, (1.0 - t) * 255.0, alpha)
        alpha = np.where(dilated_1 & ~visited & (excess > 28.0), alpha * 0.30, alpha)

        cap_g = np.maximum(r, b) + 4.0
        despill = edge_band & (excess > 22.0)
        g_clean = np.where(despill, np.minimum(g, cap_g), g)
    else:  # magenta
        t = np.clip((excess - 14.0) / 52.0, 0.0, 1.0)
        edge_hit = edge_band & (excess > 18.0)
        alpha = np.where(edge_hit, (1.0 - t) * 255.0, alpha)
        alpha = np.where(dilated_1 & ~visited & (excess > 28.0), alpha * 0.30, alpha)

        cap_rb = g + 6.0
        despill = edge_band & (excess > 22.0)
        r_clean = np.where(despill, np.minimum(r, cap_rb), r)
        b_clean = np.where(despill, np.minimum(b, cap_rb), b)

    rgba = np.stack([r_clean, g_clean, b_clean, alpha], axis=-1)
    out = Image.fromarray(np.clip(np.round(rgba), 0, 255).astype(np.uint8), "RGBA")

    mask = out.getchannel("A").point(lambda p: 255 if p > 16 else 0)
    bbox = mask.getbbox()
    if not bbox:
        raise RuntimeError(f"Détourage vide pour {src_path}")
    cropped = out.crop(bbox)
    cw, ch = cropped.size
    canvas_size = 1024
    # Normalisation stricte sur les pixels visibles réels (alpha > 128) pour égaliser les 7 logos
    opaque_px = int((np.asarray(cropped)[:, :, 3] > 128).sum())
    target_opaque = 238_000.0
    scale_area = (target_opaque / max(1, opaque_px)) ** 0.5
    max_w = canvas_size * 0.96
    max_h = canvas_size * 0.80
    scale = min(scale_area, max_w / cw, max_h / ch)
    nw, nh = max(1, round(cw * scale)), max(1, round(ch * scale))
    resized = cropped.resize((nw, nh), Image.Resampling.LANCZOS)

    canvas = Image.new("RGBA", (canvas_size, canvas_size), (0, 0, 0, 0))
    canvas.paste(resized, ((canvas_size - nw) // 2, (canvas_size - nh) // 2), resized)
    return canvas


# ---------------------------------------------------------------------------
# 2. Recoloration franche du pelage (même forme exacte 3/4)
# ---------------------------------------------------------------------------
def recolor_fur(img: Image.Image, rc: dict) -> Image.Image:
    """Remappe le pelage neutre/gris vers une palette chromatique franche à 3 paliers."""
    arr = np.asarray(img, dtype=np.float32)
    rgb = arr[:, :, :3] / 255.0
    a = arr[:, :, 3]

    cmax = rgb.max(axis=2)
    cmin = rgb.min(axis=2)
    sat = np.divide(cmax - cmin, cmax, out=np.zeros_like(cmax), where=cmax > 1e-4)
    lum = 0.2126 * rgb[:, :, 0] + 0.7152 * rgb[:, :, 1] + 0.0722 * rgb[:, :, 2]

    fur_w = np.clip((0.26 - sat) / 0.14, 0.0, 1.0)
    lum_low = np.clip((lum - 0.04) / 0.06, 0.0, 1.0)
    lum_high = np.clip((0.80 - lum) / 0.10, 0.0, 1.0)
    w_fur = fur_w * lum_low * lum_high * (a > 0)

    c_sh = np.array(hex_rgb(rc["shadow"]), dtype=np.float32) / 255.0
    c_mid = np.array(hex_rgb(rc["mid"]), dtype=np.float32) / 255.0
    c_hi = np.array(hex_rgb(rc["high"]), dtype=np.float32) / 255.0

    u = np.clip((lum - 0.07) / 0.40, 0.0, 1.0)
    t1 = np.clip(u * 2.0, 0.0, 1.0)[:, :, None]
    t2 = np.clip((u - 0.5) * 2.0, 0.0, 1.0)[:, :, None]
    mapped_low = c_sh[None, None, :] * (1.0 - t1) + c_mid[None, None, :] * t1
    mapped_hi = c_mid[None, None, :] * (1.0 - t2) + c_hi[None, None, :] * t2
    mapped = np.where((u < 0.5)[:, :, None], mapped_low, mapped_hi)

    rgb_out = rgb * (1.0 - w_fur[:, :, None]) + mapped * w_fur[:, :, None]

    c_wh = np.array(hex_rgb(rc["white"]), dtype=np.float32) / 255.0
    w_white = fur_w * np.clip((lum - 0.78) / 0.10, 0.0, 1.0) * (a > 0)
    rgb_out = rgb_out * (1.0 - w_white[:, :, None] * 0.75) + (c_wh[None, None, :] * np.clip(lum, 0.85, 1.0)[:, :, None]) * (w_white[:, :, None] * 0.75)

    if rc.get("accent_boost"):
        c_acc = np.array(hex_rgb(rc["accent_boost"]), dtype=np.float32) / 255.0
        w_acc = np.clip((sat - 0.42) / 0.25, 0.0, 1.0) * (a > 0) * 0.55
        rgb_out = rgb_out * (1.0 - w_acc[:, :, None]) + (c_acc[None, None, :] * np.clip(cmax * 1.08, 0.35, 1.0)[:, :, None]) * w_acc[:, :, None]

    out = np.dstack([np.clip(rgb_out * 255.0, 0.0, 255.0), a]).astype(np.uint8)
    return Image.fromarray(out, "RGBA")


def make_svg_wrapper(png_img: Image.Image, width: int, height: int) -> str:
    buf = io.BytesIO()
    png_img.save(buf, format="PNG", optimize=True)
    b64 = base64.b64encode(buf.getvalue()).decode("ascii")
    return (
        f'<svg xmlns="http://www.w3.org/2000/svg" '
        f'xmlns:xlink="http://www.w3.org/1999/xlink" '
        f'viewBox="0 0 {width} {height}" width="{width}" height="{height}">\n'
        f'  <image width="{width}" height="{height}" '
        f'xlink:href="data:image/png;base64,{b64}"/>\n'
        f'</svg>\n'
    )


# ---------------------------------------------------------------------------
# 3. Générateur signature GulOS : strates facettées 3D + topographie boréale
# ---------------------------------------------------------------------------
def build_gulos_field(width: int, height: int, cfg: dict,
                      accent_x: float, accent_y: float, center_dim: float = 0.0) -> Image.Image:
    """Fond signature GulOS (sans hexagones) :
    1) Profondeur atmosphérique & spotlight focal
    2) Courbes de niveau topographiques boréales fines
    3) Strates & crêtes facettées 3D mates (écho direct aux facettes du carcajou)
    4) 3 faisceaux diagonaux de lumière rasante (clin d'œil discret aux griffes)
    5) Voile central optionnel (GRUB) + micro-grain anti-banding
    """
    ys = np.arange(height, dtype=np.float32)[:, None]
    xs = np.arange(width, dtype=np.float32)[None, :]
    xn = xs / float(width)
    yn = ys / float(height)

    c_base = np.array(hex_rgb(cfg["bg_base"]), dtype=np.float32)
    c_mid = np.array(hex_rgb(cfg["bg_mid"]), dtype=np.float32)
    c_high = np.array(hex_rgb(cfg["bg_high"]), dtype=np.float32)
    c_rim = np.array(hex_rgb(cfg["rim_tint"]), dtype=np.float32)
    c_glow = np.array(hex_rgb(cfg["glow_tint"]), dtype=np.float32)
    c_acc = np.array(hex_rgb(cfg["accent"]), dtype=np.float32)

    # Couche 1 : atmosphère directionnelle + spotlight + vignettage doux
    dist_hero = np.sqrt(((xn - accent_x) * 1.12) ** 2 + ((yn - accent_y) * 0.96) ** 2)
    hero_spot = np.exp(-(dist_hero ** 2) / 0.30)
    vignette = np.clip(1.0 - 0.52 * (((xn - 0.52) * 1.18) ** 2 + ((yn - 0.48) * 1.12) ** 2), 0.34, 1.0)
    grad_diag = np.clip(0.32 * xn + 0.20 * (1.0 - yn) + 0.52 * hero_spot, 0.0, 1.0)
    bg = (c_base[None, None, :] * (1.0 - grad_diag[:, :, None]) + c_mid[None, None, :] * grad_diag[:, :, None])
    bg *= (0.76 + 0.24 * vignette[:, :, None])

    # Couche 2 : relief topographique boréal + courbes de niveau fines anticrénelées
    elev = (
        0.58 * np.exp(-(((xn - 0.72) / 0.26) ** 2 + ((yn - 0.42) / 0.34) ** 2))
        + 0.42 * np.exp(-(((xn - 0.26) / 0.30) ** 2 + ((yn - 0.72) / 0.32) ** 2))
        + 0.30 * np.exp(-(((xn - 0.92) / 0.22) ** 2 + ((yn - 0.85) / 0.28) ** 2))
        + 0.24 * np.exp(-(((xn - 0.14) / 0.24) ** 2 + ((yn - 0.20) / 0.26) ** 2))
        + 0.09 * np.sin(xn * 7.5 + yn * 4.2)
        + 0.06 * np.cos(xn * 4.0 - yn * 8.5)
    )
    levels = 13.0
    phase = elev * levels
    gy, gx = np.gradient(phase)
    grad_mag = np.maximum(np.hypot(gx, gy), 1e-4)
    # Distance exacte en pixels à la ligne de niveau la plus proche
    frac = np.abs(phase - np.round(phase))
    dist_px = frac / grad_mag
    stroke_w = max(0.85, 1.15 * (width / 1920.0))
    contour_alpha = np.clip(1.0 - (dist_px - stroke_w * 0.45) / stroke_w, 0.0, 1.0)
    # Accentuation subtile autour du point focal, plus discrète à gauche
    contour_vis = (0.045 + 0.095 * hero_spot) * vignette
    contour_col = c_rim[None, None, :] * 0.65 + c_glow[None, None, :] * 0.35
    bg = bg * (1.0 - (contour_alpha * contour_vis)[:, :, None]) + contour_col * (contour_alpha * contour_vis)[:, :, None]

    # Couche 3 : 5 strates & crêtes facettées 3D mates (géométrie anguleuse GulOS)
    canvas = Image.fromarray(np.clip(bg, 0.0, 255.0).astype(np.uint8), "RGB").convert("RGBA")

    # Coordonnées normalisées de plans polygonaux architecturaux
    facets = [
        {
            "pts": [(0.00, 0.62), (0.18, 0.46), (0.37, 0.68), (0.58, 0.63), (0.76, 0.84), (1.00, 0.72), (1.00, 1.00), (0.00, 1.00)],
            "edge": [(0.00, 0.62), (0.18, 0.46), (0.37, 0.68), (0.58, 0.63), (0.76, 0.84), (1.00, 0.72)],
            "fill": (0.75 * c_mid + 0.25 * c_high),
            "alpha": 165,
            "rim_alpha": 82,
        },
        {
            "pts": [(0.52, 0.00), (1.00, 0.00), (1.00, 0.56), (0.86, 0.36), (0.68, 0.28), (0.59, 0.11)],
            "edge": [(0.52, 0.00), (0.59, 0.11), (0.68, 0.28), (0.86, 0.36), (1.00, 0.56)],
            "fill": (0.55 * c_mid + 0.45 * c_high),
            "alpha": 150,
            "rim_alpha": 95,
        },
        {
            "pts": [(0.00, 0.76), (0.24, 0.64), (0.45, 0.84), (0.69, 0.80), (0.88, 1.00), (0.00, 1.00)],
            "edge": [(0.00, 0.76), (0.24, 0.64), (0.45, 0.84), (0.69, 0.80), (0.88, 1.00)],
            "fill": (0.45 * c_base + 0.55 * c_mid),
            "alpha": 205,
            "rim_alpha": 110,
        },
        {
            "pts": [(0.00, 0.00), (0.36, 0.00), (0.21, 0.17), (0.09, 0.24), (0.00, 0.38)],
            "edge": [(0.36, 0.00), (0.21, 0.17), (0.09, 0.24), (0.00, 0.38)],
            "fill": (0.60 * c_base + 0.40 * c_mid),
            "alpha": 175,
            "rim_alpha": 70,
        },
        {
            "pts": [(0.00, 0.89), (0.19, 0.79), (0.39, 0.94), (0.62, 0.91), (0.78, 1.00), (0.00, 1.00)],
            "edge": [(0.00, 0.89), (0.19, 0.79), (0.39, 0.94), (0.62, 0.91), (0.78, 1.00)],
            "fill": (0.85 * c_base + 0.15 * c_mid),
            "alpha": 225,
            "rim_alpha": 125,
        },
    ]

    def px_pts(norm_list: list[tuple[float, float]]) -> list[tuple[float, float]]:
        return [(p[0] * width, p[1] * height) for p in norm_list]

    blur_r = max(6.0, 16.0 * (width / 1920.0))
    line_w = max(1, round(2.0 * (width / 1920.0)))

    for idx, f in enumerate(facets):
        # Ombre portée douce derrière la crête pour créer le relief 3D architectural
        sh_layer = Image.new("RGBA", (width, height), (0, 0, 0, 0))
        sd = ImageDraw.Draw(sh_layer)
        sh_pts = [(x, y - 4.0 * (height / 1080.0)) for (x, y) in px_pts(f["pts"])]
        sd.polygon(sh_pts, fill=(2, 4, 8, 125))
        sh_layer = sh_layer.filter(ImageFilter.GaussianBlur(blur_r))
        canvas.alpha_composite(sh_layer)

        # Facette mate + filet lumineux biseauté
        flayer = Image.new("RGBA", (width, height), (0, 0, 0, 0))
        fd = ImageDraw.Draw(flayer)
        fill_col = tuple(int(np.clip(v, 0, 255)) for v in f["fill"]) + (f["alpha"],)
        fd.polygon(px_pts(f["pts"]), fill=fill_col)

        # Arête biseautée : mélange rim_tint et accent sur les crêtes principales
        rim_c = c_rim * 0.65 + c_acc * 0.35 if idx in (1, 2, 4) else c_rim * 0.85 + c_mid * 0.15
        rim_col = tuple(int(np.clip(v, 0, 255)) for v in rim_c) + (int(f["rim_alpha"] * (0.75 + 1.1 * float(cfg["glow_strength"]))),)
        fd.line(px_pts(f["edge"]), fill=rim_col, width=line_w, joint="curve")
        canvas.alpha_composite(flayer)

    # Couche 4 : 3 faisceaux diagonaux de lumière rasante (signature Carcajou discrète)
    beam_layer = Image.new("RGBA", (width, height), (0, 0, 0, 0))
    bd = ImageDraw.Draw(beam_layer)
    slash_specs = [
        (0.56, 0.00, 0.12, 1.00, 3.0, 28),
        (0.61, 0.00, 0.17, 1.00, 5.5, 42),
        (0.67, 0.00, 0.23, 1.00, 2.5, 24),
    ]
    for x0, y0, x1, y1, bw, op in slash_specs:
        col_slash = tuple(int(v) for v in (c_glow * 0.65 + c_rim * 0.35)) + (op,)
        bd.line([(x0 * width, y0 * height), (x1 * width, y1 * height)],
                fill=col_slash, width=max(1, round(bw * (width / 1920.0))))
    beam_layer = beam_layer.filter(ImageFilter.GaussianBlur(max(1.0, 2.2 * (width / 1920.0))))
    canvas.alpha_composite(beam_layer)

    img_arr = np.asarray(canvas.convert("RGB"), dtype=np.float32)

    # Couche 5 : assombrissement doux au centre pour le fond GRUB + micro-grain filmique
    if center_dim > 0.0:
        d_menu = np.sqrt(((xn - 0.50) / 0.38) ** 2 + ((yn - 0.57) / 0.36) ** 2)
        dim_mask = np.clip(1.0 - d_menu ** 2, 0.0, 1.0) * center_dim
        img_arr = img_arr * (1.0 - dim_mask[:, :, None]) + (c_base * 0.62)[None, None, :] * dim_mask[:, :, None]

    rng = np.random.default_rng(20261218)
    noise = rng.normal(0.0, cfg["grain"], size=(height, width, 1)).astype(np.float32)
    img_arr = np.clip(img_arr + noise, 0.0, 255.0).astype(np.uint8)
    return Image.fromarray(img_arr, "RGB")


def load_edition_backdrop(edition: str, width: int, height: int, cfg: dict,
                          center_dim: float = 0.0, hero_dim: bool = False) -> Image.Image:
    """Charge le fond d'édition 'Lames d'Obsidienne & Aurore Boréale' (ou fallback procédural)."""
    bg_key = "den" if edition == "base" else edition
    raw_path = RAW_DIR / f"bg-{bg_key}.jpg"
    if not raw_path.exists():
        raw_path = RAW_DIR / f"bg-{bg_key}.png"
    if not raw_path.exists():
        return build_gulos_field(width, height, cfg=cfg, accent_x=0.69 if not center_dim else 0.50,
                                 accent_y=0.44 if not center_dim else 0.18, center_dim=center_dim)

    raw_img = Image.open(raw_path).convert("RGB")
    fitted = ImageOps.fit(raw_img, (width, height), method=Image.Resampling.LANCZOS)
    arr = np.asarray(fitted, dtype=np.float32)

    ys = np.arange(height, dtype=np.float32)[:, None]
    xs = np.arange(width, dtype=np.float32)[None, :]
    xn = xs / float(width)
    yn = ys / float(height)
    c_base = np.array(hex_rgb(cfg["bg_base"]), dtype=np.float32)

    if hero_dim:
        # Légère ombre ambiante derrière la zone titre/logo à droite pour un contraste net sur l'aurore
        d_hero = np.sqrt(((xn - 0.68) / 0.22) ** 2 + ((yn - 0.44) / 0.30) ** 2)
        h_mask = np.clip(1.0 - d_hero ** 2, 0.0, 1.0) * 0.26
        arr = arr * (1.0 - h_mask[:, :, None]) + c_base[None, None, :] * h_mask[:, :, None]

    if center_dim > 0.0:
        d_menu = np.sqrt(((xn - 0.50) / 0.42) ** 2 + ((yn - 0.54) / 0.40) ** 2)
        dim_mask = np.clip(1.0 - d_menu ** 2, 0.0, 1.0) * center_dim
        arr = arr * (1.0 - dim_mask[:, :, None]) + (c_base * 0.65)[None, None, :] * dim_mask[:, :, None]

    return Image.fromarray(np.clip(arr, 0.0, 255.0).astype(np.uint8), "RGB")


def save_plain_wallpaper(edition: str) -> None:
    """Même fond que wallpaper.png, sans logo ni nom ; proposé en choix dans les réglages du bureau."""
    plain = load_edition_backdrop(edition, 1920, 1080, cfg=EDITIONS[edition])
    plain.save(EDITIONS_DIR / edition / "wallpaper-sans-logo.jpg", quality=95, optimize=True)


POSTURE_CFG = {
    "base":   {"area": 58000, "max_w": 390, "max_h": 285, "dy": 0,   "shadow_blur": 8,  "shadow_op": 0.76, "reflect": True,  "fade_bot": 0},
    "den":    {"area": 58000, "max_w": 390, "max_h": 285, "dy": 0,   "shadow_blur": 8,  "shadow_op": 0.76, "reflect": True,  "fade_bot": 0},
    "hunter": {"area": 58000, "max_w": 420, "max_h": 280, "dy": 0,   "shadow_blur": 9,  "shadow_op": 0.76, "reflect": True,  "fade_bot": 0},
    "kit":    {"area": 54000, "max_w": 435, "max_h": 250, "dy": 0,   "shadow_blur": 8,  "shadow_op": 0.78, "reflect": True,  "fade_bot": 0},
    "burrow": {"area": 58000, "max_w": 415, "max_h": 275, "dy": 0,   "shadow_blur": 8,  "shadow_op": 0.78, "reflect": True,  "fade_bot": 0},
    "master": {"area": 60000, "max_w": 375, "max_h": 285, "dy": 2,   "shadow_blur": 10, "shadow_op": 0.72, "reflect": True,  "fade_bot": 10},
    "frenzy": {"area": 56000, "max_w": 430, "max_h": 280, "dy": -22, "shadow_blur": 16, "shadow_op": 0.60, "reflect": False, "fade_bot": 0},
    "ghost":  {"area": 54000, "max_w": 430, "max_h": 265, "dy": -6,  "shadow_blur": 14, "shadow_op": 0.45, "reflect": False, "fade_bot": 0},
}


def _rgb_to_hsv(rgb: np.ndarray) -> tuple[np.ndarray, np.ndarray, np.ndarray]:
    r, g, b = rgb[:, :, 0], rgb[:, :, 1], rgb[:, :, 2]
    cmax = np.maximum(np.maximum(r, g), b)
    cmin = np.minimum(np.minimum(r, g), b)
    delta = cmax - cmin
    h = np.zeros_like(cmax)
    mask = delta > 1e-6
    rm = mask & (cmax == r)
    gm = mask & (cmax == g)
    bm = mask & (cmax == b)
    h[rm] = ((g[rm] - b[rm]) / delta[rm]) % 6.0
    h[gm] = ((b[gm] - r[gm]) / delta[gm]) + 2.0
    h[bm] = ((r[bm] - g[bm]) / delta[bm]) + 4.0
    h = (h * 60.0) % 360.0
    s = np.where(cmax > 1e-6, delta / cmax, 0.0)
    return h, s, cmax


def _hsv_to_rgb(h: np.ndarray, s: np.ndarray, v: np.ndarray) -> np.ndarray:
    c = v * s
    x = c * (1.0 - np.abs(((h / 60.0) % 2.0) - 1.0))
    m = v - c
    hp = h / 60.0
    z = np.zeros_like(c)
    r = np.select([hp < 1, hp < 2, hp < 3, hp < 4, hp < 5, hp >= 5], [c, x, z, z, x, c])
    g = np.select([hp < 1, hp < 2, hp < 3, hp < 4, hp < 5, hp >= 5], [x, c, c, x, z, z])
    b = np.select([hp < 1, hp < 2, hp < 3, hp < 4, hp < 5, hp >= 5], [z, z, x, c, c, x])
    return np.stack([r + m, g + m, b + m], axis=-1)


def _hex_hue_deg(hex_color: str) -> float:
    c = np.array(hex_rgb(hex_color), dtype=np.float32).reshape(1, 1, 3) / 255.0
    h, _, _ = _rgb_to_hsv(c)
    return float(h[0, 0])


def _hue_dist(h: np.ndarray, target_deg: float) -> np.ndarray:
    return np.abs(((h - target_deg + 180.0) % 360.0) - 180.0)


def crop_tight_rgba(logo_rgba: Image.Image) -> Image.Image:
    mask = logo_rgba.getchannel("A").point(lambda p: 255 if p > 20 else 0)
    bbox = mask.getbbox()
    return logo_rgba.crop(bbox) if bbox else logo_rgba


def scale_by_optical_mass(logo_rgba: Image.Image, target_area: float,
                          max_w: int, max_h: int) -> Image.Image:
    tight = crop_tight_rgba(logo_rgba)
    a = np.asarray(tight.getchannel("A"), dtype=np.float32) / 255.0
    area = float(np.sum(a > 0.25))
    scale_area = float(np.sqrt(target_area / max(area, 1.0)))
    tw, th = tight.size
    scale_box = min(max_w / max(tw, 1), max_h / max(th, 1))
    scale = min(scale_area, scale_box)
    nw, nh = max(1, round(tw * scale)), max(1, round(th * scale))
    return tight.resize((nw, nh), Image.Resampling.LANCZOS)


def _fade_bottom(logo_rgba: Image.Image, px: int) -> Image.Image:
    if px <= 0:
        return logo_rgba
    arr = np.asarray(logo_rgba, dtype=np.float32)
    h = arr.shape[0]
    px = min(px, h // 4)
    ramp = np.linspace(1.0, 0.0, px, dtype=np.float32)[:, None]
    arr[h - px:, :, 3] *= ramp
    return Image.fromarray(np.clip(arr, 0, 255).astype(np.uint8), "RGBA")


def _add_aurora_backlight(canvas: Image.Image, cx: int, cy: int,
                          rx: int, ry: int, cfg: dict, opacity: float = 0.20) -> None:
    cw, ch = canvas.size
    layer = Image.new("RGBA", (cw, ch), (0, 0, 0, 0))
    d = ImageDraw.Draw(layer)
    c_glow = hex_rgb(cfg["glow_tint"])
    c_rim = hex_rgb(cfg["rim_tint"])
    d.ellipse([cx - rx, cy - ry, cx + rx, cy + ry], fill=c_glow + (int(255 * opacity),))
    d.ellipse([cx - int(rx * 0.55) + 28, cy - int(ry * 0.60) - 8,
               cx + int(rx * 0.55) + 28, cy + int(ry * 0.60) - 8],
              fill=c_rim + (int(255 * opacity * 0.55),))
    layer = layer.filter(ImageFilter.GaussianBlur(58))
    bg_arr = np.asarray(canvas, dtype=np.float32) / 255.0
    ly_arr = np.asarray(layer, dtype=np.float32) / 255.0
    la = ly_arr[:, :, 3:4]
    screened = 1.0 - (1.0 - bg_arr[:, :, :3]) * (1.0 - ly_arr[:, :, :3] * la)
    out = np.dstack([np.clip(screened * 255.0, 0, 255), np.full((ch, cw, 1), 255.0, dtype=np.float32)]).astype(np.uint8)
    canvas.paste(Image.fromarray(out, "RGBA"))


def _make_contact_shadow(logo_rgba: Image.Image, cfg: dict, y_scale: float = 0.22,
                         blur_r: float = 9.0, opacity: float = 0.72,
                         spread_x: float = 1.0) -> Image.Image:
    a = logo_rgba.getchannel("A")
    w, h = a.size
    foot_h = max(6, int(h * 0.16))
    strip = a.crop((0, h - foot_h, w, h))
    sh_w = max(1, int(w * spread_x))
    sh_h = max(4, int(foot_h * y_scale * 2.2))
    flat = strip.resize((sh_w, sh_h), Image.Resampling.LANCZOS)
    pad = int(blur_r * 3)
    buf = Image.new("RGBA", (sh_w + pad * 2, sh_h + pad * 2), (0, 0, 0, 0))
    c_dark = tuple(max(0, v // 4) for v in hex_rgb(cfg["bg_base"]))
    sh_fill = Image.new("RGBA", (sh_w, sh_h), c_dark + (int(255 * opacity),))
    sh_fill.putalpha(flat.point(lambda p: int(p * opacity)))
    buf.alpha_composite(sh_fill, (pad, pad))
    return buf.filter(ImageFilter.GaussianBlur(blur_r))


def grade_emblem_to_backdrop(logo_rgba: Image.Image, bg_patch_rgb: np.ndarray,
                             cfg: dict, edition: str) -> Image.Image:
    """VFX v2 anti-autocollant (exclusivement pour les wallpapers)."""
    arr = np.asarray(logo_rgba, dtype=np.float32)
    rgb = arr[:, :, :3] / 255.0
    a = arr[:, :, 3] / 255.0
    h, w = a.shape
    bg = np.clip(bg_patch_rgb.astype(np.float32) / 255.0, 0.0, 1.0)

    c_base = np.array(hex_rgb(cfg["bg_base"]), dtype=np.float32) / 255.0
    c_acc = np.array(hex_rgb(cfg["accent"]), dtype=np.float32) / 255.0
    c_rim = np.array(hex_rgb(cfg["rim_tint"]), dtype=np.float32) / 255.0
    c_glow = np.array(hex_rgb(cfg["glow_tint"]), dtype=np.float32) / 255.0

    xs = np.linspace(0.0, 1.0, w, dtype=np.float32)[None, :]
    ys = np.linspace(0.0, 1.0, h, dtype=np.float32)[:, None]

    # Couleur ambiante floutee locale (reference pour point noir, contours et Soft Light)
    bg_img = Image.fromarray((bg * 255.0).astype(np.uint8), "RGB")
    amb = np.asarray(bg_img.filter(ImageFilter.GaussianBlur(42.0)), dtype=np.float32) / 255.0
    bg_local_sm = np.asarray(bg_img.filter(ImageFilter.GaussianBlur(10.0)), dtype=np.float32) / 255.0
    bg_lum = 0.2126 * bg[:, :, 0] + 0.7152 * bg[:, :, 1] + 0.0722 * bg[:, :, 2]

    # --- Passe 1 : Point noir, dissolution feutre noir externe & blancs nocturnes ---
    pct12 = float(np.percentile(bg_lum, 12.0))
    low_px = bg[bg_lum <= pct12 + 1e-4]
    local_sh = np.median(low_px, axis=0) if len(low_px) > 0 else c_base
    shadow_col = 0.50 * local_sh + 0.50 * c_base

    lum = 0.2126 * rgb[:, :, 0] + 0.7152 * rgb[:, :, 1] + 0.0722 * rgb[:, :, 2]
    w_black = np.clip((0.24 - lum) / 0.24, 0.0, 1.0) ** 1.35 * 0.62
    rgb = rgb * (1.0 - w_black[:, :, None]) + shadow_col[None, None, :] * w_black[:, :, None]

    # Dissoudre le contour externe noir "feutre" (bande 5px) vers la couleur locale du fond
    a_img = Image.fromarray((np.clip(a, 0.0, 1.0) * 255.0).astype(np.uint8), "L")
    er_out = np.asarray(a_img.filter(ImageFilter.MinFilter(11)).filter(ImageFilter.GaussianBlur(2.0)), dtype=np.float32) / 255.0
    edge_outline = a * np.clip(1.0 - er_out, 0.0, 1.0)
    bg_local_dark = np.minimum(amb, bg_local_sm)
    w_out = edge_outline * np.clip((0.18 - lum) / 0.18, 0.0, 1.0) * 0.72
    rgb = rgb * (1.0 - w_out[:, :, None]) + bg_local_dark * w_out[:, :, None]

    # Blancs du masque facial ramenes dans la dynamique nocturne (seuil 0.78 -> plafond 0.85 + 14% rim_tint)
    w_hi = np.clip((lum - 0.78) / 0.22, 0.0, 1.0)
    hi_target = np.minimum(rgb, 0.85) * 0.86 + c_rim[None, None, :] * 0.14
    rgb = rgb * (1.0 - w_hi[:, :, None]) + hi_target * w_hi[:, :, None]

    # --- Passe 2 : Matite minerale anodisee (desaturation selective continue, zero bruit) ---
    hh, ss, vv = _rgb_to_hsv(np.clip(rgb, 0.0, 1.0))
    h_acc = _hex_hue_deg(cfg["accent"])
    h_glow = _hex_hue_deg(cfg["glow_tint"])
    h_dist = np.minimum(_hue_dist(hh, h_acc), _hue_dist(hh, h_glow))
    w_hue = np.clip((40.0 - h_dist) / 18.0, 0.0, 1.0)
    w_sat = np.clip((ss - 0.40) / 0.18, 0.0, 1.0)
    w_acc = w_hue * w_sat
    if edition == "hunter":
        w_red = np.clip((26.0 - _hue_dist(hh, 10.0)) / 12.0, 0.0, 1.0) * np.clip((ss - 0.48) / 0.14, 0.0, 1.0)
        w_acc = np.maximum(w_acc, w_red)

    lum2 = 0.2126 * rgb[:, :, 0] + 0.7152 * rgb[:, :, 1] + 0.0722 * rgb[:, :, 2]
    fur_band = np.clip((lum2 - 0.06) / 0.10, 0.0, 1.0) * np.clip((0.84 - lum2) / 0.10, 0.0, 1.0)
    if edition in ("master", "den", "base", "hunter", "kit"):
        desat_amt = 0.34
    elif edition in ("frenzy", "ghost"):
        desat_amt = 0.28
    else:  # burrow
        desat_amt = 0.14
    s_desat = ss * (1.0 - desat_amt * (1.0 - w_acc) * fur_band)
    s_boost = np.clip(ss * 1.10, 0.0, 0.98)
    s_new = s_desat * (1.0 - w_acc) + s_boost * w_acc
    rgb = _hsv_to_rgb(hh, s_new, vv)

    # --- Passe 3 : Relighting directionnel Droite -> Gauche ---
    u = 0.75 * xs + 0.25 * (1.0 - ys)
    sh_t = np.clip((0.50 - u) / 0.50, 0.0, 1.0)
    lit_t = np.clip((u - 0.50) / 0.50, 0.0, 1.0)

    exp_mult = (1.0 - 0.18 * sh_t) * (1.0 + 0.09 * lit_t)
    rgb = rgb * exp_mult[:, :, None]
    rgb = rgb * (1.0 - (0.09 * sh_t)[:, :, None]) + shadow_col[None, None, :] * (0.09 * sh_t)[:, :, None]
    rgb = rgb * (1.0 - (0.07 * lit_t)[:, :, None]) + c_rim[None, None, :] * (0.07 * lit_t)[:, :, None]

    # --- Passe 4 : Light Wrap dynamique + Speculaire interne + Rebond du sol ---
    hi_mask = np.clip((bg_lum - 0.13) / 0.42, 0.0, 1.0) ** 1.2
    bg_hi = np.clip(bg * hi_mask[:, :, None], 0.0, 1.0)
    bg_hi_img = Image.fromarray((bg_hi * 255.0).astype(np.uint8), "RGB")
    wrap_tight = np.asarray(bg_hi_img.filter(ImageFilter.GaussianBlur(5.0)), dtype=np.float32) / 255.0
    wrap_wide = np.asarray(bg_hi_img.filter(ImageFilter.GaussianBlur(26.0)), dtype=np.float32) / 255.0

    er_t = np.asarray(a_img.filter(ImageFilter.MinFilter(5)).filter(ImageFilter.GaussianBlur(2.0)), dtype=np.float32) / 255.0
    er_w = np.asarray(a_img.filter(ImageFilter.MinFilter(13)).filter(ImageFilter.GaussianBlur(6.0)), dtype=np.float32) / 255.0
    edge_tight = a * np.clip(1.0 - er_t, 0.0, 1.0)
    edge_wide = a * np.clip(1.0 - er_w, 0.0, 1.0)

    a_shifted = np.zeros_like(a)
    if w > 3 and h > 2:
        a_shifted[2:, :w - 3] = a[:h - 2, 3:]
    rim_raw = np.clip(a - a_shifted, 0.0, 1.0) * a
    rim_s = np.asarray(
        Image.fromarray((rim_raw * 255.0).astype(np.uint8), "L").filter(ImageFilter.GaussianBlur(1.2)),
        dtype=np.float32,
    ) / 255.0
    right_bias = 0.30 + 0.70 * np.clip((xs - 0.15) / 0.75, 0.0, 1.0)
    rim_dir = rim_s * right_bias * a * 0.38
    c_rim_mix = 0.55 * c_rim + 0.45 * c_glow

    # Speculaire interne sur les aretes de facettes orientees vers l'aurore
    lum_int = 0.2126 * rgb[:, :, 0] + 0.7152 * rgb[:, :, 1] + 0.0722 * rgb[:, :, 2]
    gx = np.zeros_like(lum_int)
    if w > 1:
        gx[:, :-1] = np.clip(lum_int[:, 1:] - lum_int[:, :-1], 0.0, 1.0)
    gx_blur = np.asarray(
        Image.fromarray((np.clip(gx * 2.5, 0.0, 1.0) * 255.0).astype(np.uint8), "L").filter(ImageFilter.GaussianBlur(0.8)),
        dtype=np.float32,
    ) / 255.0
    inner_mask = np.clip(1.0 - edge_tight * 1.15, 0.0, 1.0) * a
    spec_edge = gx_blur * inner_mask * right_bias * 0.22

    # Rebond lumineux du sol architectural sur les 24 derniers pixels inferieurs
    bot_band_px = min(24, h // 4)
    y_from_bot = (h - 1) - np.arange(h, dtype=np.float32)[:, None]
    ground_bounce = np.clip(1.0 - y_from_bot / float(max(1, bot_band_px)), 0.0, 1.0) ** 1.6 * a
    bounce_strength = 0.09 if edition == "frenzy" else 0.18
    c_ground = 0.50 * c_acc + 0.50 * c_rim

    # Fusions Screen
    rgb = np.clip(rgb, 0.0, 1.0)
    rgb = 1.0 - (1.0 - rgb) * (1.0 - wrap_tight * edge_tight[:, :, None] * 0.92)
    rgb = 1.0 - (1.0 - rgb) * (1.0 - wrap_wide * edge_wide[:, :, None] * 0.44)
    rgb = 1.0 - (1.0 - rgb) * (1.0 - rim_dir[:, :, None] * c_rim_mix[None, None, :])
    rgb = 1.0 - (1.0 - rgb) * (1.0 - spec_edge[:, :, None] * c_rim_mix[None, None, :])
    rgb = 1.0 - (1.0 - rgb) * (1.0 - (ground_bounce * bounce_strength)[:, :, None] * c_ground[None, None, :])

    # Voile volumetrique d'aurore EN AVANT-PLAN (epargne le visage haut-centre/gauche)
    veil_spatial = np.clip(0.55 * xs + 0.65 * ys - 0.35, 0.0, 1.0) ** 1.4
    veil_strength = 0.22 if edition in ("ghost", "frenzy", "kit") else 0.17
    veil_mask = (veil_spatial * a * veil_strength)[:, :, None]
    rgb = 1.0 - (1.0 - rgb) * (1.0 - wrap_wide * veil_mask)

    # --- Passe 5 : Voile atmospherique Soft Light (19%) + micro-grain filmique ---
    soft_light = (1.0 - 2.0 * amb) * (rgb ** 2) + 2.0 * amb * rgb
    rgb = rgb * 0.81 + soft_light * 0.19

    seed = sum((i + 1) * ord(ch) for i, ch in enumerate(edition)) + 20261218
    rng = np.random.default_rng(seed)
    grain_std = float(cfg.get("grain", 1.05)) * 1.25 / 255.0
    noise = rng.normal(0.0, grain_std, size=(h, w, 1)).astype(np.float32)
    rgb = np.clip(rgb + noise, 0.0, 1.0)

    # Adoucissement tres leger du dernier pixel d'alpha (elimine la decoupe vectorielle seche)
    a_edge_soft = np.asarray(a_img.filter(ImageFilter.GaussianBlur(0.55)), dtype=np.float32) / 255.0
    er_1 = np.asarray(a_img.filter(ImageFilter.MinFilter(3)), dtype=np.float32) / 255.0
    band_1px = (a > 0.01) & (er_1 < 0.99)
    a = np.where(band_1px, a_edge_soft, a)

    # Pour Ghost : fondu atmospherique doux sur les eclats les plus a gauche
    if edition == "ghost":
        fade = np.clip(0.35 + 0.65 * (xs / 0.30), 0.0, 1.0)
        a = a * fade

    out = np.dstack([np.clip(np.round(rgb * 255.0), 0, 255), np.clip(np.round(a * 255.0), 0, 255)]).astype(np.uint8)
    return Image.fromarray(out, "RGBA")


# Position fixe identique sur toutes les éditions (alignement pixel-exact en diaporama)
INTEGRATED_WORDMARK_POS = {"cx": 1320, "ty": 520, "rule_w": 460}

WALLPAPER_SIZES = (
    ("1920x1080", 1920, 1080),
    ("2560x1440", 2560, 1440),
    ("3840x2160", 3840, 2160),
    ("3440x1440", 3440, 1440),
    ("5120x1440", 5120, 1440),
)

ULTRAWIDE_CORE_W = 2560
ULTRAWIDE_CORE_X = 1760  # cœur 16:9 placé en x=1760..4320 sur la toile 5120x1440
WIDE_CROP_X = 1155       # recadrage 21:9 (3440x1440) : x=1155..4595 (Carcajou à 68,75 %)


def _cosine_ramp(n: int) -> np.ndarray:
    t = np.linspace(0.0, 1.0, n, dtype=np.float32)
    return 0.5 - 0.5 * np.cos(np.pi * t)


def render_wordmark_overlay(wp_rgba: Image.Image, cfg: dict, cx: int, ty: int, scale: float) -> Image.Image:
    """Compose le wordmark vectoriel GulOS, le filet bicolore et le nom d'édition à l'échelle native."""
    rule_w = max(120, round(INTEGRATED_WORDMARK_POS["rule_w"] * scale))
    c_bg = hex_rgb(cfg["bg_base"])
    c_acc = hex_rgb(cfg["accent"])
    c_rim = hex_rgb(cfg["rim_tint"])
    c_os = tuple(round(0.58 * r + 0.42 * a) for r, a in zip(c_rim, c_acc))
    c_ed = tuple(round(0.45 * r + 0.55 * a) for r, a in zip(c_rim, c_acc))

    f_bold = ImageFont.truetype(str(FONTS_DIR / "DejaVuSans-Bold.ttf"), max(12, round(104 * scale)))
    f_ed = ImageFont.truetype(str(FONTS_DIR / "DejaVuSans-Bold.ttf"), max(8, round(30 * scale)))

    overlay = Image.new("RGBA", wp_rgba.size, (0, 0, 0, 0))
    draw = ImageDraw.Draw(overlay)

    txt_left, txt_right = "Gul", "OS"
    w_left = draw.textlength(txt_left, font=f_bold)
    w_right = draw.textlength(txt_right, font=f_bold)
    tx = cx - (w_left + w_right) / 2.0

    # Ombre portée douce sous le wordmark
    t_sh = Image.new("RGBA", wp_rgba.size, (0, 0, 0, 0))
    ImageDraw.Draw(t_sh).text(
        (tx, ty + max(1, round(4 * scale))),
        txt_left + txt_right,
        font=f_bold,
        fill=c_bg + (215,),
    )
    wp_rgba.alpha_composite(t_sh.filter(ImageFilter.GaussianBlur(max(1.0, 9.0 * scale))))

    draw.text((tx, ty), txt_left, font=f_bold, fill=(248, 250, 252, 255))
    draw.text((tx + w_left, ty), txt_right, font=f_bold, fill=c_os + (255,))

    # Filet bicolore lumineux au-dessus de GulOS
    line_y = ty - round(28 * scale)
    line_h = max(2, round(3 * scale))
    rx0 = cx - rule_w // 2
    rx1 = cx + rule_w // 2
    gl = Image.new("RGBA", wp_rgba.size, (0, 0, 0, 0))
    pad_g = round(20 * scale)
    ImageDraw.Draw(gl).rectangle(
        [rx0 + pad_g, line_y - round(2 * scale), rx1 - pad_g, line_y + round(5 * scale)],
        fill=c_acc + (125,),
    )
    wp_rgba.alpha_composite(gl.filter(ImageFilter.GaussianBlur(max(1.0, 10.0 * scale))))

    y_off_thin = max(1, round(1 * scale))
    for x in range(rx0, rx1):
        t = (x - rx0) / max(1, (rx1 - rx0 - 1))
        edge_fade = float(np.clip(min(t / 0.14, (1.0 - t) / 0.14), 0.0, 1.0))
        if t < 0.28:
            draw.rectangle([x, line_y, x, line_y + line_h - 1], fill=c_acc + (int(248 * edge_fade),))
        else:
            draw.rectangle([x, line_y + y_off_thin, x, line_y + line_h - 1], fill=c_rim + (int(200 * edge_fade),))

    if cfg["tagline"]:
        ed_txt = cfg["tagline"].upper()
        sub_y = ty + round(122 * scale)
        tracking = 11.0 * scale
        chars = list(ed_txt)
        widths = [draw.textlength(c, font=f_ed) for c in chars]
        ed_total_w = sum(widths) + tracking * max(0, len(chars) - 1)
        cur_x = cx - ed_total_w / 2.0
        e_sh = Image.new("RGBA", wp_rgba.size, (0, 0, 0, 0))
        e_sh_draw = ImageDraw.Draw(e_sh)
        for idx, ch in enumerate(chars):
            e_sh_draw.text((cur_x, sub_y + max(1, round(2 * scale))), ch, font=f_ed, fill=c_bg + (205,))
            draw.text((cur_x, sub_y), ch, font=f_ed, fill=c_ed + (252,))
            cur_x += widths[idx] + tracking
        wp_rgba.alpha_composite(e_sh.filter(ImageFilter.GaussianBlur(max(1.0, 4.0 * scale))))

    wp_rgba.alpha_composite(overlay)
    return wp_rgba


def _blend_core_on_panorama(pano_rgb: Image.Image, core_rgb: Image.Image, core_x: int, feather: int = 220) -> Image.Image:
    """Fond le cœur 16:9 (contenant le Carcajou) sur le panorama sans couture."""
    p_arr = np.asarray(pano_rgb, dtype=np.float32).copy()
    c_arr = np.asarray(core_rgb, dtype=np.float32)
    cw = c_arr.shape[1]
    ramp = _cosine_ramp(feather)
    alpha = np.ones((cw,), dtype=np.float32)
    alpha[:feather] = ramp
    alpha[-feather:] = ramp[::-1]
    a = alpha[None, :, None]
    p_arr[:, core_x : core_x + cw, :] = p_arr[:, core_x : core_x + cw, :] * (1.0 - a) + c_arr * a
    return Image.fromarray(np.clip(np.round(p_arr), 0, 255).astype(np.uint8), "RGB")


def compose_wallpaper_multires(edition: str) -> dict[str, tuple[Image.Image, Image.Image]]:
    """Produit les 5 résolutions (16:9 FHD/2K/4K, 21:9 Wide, 32:9 Ultra-Wide) avec et sans logo."""
    cfg = EDITIONS[edition]
    bg_key = "den" if edition == "base" else edition
    integrated_path = RAW_DIR / f"wp-integrated-{bg_key}.jpg"
    bg_path = RAW_DIR / f"bg-{bg_key}.jpg"
    pano_path = RAW_DIR / f"bg-ultrawide-{bg_key}.jpg"

    base_wp = Image.open(integrated_path).convert("RGB") if integrated_path.exists() else None
    base_bg = Image.open(bg_path).convert("RGB") if bg_path.exists() else None
    pano_bg = Image.open(pano_path).convert("RGB") if pano_path.exists() else None

    if pano_bg is not None and pano_bg.size != (5120, 1440):
        pano_bg = ImageOps.fit(pano_bg, (5120, 1440), Image.Resampling.LANCZOS)

    results: dict[str, tuple[Image.Image, Image.Image]] = {}
    for tag, w, h in WALLPAPER_SIZES:
        ratio = w / float(h)
        scale = h / 1080.0
        if ratio <= 1.85:
            # 16:9 (1920x1080, 2560x1440, 3840x2160)
            if base_bg is not None:
                plain = base_bg.resize((w, h), Image.Resampling.LANCZOS)
                if w > 1920:
                    plain = plain.filter(ImageFilter.UnsharpMask(radius=1.0, percent=25, threshold=2))
            else:
                plain = load_edition_backdrop(edition, w, h, cfg=cfg)

            if base_wp is not None:
                wp = base_wp.resize((w, h), Image.Resampling.LANCZOS)
                if w > 1920:
                    wp = wp.filter(ImageFilter.UnsharpMask(radius=1.0, percent=30, threshold=2))
                cx = round(w * INTEGRATED_WORDMARK_POS["cx"] / 1920.0)
                ty = round(h * INTEGRATED_WORDMARK_POS["ty"] / 1080.0)
                wp = render_wordmark_overlay(wp.convert("RGBA"), cfg, cx, ty, scale).convert("RGB")
            else:
                wp = plain.copy()
        else:
            # 21:9 (3440x1440) et 32:9 (5120x1440)
            if pano_bg is not None:
                if w == 5120:
                    plain = pano_bg.copy()
                    core_x = ULTRAWIDE_CORE_X
                else:
                    plain = pano_bg.crop((WIDE_CROP_X, 0, WIDE_CROP_X + w, h))
                    core_x = ULTRAWIDE_CORE_X - WIDE_CROP_X
            elif base_bg is not None:
                plain = ImageOps.fit(base_bg, (w, h), Image.Resampling.LANCZOS)
                core_x = (w - ULTRAWIDE_CORE_W) // 2
            else:
                plain = load_edition_backdrop(edition, w, h, cfg=cfg)
                core_x = (w - ULTRAWIDE_CORE_W) // 2

            if base_wp is not None and pano_bg is not None:
                core_wp = base_wp.resize((ULTRAWIDE_CORE_W, h), Image.Resampling.LANCZOS)
                core_wp = core_wp.filter(ImageFilter.UnsharpMask(radius=1.0, percent=30, threshold=2))
                wp = _blend_core_on_panorama(plain, core_wp, core_x, feather=220)
                cx = core_x + round(ULTRAWIDE_CORE_W * INTEGRATED_WORDMARK_POS["cx"] / 1920.0)
                ty = round(h * INTEGRATED_WORDMARK_POS["ty"] / 1080.0)
                wp = render_wordmark_overlay(wp.convert("RGBA"), cfg, cx, ty, scale).convert("RGB")
            elif base_wp is not None:
                wp = ImageOps.fit(base_wp, (w, h), Image.Resampling.LANCZOS)
                cx = round(w * 0.6875)
                ty = round(h * INTEGRATED_WORDMARK_POS["ty"] / 1080.0)
                wp = render_wordmark_overlay(wp.convert("RGBA"), cfg, cx, ty, scale).convert("RGB")
            else:
                wp = plain.copy()

        results[tag] = (wp, plain)
    return results


def save_multires_wallpapers(edition: str) -> None:
    """Enregistre les 5 résolutions bureau et sans-logo dans branding/editions/<ed>/wallpapers/."""
    wp_dir = EDITIONS_DIR / edition / "wallpapers"
    wp_dir.mkdir(parents=True, exist_ok=True)
    for tag, (wp, plain) in compose_wallpaper_multires(edition).items():
        wp.save(wp_dir / f"wallpaper-{tag}.jpg", format="JPEG", quality=90, subsampling=0, optimize=True)
        plain.save(wp_dir / f"wallpaper-sans-logo-{tag}.jpg", format="JPEG", quality=90, subsampling=0, optimize=True)


def build_multires_preview() -> None:
    """Planche contact des variantes 21:9 et 32:9 pour les 7 éditions."""
    PREVIEWS_DIR.mkdir(parents=True, exist_ok=True)
    order = ["den", "frenzy", "hunter", "ghost", "kit", "master", "burrow"]
    gap = 12
    h_row = 180
    w_wide = round(h_row * 3440 / 1440)   # 430
    w_ultra = round(h_row * 5120 / 1440)  # 640
    sheet_w = w_wide + w_ultra + 3 * gap
    sheet_h = len(order) * (h_row + gap) + gap + 30
    sheet = Image.new("RGB", (sheet_w, sheet_h), hex_rgb("#06070A"))
    dr = ImageDraw.Draw(sheet)
    f_lbl = ImageFont.truetype(str(FONTS_DIR / "DejaVuSans-Bold.ttf"), 14)
    dr.text((gap, 8), "GulOS Linux — Aperçu multi-résolutions : Wide 21:9 (3440x1440)  |  Ultra-Wide 32:9 (5120x1440)",
            font=f_lbl, fill=hex_rgb("#E2E8F0"))
    for i, ed in enumerate(order):
        y = 30 + gap + i * (h_row + gap)
        wp_dir = EDITIONS_DIR / ed / "wallpapers"
        im_w = Image.open(wp_dir / "wallpaper-3440x1440.jpg").resize((w_wide, h_row), Image.Resampling.LANCZOS)
        im_u = Image.open(wp_dir / "wallpaper-5120x1440.jpg").resize((w_ultra, h_row), Image.Resampling.LANCZOS)
        sheet.paste(im_w, (gap, y))
        sheet.paste(im_u, (2 * gap + w_wide, y))
        dr.rectangle([gap, y, gap + 110, y + 22], fill=hex_rgb(EDITIONS[ed]["bg_base"]))
        dr.text((gap + 6, y + 4), f"{ed.upper()} 21:9", font=f_lbl, fill=hex_rgb(EDITIONS[ed]["accent"]))
        ux = 2 * gap + w_wide
        dr.rectangle([ux, y, ux + 110, y + 22], fill=hex_rgb(EDITIONS[ed]["bg_base"]))
        dr.text((ux + 6, y + 4), f"{ed.upper()} 32:9", font=f_lbl, fill=hex_rgb(EDITIONS[ed]["accent"]))
    sheet.save(PREVIEWS_DIR / "wallpapers-resolutions.png", optimize=True)


def compose_wallpaper(edition: str, logo_rgba: Image.Image) -> tuple[Image.Image, Image.Image, Image.Image]:
    """Fond CGI intégré (wp-integrated-<ed>.jpg) ou fallback Option D + 5 passes VFX."""
    cfg = EDITIONS[edition]
    bg_key = "den" if edition == "base" else edition
    integrated_path = RAW_DIR / f"wp-integrated-{bg_key}.jpg"

    if integrated_path.exists():
        wp = ImageOps.fit(
            Image.open(integrated_path).convert("RGB"),
            (1920, 1080),
            Image.Resampling.LANCZOS,
        ).convert("RGBA")
        pos = INTEGRATED_WORDMARK_POS
        wp = render_wordmark_overlay(wp, cfg, pos["cx"], pos["ty"], 1.0)

        grub_1080 = load_edition_backdrop(edition, 1920, 1080, cfg=cfg, center_dim=0.45, hero_dim=False)
        grub_800 = load_edition_backdrop(edition, 800, 600, cfg=cfg, center_dim=0.45, hero_dim=False)
        return wp.convert("RGB"), grub_1080, grub_800

    pcfg = POSTURE_CFG[edition]
    base_field = load_edition_backdrop(edition, 1920, 1080, cfg=cfg, center_dim=0.0, hero_dim=False)
    wp = base_field.convert("RGBA")

    cx = 1320
    ty = 488
    ground_y = ty - 26  # 462
    rule_w = 500

    logo_scaled = scale_by_optical_mass(logo_rgba, pcfg["area"], pcfg["max_w"], pcfg["max_h"])
    if pcfg["fade_bot"] > 0:
        logo_scaled = _fade_bottom(logo_scaled, pcfg["fade_bot"])

    lw, lh = logo_scaled.size
    bottom_y = ground_y + pcfg["dy"]
    lx = cx - lw // 2
    ly = bottom_y - lh

    # Halo boreal allonge et diffus derriere le carcajou (sans tache noire circulaire)
    _add_aurora_backlight(
        wp,
        cx + (15 if edition != "ghost" else -35),
        ground_y - lh // 2,
        260,
        130,
        cfg,
        opacity=0.22,
    )

    # Extraire la vraie zone de fond derriere le carcajou pour le Light Wrap & point noir
    wp_rgb_arr = np.asarray(wp.convert("RGB"), dtype=np.uint8)
    x0_p, y0_p = max(0, lx), max(0, ly)
    x1_p, y1_p = min(1920, lx + lw), min(1080, ly + lh)
    bg_patch = np.zeros((lh, lw, 3), dtype=np.uint8)
    bg_patch[y0_p - ly:y1_p - ly, x0_p - lx:x1_p - lx] = wp_rgb_arr[y0_p:y1_p, x0_p:x1_p]

    logo_graded = grade_emblem_to_backdrop(logo_scaled, bg_patch, cfg, edition)

    # Ombre de contact directionnelle sur la ligne d'appui
    sh = _make_contact_shadow(
        logo_graded,
        cfg,
        y_scale=0.24 if edition == "frenzy" else 0.18,
        blur_r=pcfg["shadow_blur"],
        opacity=pcfg["shadow_op"],
        spread_x=1.08 if edition == "frenzy" else 1.0,
    )
    wp.alpha_composite(sh, (cx - sh.width // 2 - (14 if edition in ("frenzy", "ghost") else 8), ground_y - sh.height // 2))

    # Subtil reflet miroir estompe sous le filet lumineux pour les postures posees
    if pcfg["reflect"]:
        ref_h = min(28, lh // 3)
        crop_bot = logo_graded.crop((0, lh - ref_h, lw, lh))
        flipped = ImageOps.flip(crop_bot)
        r_arr = np.asarray(flipped, dtype=np.float32)
        ramp = np.linspace(0.15, 0.0, ref_h, dtype=np.float32)[:, None]
        r_arr[:, :, 3] *= ramp
        ref_img = Image.fromarray(np.clip(r_arr, 0, 255).astype(np.uint8), "RGBA").filter(ImageFilter.GaussianBlur(1.5))
        wp.alpha_composite(ref_img, (cx - lw // 2, ground_y + 3))

    # Filet bicolore lumineux (sol architectural) + Wordmark GulOS + nom d'edition
    overlay = Image.new("RGBA", wp.size, (0, 0, 0, 0))
    draw = ImageDraw.Draw(overlay)
    c_bg = hex_rgb(cfg["bg_base"])
    c_acc = hex_rgb(cfg["accent"])
    c_rim = hex_rgb(cfg["rim_tint"])

    rx0 = cx - rule_w // 2
    rx1 = cx + rule_w // 2
    gl = Image.new("RGBA", wp.size, (0, 0, 0, 0))
    ImageDraw.Draw(gl).rectangle([rx0 + 20, ground_y - 2, rx1 - 20, ground_y + 5], fill=c_acc + (110,))
    wp.alpha_composite(gl.filter(ImageFilter.GaussianBlur(10)))

    for x in range(rx0, rx1):
        t = (x - rx0) / max(1, (rx1 - rx0 - 1))
        edge_fade = float(np.clip(min(t / 0.14, (1.0 - t) / 0.14), 0.0, 1.0))
        if t < 0.28:
            draw.rectangle([x, ground_y, x, ground_y + 2], fill=c_acc + (int(245 * edge_fade),))
        else:
            draw.rectangle([x, ground_y + 1, x, ground_y + 2], fill=c_rim + (int(190 * edge_fade),))

    f_bold = ImageFont.truetype(str(FONTS_DIR / "DejaVuSans-Bold.ttf"), 104)
    f_ed = ImageFont.truetype(str(FONTS_DIR / "DejaVuSans-Bold.ttf"), 30)

    txt_left, txt_right = "Gul", "OS"
    w_left = draw.textlength(txt_left, font=f_bold)
    w_right = draw.textlength(txt_right, font=f_bold)
    tx = cx - (w_left + w_right) / 2.0

    # Ombre portee fine sous le wordmark (pas de grosse tache sombre)
    t_sh = Image.new("RGBA", wp.size, (0, 0, 0, 0))
    ImageDraw.Draw(t_sh).text((tx, ty + 4), txt_left + txt_right, font=f_bold, fill=c_bg + (200,))
    wp.alpha_composite(t_sh.filter(ImageFilter.GaussianBlur(8)))

    c_os = tuple(round(0.58 * r + 0.42 * a) for r, a in zip(c_rim, c_acc))
    c_ed = tuple(round(0.45 * r + 0.55 * a) for r, a in zip(c_rim, c_acc))

    draw.text((tx, ty), txt_left, font=f_bold, fill=(248, 250, 252, 255))
    draw.text((tx + w_left, ty), txt_right, font=f_bold, fill=c_os + (255,))

    if cfg["tagline"]:
        ed_txt = cfg["tagline"].upper()
        sub_y = 614
        tracking = 11.0
        chars = list(ed_txt)
        widths = [draw.textlength(c, font=f_ed) for c in chars]
        ed_total_w = sum(widths) + tracking * max(0, len(chars) - 1)
        cur_x = cx - ed_total_w / 2.0
        for idx, ch in enumerate(chars):
            draw.text((cur_x, sub_y + 2), ch, font=f_ed, fill=c_bg + (195,))
            draw.text((cur_x, sub_y), ch, font=f_ed, fill=c_ed + (252,))
            cur_x += widths[idx] + tracking

    wp.alpha_composite(overlay)
    # Poser le carcajou color-grade par-dessus le filet lumineux pour un ancrage net
    wp.alpha_composite(logo_graded, (lx, ly))

    grub_1080 = load_edition_backdrop(edition, 1920, 1080, cfg=cfg, center_dim=0.45, hero_dim=False)
    grub_800 = load_edition_backdrop(edition, 800, 600, cfg=cfg, center_dim=0.45, hero_dim=False)
    return wp.convert("RGB"), grub_1080, grub_800


# ---------------------------------------------------------------------------
# 4. Générateur 9-slice GRUB2 style Garuda
# ---------------------------------------------------------------------------
def save_9slice(img: Image.Image, out_dir: Path, prefix: str, border: int) -> None:
    w, h = img.size
    b = border
    boxes = {
        "nw": (0, 0, b, b),
        "n": (b, 0, w - b, b),
        "ne": (w - b, 0, w, b),
        "w": (0, b, b, h - b),
        "c": (b, b, w - b, h - b),
        "e": (w - b, b, w, h - b),
        "sw": (0, h - b, b, h),
        "s": (b, h - b, w - b, h),
        "se": (w - b, h - b, w, h),
    }
    for part, box in boxes.items():
        img.crop(box).save(out_dir / f"{prefix}_{part}.png", optimize=True)


def generate_9slice_theme_assets(out_dir: Path, cfg: dict, include_shared: bool = True) -> None:
    out_dir.mkdir(parents=True, exist_ok=True)
    acc = hex_rgb(cfg["accent"])
    bar = hex_rgb(cfg["accent_bar"])
    bg_b = hex_rgb(cfg["bg_base"])

    mw, mh, mb = 96, 96, 16
    menu = Image.new("RGBA", (mw, mh), (0, 0, 0, 0))
    md = ImageDraw.Draw(menu)
    menu_fill = (min(255, bg_b[0] + 6), min(255, bg_b[1] + 6), min(255, bg_b[2] + 8), 226)
    menu_border = (int(36 + acc[0] * 0.22), int(38 + acc[1] * 0.22), int(46 + acc[2] * 0.22), 215)
    md.rounded_rectangle([0, 0, mw - 1, mh - 1], radius=12, fill=menu_fill, outline=menu_border, width=1)
    md.line([(12, 1), (mw - 13, 1)], fill=(255, 255, 255, 28), width=1)
    save_9slice(menu, out_dir, "menu", mb)

    # Trois tranches seulement, à la hauteur exacte d'une ligne (item_height dans theme.txt.in) :
    # GRUB ajoute les bords haut et bas au cadre, qui déborderait sur la ligne suivante.
    sw, sh, sb = 96, 42, 14
    sel = Image.new("RGBA", (sw, sh), (0, 0, 0, 0))
    sd = ImageDraw.Draw(sel)
    bg_sel = (
        int(bg_b[0] * 0.7 + acc[0] * 0.16),
        int(bg_b[1] * 0.7 + acc[1] * 0.16),
        int(bg_b[2] * 0.7 + acc[2] * 0.16),
        236,
    )
    border_sel = (
        int(40 + acc[0] * 0.55),
        int(42 + acc[1] * 0.55),
        int(48 + acc[2] * 0.55),
        175,
    )
    sd.rounded_rectangle([0, 0, sw - 1, sh - 1], radius=8, fill=bg_sel, outline=border_sel, width=1)
    accent_bar = Image.new("RGBA", (sw, sh), (0, 0, 0, 0))
    ad = ImageDraw.Draw(accent_bar)
    ad.rounded_rectangle([2, 4, 6, sh - 5], radius=2, fill=acc + (255,))
    sel.alpha_composite(accent_bar)
    for part, x0, x1 in (("w", 0, sb), ("c", sb, sw - sb), ("e", sw - sb, sw)):
        sel.crop((x0, 0, x1, sh)).save(out_dir / f"select_{part}.png", optimize=True)

    pw, ph, pb = 64, 20, 6
    prog = Image.new("RGBA", (pw, ph), (0, 0, 0, 0))
    pd = ImageDraw.Draw(prog)
    pd.rounded_rectangle([0, 0, pw - 1, ph - 1], radius=6, fill=bar + (248,))
    pd.line([(6, 1), (pw - 7, 1)], fill=acc + (235,), width=1)
    save_9slice(prog, out_dir, "progress_highlight", pb)

    if not include_shared:
        return

    fw, fh, fb = 64, 20, 6
    pframe = Image.new("RGBA", (fw, fh), (0, 0, 0, 0))
    pfd = ImageDraw.Draw(pframe)
    pfd.rounded_rectangle([0, 0, fw - 1, fh - 1], radius=6, fill=(14, 17, 24, 225), outline=(46, 54, 70, 215), width=1)
    save_9slice(pframe, out_dir, "progress_frame", fb)

    tw, th, tb = 64, 64, 12
    term = Image.new("RGBA", (tw, th), (0, 0, 0, 0))
    td = ImageDraw.Draw(term)
    td.rounded_rectangle([0, 0, tw - 1, th - 1], radius=10, fill=(10, 12, 16, 240), outline=(44, 50, 60, 225), width=1)
    save_9slice(term, out_dir, "terminal_box", tb)

    scw, sch, scb = 12, 32, 4
    sc = Image.new("RGBA", (scw, sch), (0, 0, 0, 0))
    scd = ImageDraw.Draw(sc)
    scd.rounded_rectangle([2, 0, scw - 3, sch - 1], radius=4, fill=(100, 112, 130, 200))
    save_9slice(sc, out_dir, "scrollbar_thumb", scb)


# ---------------------------------------------------------------------------
# 5. Icônes SVG vectorielles GRUB2 (--class) -> PNG 28x28 via rsvg-convert
# ---------------------------------------------------------------------------
ICON_SVGS = {
    "gulos-safe": """<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 32 32">
  <rect x="4" y="6" width="24" height="16" rx="2.5" fill="none" stroke="#ECEEF2" stroke-width="2"/>
  <path d="M12 26H20M16 22V26" stroke="#ECEEF2" stroke-width="2" stroke-linecap="round"/>
  <path d="M16 10V18M12 14H20" stroke="#ACCENT#" stroke-width="2.2" stroke-linecap="round"/>
</svg>""",
    "tools": """<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 32 32">
  <path d="M20.5 6.5a5.5 5.5 0 0 0-6.8 7.5L6.5 21.2a2.1 2.1 0 0 0 3 3l7.2-7.2a5.5 5.5 0 0 0 7.5-6.8l-3.1 3.1-2.8-2.8 3.2-3.2z"
        fill="none" stroke="#ECEEF2" stroke-width="2" stroke-linejoin="round"/>
  <circle cx="9" cy="23" r="1.4" fill="#ACCENT#"/>
</svg>""",
    "memtest": """<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 32 32">
  <rect x="4" y="10" width="24" height="10" rx="2" fill="none" stroke="#ECEEF2" stroke-width="2"/>
  <rect x="8" y="13" width="3" height="4" fill="#ACCENT#"/>
  <rect x="14.5" y="13" width="3" height="4" fill="#ECEEF2"/>
  <rect x="21" y="13" width="3" height="4" fill="#ACCENT#"/>
  <path d="M8 20v3M12 20v3M16 20v3M20 20v3M24 20v3" stroke="#ECEEF2" stroke-width="1.8" stroke-linecap="round"/>
</svg>""",
    "verify": """<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 32 32">
  <path d="M16 4L26 8v7c0 6.2-4.2 11.2-10 13-5.8-1.8-10-6.8-10-13V8l10-4z"
        fill="none" stroke="#ECEEF2" stroke-width="2" stroke-linejoin="round"/>
  <path d="M11.5 16l3.2 3.2 6-6.2" fill="none" stroke="#ACCENT#" stroke-width="2.4" stroke-linecap="round" stroke-linejoin="round"/>
</svg>""",
    "efi": """<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 32 32">
  <rect x="9" y="9" width="14" height="14" rx="2" fill="none" stroke="#ECEEF2" stroke-width="2"/>
  <rect x="13" y="13" width="6" height="6" rx="1" fill="#ACCENT#"/>
  <path d="M12 4v5M16 4v5M20 4v5M12 23v5M16 23v5M20 23v5M4 12h5M4 16h5M4 20h5M23 12h5M23 16h5M23 20h5"
        stroke="#ECEEF2" stroke-width="1.8" stroke-linecap="round"/>
</svg>""",
    "windows": """<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 32 32">
  <rect x="6" y="6" width="9" height="9" rx="1" fill="#ECEEF2"/>
  <rect x="17" y="6" width="9" height="9" rx="1" fill="#ECEEF2"/>
  <rect x="6" y="17" width="9" height="9" rx="1" fill="#ECEEF2"/>
  <rect x="17" y="17" width="9" height="9" rx="1" fill="#B4BAC6"/>
</svg>""",
    "gnu-linux": """<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 32 32">
  <circle cx="16" cy="16" r="10" fill="none" stroke="#ECEEF2" stroke-width="2"/>
  <path d="M12 12l5 4-5 4" fill="none" stroke="#ACCENT#" stroke-width="2.2" stroke-linecap="round" stroke-linejoin="round"/>
  <line x1="17.5" y1="20" x2="21.5" y2="20" stroke="#ECEEF2" stroke-width="2" stroke-linecap="round"/>
</svg>""",
    "debian": """<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 32 32">
  <path d="M17.5 6C11 6 7 10.5 7 16c0 5.5 4.2 10 9.8 10 4.5 0 7.7-2.8 7.7-6.5 0-3.2-2.4-5.4-5.4-5.4-2.4 0-4.2 1.6-4.2 3.7 0 1.6 1.2 2.8 2.8 2.8"
        fill="none" stroke="#ECEEF2" stroke-width="2.2" stroke-linecap="round"/>
  <circle cx="18.2" cy="18.2" r="1.4" fill="#ACCENT#"/>
</svg>""",
    "recovery": """<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 32 32">
  <path d="M8 15a8 8 0 1 1 2.4 5.7" fill="none" stroke="#ECEEF2" stroke-width="2" stroke-linecap="round"/>
  <path d="M6 11v4.5h4.5" fill="none" stroke="#ACCENT#" stroke-width="2.2" stroke-linecap="round" stroke-linejoin="round"/>
</svg>""",
    "restart": """<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 32 32">
  <path d="M23.5 11.5A8.5 8.5 0 1 0 24.5 18" fill="none" stroke="#ECEEF2" stroke-width="2" stroke-linecap="round"/>
  <path d="M24 6.5v5.5h-5.5" fill="none" stroke="#ACCENT#" stroke-width="2.2" stroke-linecap="round" stroke-linejoin="round"/>
</svg>""",
    "shutdown": """<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 32 32">
  <path d="M11 8.5a9 9 0 1 0 10 0" fill="none" stroke="#ECEEF2" stroke-width="2" stroke-linecap="round"/>
  <line x1="16" y1="5" x2="16" y2="15" stroke="#ACCENT#" stroke-width="2.4" stroke-linecap="round"/>
</svg>""",
}


def to_wsl_path(p: Path) -> str:
    s = str(p.resolve())
    if len(s) >= 2 and s[1] == ":":
        return f"/mnt/{s[0].lower()}{s[2:].replace(os.sep, '/')}"
    return s.replace(os.sep, "/")


def rasterize_svg(svg_path: Path, png_path: Path, size: int) -> None:
    if shutil.which("rsvg-convert"):
        cmd = ["rsvg-convert", "-w", str(size), "-h", str(size), str(svg_path), "-o", str(png_path)]
    elif shutil.which("wsl"):
        cmd = ["wsl", "-e", "rsvg-convert", "-w", str(size), "-h", str(size),
               to_wsl_path(svg_path), "-o", to_wsl_path(png_path)]
    else:
        raise RuntimeError("rsvg-convert introuvable")
    subprocess.run(cmd, check=True)


# ---------------------------------------------------------------------------
# 6. Encodeur PFF2 (.pf2) pour GRUB2 + auto-vérification binaire
# ---------------------------------------------------------------------------
def build_pff2(ttf_path: Path, font_name: str, family: str, weight: str,
               point_size: int, out_path: Path) -> None:
    font = ImageFont.truetype(str(ttf_path), point_size)
    ascent, descent = font.getmetrics()
    maxh = max(1, ascent + descent)

    codepoints = sorted(
        set(range(0x20, 0x7F))
        | set(range(0xA0, 0x100))
        | {0x2013, 0x2014, 0x2022, 0x2191, 0x2193, 0x21B5}
    )

    glyph_records: list[tuple[int, bytes]] = []
    maxw = 1
    for cp in codepoints:
        ch = chr(cp)
        adv = max(1, int(round(font.getlength(ch))))
        bbox = font.getbbox(ch, anchor="ls")
        if bbox is None or bbox[2] <= bbox[0] or bbox[3] <= bbox[1]:
            rec = struct.pack(">HHhhh", 0, 0, 0, 0, adv)
            glyph_records.append((cp, rec))
            maxw = max(maxw, adv)
            continue

        x0, y0, x1, y1 = bbox
        gw = x1 - x0
        gh = y1 - y0
        img = Image.new("L", (gw, gh), 0)
        d = ImageDraw.Draw(img)
        d.text((-x0, -y0), ch, font=font, fill=255, anchor="ls")
        bits = (np.asarray(img) >= 120).astype(np.uint8).ravel()

        n_bits = len(bits)
        pad = (-n_bits) % 8
        if pad:
            bits = np.concatenate([bits, np.zeros(pad, dtype=np.uint8)])
        packed = np.packbits(bits, bitorder="big").tobytes()

        offset_x = int(x0)
        offset_y = int(-y1)
        rec = struct.pack(">HHhhh", gw, gh, offset_x, offset_y, adv) + packed
        glyph_records.append((cp, rec))
        maxw = max(maxw, adv, gw)

    def chunk(tag: bytes, payload: bytes) -> bytes:
        return tag + struct.pack(">I", len(payload)) + payload

    header_chunks = b"".join([
        chunk(b"FILE", b"PFF2"),
        chunk(b"NAME", font_name.encode("ascii") + b"\x00"),
        chunk(b"FAMI", family.encode("ascii") + b"\x00"),
        chunk(b"WEIG", weight.encode("ascii") + b"\x00"),
        chunk(b"SLAN", b"normal\x00"),
        chunk(b"PTSZ", struct.pack(">H", point_size)),
        chunk(b"MAXW", struct.pack(">H", maxw)),
        chunk(b"MAXH", struct.pack(">H", maxh)),
        chunk(b"ASCE", struct.pack(">H", max(1, ascent))),
        chunk(b"DESC", struct.pack(">H", max(0, descent))),
    ])

    chix_len = len(glyph_records) * 9
    data_start = len(header_chunks) + 8 + chix_len + 8

    chix_entries = bytearray()
    data_blob = bytearray()
    cur_off = data_start
    for cp, rec in glyph_records:
        chix_entries.extend(struct.pack(">IBI", cp, 0, cur_off))
        data_blob.extend(rec)
        cur_off += len(rec)

    raw = header_chunks + chunk(b"CHIX", bytes(chix_entries)) + b"DATA" + struct.pack(">I", 0xFFFFFFFF) + bytes(data_blob)
    out_path.parent.mkdir(parents=True, exist_ok=True)
    out_path.write_bytes(raw)
    verify_pff2(out_path, font_name, len(glyph_records))


def verify_pff2(path: Path, expected_name: str, expected_count: int) -> None:
    b = path.read_bytes()
    pos = 0
    seen_name = None
    chix_entries = []
    while pos + 8 <= len(b):
        tag = b[pos:pos + 4]
        ln = struct.unpack(">I", b[pos + 4:pos + 8])[0]
        if tag == b"DATA":
            assert ln == 0xFFFFFFFF
            break
        payload = b[pos + 8:pos + 8 + ln]
        if tag == b"FILE":
            assert payload == b"PFF2"
        elif tag == b"NAME":
            seen_name = payload.rstrip(b"\x00").decode("ascii")
        elif tag == b"CHIX":
            assert ln % 9 == 0
            for k in range(0, ln, 9):
                cp, fl, off = struct.unpack(">IBI", payload[k:k + 9])
                chix_entries.append((cp, fl, off))
        pos += 8 + ln

    assert seen_name == expected_name
    assert len(chix_entries) == expected_count
    cps = [e[0] for e in chix_entries]
    assert cps == sorted(cps) and len(set(cps)) == len(cps)
    for cp, fl, off in chix_entries:
        assert fl == 0 and off + 10 <= len(b)
        gw, gh, _, _, _ = struct.unpack(">HHhhh", b[off:off + 10])
        bmp_len = (gw * gh + 7) // 8
        assert off + 10 + bmp_len <= len(b)


# ---------------------------------------------------------------------------
# 7. Planches d'aperçu visuel
# ---------------------------------------------------------------------------
def draw_9slice(canvas: Image.Image, src_dir: Path, prefix: str, x: int, y: int, w: int, h: int) -> None:
    parts = {p: Image.open(src_dir / f"{prefix}_{p}.png").convert("RGBA")
             for p in ("nw", "n", "ne", "w", "c", "e", "sw", "s", "se")
             if (src_dir / f"{prefix}_{p}.png").exists()}
    bw, bh = parts["w"].width, parts["n"].height if "n" in parts else 0
    iw = max(1, w - 2 * bw)
    ih = max(1, h - 2 * bh)
    layer = Image.new("RGBA", (w, h), (0, 0, 0, 0))
    if bh:
        layer.paste(parts["nw"], (0, 0))
        layer.paste(parts["n"].resize((iw, bh), Image.Resampling.BILINEAR), (bw, 0))
        layer.paste(parts["ne"], (bw + iw, 0))
        layer.paste(parts["sw"], (0, bh + ih))
        layer.paste(parts["s"].resize((iw, bh), Image.Resampling.BILINEAR), (bw, bh + ih))
        layer.paste(parts["se"], (bw + iw, bh + ih))
    layer.paste(parts["w"].resize((bw, ih), Image.Resampling.BILINEAR), (0, bh))
    layer.paste(parts["c"].resize((iw, ih), Image.Resampling.BILINEAR), (bw, bh))
    layer.paste(parts["e"].resize((bw, ih), Image.Resampling.BILINEAR), (bw + iw, bh))
    canvas.alpha_composite(layer, (x, y))


GRUB_LOGO_SIZE = (480, 290)


def make_grub_logo(emblem: Image.Image, cfg: dict) -> Image.Image:
    """En-tête du menu GRUB : emblème et nom dans une seule image.

    Sous Secure Boot, GRUB ignore les polices du thème : un nom écrit en texte y serait minuscule.
    """
    w, h = GRUB_LOGO_SIZE
    img = Image.new("RGBA", (w, h), (0, 0, 0, 0))
    animal = emblem.crop(emblem.getchannel("A").point(lambda a: 255 if a > 16 else 0).getbbox())
    animal = ImageOps.contain(animal, (340, 186), Image.Resampling.LANCZOS)
    img.alpha_composite(animal, ((w - animal.width) // 2, 186 - animal.height))

    draw = ImageDraw.Draw(img)
    titre = ImageFont.truetype(str(FONTS_DIR / "DejaVuSans-Bold.ttf"), 52)
    accent = tuple(int(a * 0.6 + b * 0.4) for a, b in zip(hex_rgb(cfg["accent"]), hex_rgb(cfg["rim_tint"])))
    gauche = draw.textlength("Gul", font=titre)
    x = (w - gauche - draw.textlength("OS", font=titre)) / 2
    draw.text((x, 224), "Gul", font=titre, fill=(246, 248, 252, 255), anchor="lm")
    draw.text((x + gauche, 224), "OS", font=titre, fill=accent + (255,), anchor="lm")
    nom, espace = cfg["tagline"].upper(), 8
    if nom:
        police = ImageFont.truetype(str(FONTS_DIR / "DejaVuSans-Bold.ttf"), 26)
        x = (w - sum(draw.textlength(c, font=police) for c in nom) - espace * (len(nom) - 1)) / 2
        for c in nom:
            draw.text((x, 271), c, font=police, fill=accent + (255,), anchor="lm")
            x += draw.textlength(c, font=police) + espace
    return img


def render_grub_image(edition: str, width: int, height: int) -> Image.Image:
    ed_dir = EDITIONS_DIR / edition
    cfg = EDITIONS[edition]
    bg_name = "grub-bg.png" if width >= 1200 else "grub-bg-800x600.png"
    bg = Image.open(ed_dir / bg_name).convert("RGBA").resize((width, height), Image.Resampling.LANCZOS)

    # Mêmes cotes que branding/grub/theme/theme.txt.in.
    f_hint = ImageFont.truetype(str(FONTS_DIR / "DejaVuSans.ttf"), 14)
    f_item = ImageFont.truetype(str(FONTS_DIR / "DejaVuSans.ttf"), 16)
    f_sel = ImageFont.truetype(str(FONTS_DIR / "DejaVuSans-Bold.ttf"), 16)
    logo_y = int(height * 0.03)
    menu_x, menu_w = int(width * 0.18), int(width * 0.64)
    menu_y = logo_y + 306
    menu_h = int(height * 0.82) - menu_y
    item_h, item_sp = 42, 6
    prog_x, prog_w = int(width * 0.26), int(width * 0.48)
    prog_y, prog_h = int(height * 0.84), 22
    help_y = height - 38

    logo = Image.open(ed_dir / "grub-logo.png").convert("RGBA")
    bg.alpha_composite(logo, ((width - logo.width) // 2, logo_y))
    draw = ImageDraw.Draw(bg)

    ed_grub = ed_dir / "grub"
    draw_9slice(bg, ed_grub, "menu", menu_x, menu_y, menu_w, menu_h)
    entries = [
        (f"gulos-{edition}", f"{cfg['name']} - Français", True),
        (f"gulos-{edition}", f"{cfg['name']} - English", False),
        ("gulos-safe", f"{cfg['name']} - Affichage minimal / Safe graphics", False),
        ("tools", "Outils / Tools", False),
    ]
    if edition == "master":
        entries = [
            ("gulos-kit", "GulOS Kit (Minimaliste)", True),
            ("gulos-den", "GulOS Den (Généraliste)", False),
            ("gulos-frenzy", "GulOS Frenzy (Jeu)", False),
            ("gulos-hunter", "GulOS Hunter (Forensic)", False),
            ("gulos-ghost", "GulOS Ghost (Anonyme)", False),
            ("tools", "Outils / Tools", False),
        ]

    pad_x, pad_y = 16, 14
    cur_y = menu_y + pad_y
    ed_icons_dir = ed_grub / "icons"
    for icon_name, label, is_sel in entries:
        iw = menu_w - 2 * pad_x
        if is_sel:
            draw_9slice(bg, ed_grub, "select", menu_x + pad_x, cur_y, iw, item_h)
        ic_path = ed_icons_dir / f"{icon_name}.png"
        if not ic_path.exists():
            ic_path = GRUB_ICONS_DIR / f"{icon_name}.png"
        if not ic_path.exists():
            ic_path = GRUB_ICONS_DIR / "gulos.png"
        ic = Image.open(ic_path).convert("RGBA")
        bg.alpha_composite(ic, (menu_x + pad_x + 16, cur_y + (item_h - ic.height) // 2))
        font_use = f_sel if is_sel else f_item
        col = (255, 255, 255, 255) if is_sel else (196, 204, 218, 242)
        draw.text((menu_x + pad_x + 16 + ic.width + 14, cur_y + (item_h - 17) // 2), label, font=font_use, fill=col)
        cur_y += item_h + item_sp

    draw_9slice(bg, GRUB_THEME_DIR, "scrollbar_thumb", menu_x + menu_w - 14, menu_y + 18, 8, 74)
    draw_9slice(bg, GRUB_THEME_DIR, "progress_frame", prog_x, prog_y, prog_w, prog_h)
    draw_9slice(bg, ed_grub, "progress_highlight", prog_x + 2, prog_y + 2, int(prog_w * 0.62), prog_h - 4)
    p_txt = "Démarrage automatique dans 5 s"
    pw_txt = draw.textlength(p_txt, font=f_hint)
    draw.text((width / 2 - pw_txt / 2, prog_y + (prog_h - 15) // 2), p_txt, font=f_hint, fill=(255, 255, 255, 255))

    help_txt = "↑↓ Choisir  ·  Entrée Démarrer  ·  e Éditer  ·  c Console"
    hw_txt = draw.textlength(help_txt, font=f_hint)
    draw.text((width / 2 - hw_txt / 2, help_y), help_txt, font=f_hint, fill=hex_rgb(cfg["rim_tint"]) + (205,))
    return bg.convert("RGB")


def build_contact_sheets() -> None:
    PREVIEWS_DIR.mkdir(parents=True, exist_ok=True)
    order = ["den", "frenzy", "hunter", "ghost", "kit", "master", "burrow"]
    titles = {
        "den": ("DEN", "Bleu royal & Or ambré"),
        "frenzy": ("FRENZY", "Pourpre & Orange"),
        "hunter": ("HUNTER", "Cobalt & Cyan"),
        "ghost": ("GHOST", "Indigo & Violet"),
        "kit": ("KIT", "Forêt & Émeraude"),
        "master": ("MASTER", "Cosmique & Or impérial"),
        "burrow": ("BURROW", "Ardoise & Cuivre"),
    }

    # 2 rangées centrées : 4 cartes en haut, 3 cartes centrées en bas
    row_layouts = [(0, 4), (4, 3)]

    cw, ch = 360, 420
    sheet_w = 4 * cw + 60
    sheet_h = 2 * ch + 70
    sheet = Image.new("RGB", (sheet_w, sheet_h), hex_rgb("#07080D"))
    sd = ImageDraw.Draw(sheet)
    f_lbl = ImageFont.truetype(str(FONTS_DIR / "DejaVuSans-Bold.ttf"), 18)
    f_hex = ImageFont.truetype(str(FONTS_DIR / "DejaVuSansMono.ttf"), 13)

    for row_idx, (start, count) in enumerate(row_layouts):
        row_w = count * cw
        x_offset = (sheet_w - row_w) // 2
        y0 = 35 + row_idx * ch
        for c, ed in enumerate(order[start:start + count]):
            x0 = x_offset + c * cw
            col_hex = EDITIONS[ed]["accent"]
            card_bg = hex_rgb(EDITIONS[ed]["bg_base"])
            card_bg = (min(255, card_bg[0] + 10), min(255, card_bg[1] + 10), min(255, card_bg[2] + 12))
            sd.rounded_rectangle([x0 + 10, y0 + 10, x0 + cw - 10, y0 + ch - 10],
                                 radius=16, fill=card_bg, outline=hex_rgb(EDITIONS[ed]["bg_high"]), width=2)
            logo = Image.open(EDITIONS_DIR / ed / "logo.png").convert("RGBA").resize((304, 304), Image.Resampling.LANCZOS)
            sheet.paste(logo, (x0 + (cw - 304) // 2, y0 + 12), logo)
            t_main, t_tone = titles[ed]
            tw = sd.textlength(t_main, font=f_lbl)
            sd.text((x0 + cw / 2 - tw / 2, y0 + 318), t_main, font=f_lbl, fill=hex_rgb("#F8FAFC"))
            sub_txt = f"{t_tone} · {col_hex}"
            hw = sd.textlength(sub_txt, font=f_hex)
            px = x0 + cw / 2 - (18 + 8 + hw) / 2
            sd.rounded_rectangle([px, y0 + 352, px + 18, y0 + 366], radius=3, fill=hex_rgb(col_hex))
            sd.text((px + 26, y0 + 351), sub_txt, font=f_hex, fill=hex_rgb("#B6C0D0"))
    sheet.save(PREVIEWS_DIR / "carcajou-variants.png", optimize=True)

    # Planche complète des 7 icônes de têtes avec rappel miniature du logo entier correspondant
    isheet = Image.new("RGB", (sheet_w, sheet_h), hex_rgb("#07080D"))
    isd = ImageDraw.Draw(isheet)
    for row_idx, (start, count) in enumerate(row_layouts):
        row_w = count * cw
        x_offset = (sheet_w - row_w) // 2
        y0 = 35 + row_idx * ch
        for c, ed in enumerate(order[start:start + count]):
            x0 = x_offset + c * cw
            col_hex = EDITIONS[ed]["accent"]
            card_bg = hex_rgb(EDITIONS[ed]["bg_base"])
            card_bg = (min(255, card_bg[0] + 10), min(255, card_bg[1] + 10), min(255, card_bg[2] + 12))
            isd.rounded_rectangle([x0 + 10, y0 + 10, x0 + cw - 10, y0 + ch - 10],
                                  radius=16, fill=card_bg, outline=hex_rgb(EDITIONS[ed]["bg_high"]), width=2)
            icon_im = Image.open(EDITIONS_DIR / ed / "icon.png").convert("RGBA").resize((252, 252), Image.Resampling.LANCZOS)
            isheet.paste(icon_im, (x0 + (cw - 252) // 2, y0 + 34), icon_im)
            # Mini-aperçu du nouveau logo entier en haut à droite pour comparer les couleurs
            rx, ry, rsz = x0 + cw - 86, y0 + 22, 64
            isd.rounded_rectangle([rx - 4, ry - 4, rx + rsz + 4, ry + rsz + 4],
                                  radius=10, fill=hex_rgb("#07080D"), outline=hex_rgb(EDITIONS[ed]["bg_high"]), width=1)
            ref_logo = Image.open(EDITIONS_DIR / ed / "logo.png").convert("RGBA")
            ref_logo.thumbnail((rsz, rsz), Image.Resampling.LANCZOS)
            isheet.paste(ref_logo, (rx + (rsz - ref_logo.width) // 2, ry + (rsz - ref_logo.height) // 2), ref_logo)
            t_main, t_tone = titles[ed]
            tw = isd.textlength(t_main, font=f_lbl)
            isd.text((x0 + cw / 2 - tw / 2, y0 + 318), t_main, font=f_lbl, fill=hex_rgb("#F8FAFC"))
            sub_txt = f"{t_tone} · {col_hex}"
            hw = isd.textlength(sub_txt, font=f_hex)
            px = x0 + cw / 2 - (18 + 8 + hw) / 2
            isd.rounded_rectangle([px, y0 + 352, px + 18, y0 + 366], radius=3, fill=hex_rgb(col_hex))
            isd.text((px + 26, y0 + 351), sub_txt, font=f_hex, fill=hex_rgb("#B6C0D0"))
    isheet.save(PREVIEWS_DIR / "icones-variants.png", optimize=True)

    tw_wp, th_wp = 520, 293
    gap = 12
    gw = 4 * tw_wp + 5 * gap
    gh = 2 * th_wp + 3 * gap
    grid = Image.new("RGB", (gw, gh), hex_rgb("#06070A"))
    grub_grid = Image.new("RGB", (gw, gh), hex_rgb("#06070A"))
    for row_idx, (start, count) in enumerate(row_layouts):
        row_w = count * tw_wp + (count - 1) * gap
        x_offset = (gw - row_w) // 2
        y0 = gap + row_idx * (th_wp + gap)
        for c, ed in enumerate(order[start:start + count]):
            x0 = x_offset + c * (tw_wp + gap)
            wp = Image.open(EDITIONS_DIR / ed / "wallpaper.png").resize((tw_wp, th_wp), Image.Resampling.LANCZOS)
            grid.paste(wp, (x0, y0))
            g_img = render_grub_image(ed, 1920, 1080).resize((tw_wp, th_wp), Image.Resampling.LANCZOS)
            grub_grid.paste(g_img, (x0, y0))
    grid.save(PREVIEWS_DIR / "wallpapers-grid.png", optimize=True)
    grub_grid.save(PREVIEWS_DIR / "grub-variants-grid.png", optimize=True)
    build_multires_preview()

    render_grub_image("frenzy", 1920, 1080).save(PREVIEWS_DIR / "grub-preview-1080p.png", optimize=True)
    render_grub_image("hunter", 800, 600).save(PREVIEWS_DIR / "grub-preview-800x600.png", optimize=True)


def main() -> None:
    parser = argparse.ArgumentParser(description="Générateur d'identité visuelle GulOS.")
    parser.add_argument(
        "--wallpapers-only",
        action="store_true",
        help="Génère uniquement les fonds d'écran multi-résolutions (sans rsvg-convert ni GRUB).",
    )
    args = parser.parse_args()

    if args.wallpapers_only:
        PREVIEWS_DIR.mkdir(parents=True, exist_ok=True)
        for ed in EDITIONS:
            print(f"[branding] Génération multi-résolutions pour {ed}...")
            save_multires_wallpapers(ed)
        dst_base_wp = BRANDING / "wallpapers"
        shutil.rmtree(dst_base_wp, ignore_errors=True)
        shutil.copytree(EDITIONS_DIR / "base" / "wallpapers", dst_base_wp)
        print("[branding] Génération aperçu wallpapers-resolutions.png...")
        build_multires_preview()
        print("[branding] Terminé (multi-résolutions).")
        return

    shutil.rmtree(GRUB_THEME_DIR / "fonts", ignore_errors=True)
    for d in (LOGOS_DIR, EDITIONS_DIR, GRUB_THEME_DIR, GRUB_ICONS_SRC, GRUB_ICONS_DIR, GRUB_FONTS_DIR, PREVIEWS_DIR):
        d.mkdir(parents=True, exist_ok=True)

    build_pff2(FONTS_DIR / "DejaVuSans.ttf", "DejaVu Sans Regular 14", "DejaVu Sans", "normal", 14,
               GRUB_FONTS_DIR / "dejavu_sans_regular_14.pf2")
    build_pff2(FONTS_DIR / "DejaVuSans.ttf", "DejaVu Sans Regular 16", "DejaVu Sans", "normal", 16,
               GRUB_FONTS_DIR / "dejavu_sans_regular_16.pf2")
    build_pff2(FONTS_DIR / "DejaVuSans-Bold.ttf", "DejaVu Sans Bold 16", "DejaVu Sans", "bold", 16,
               GRUB_FONTS_DIR / "dejavu_sans_bold_16.pf2")
    build_pff2(FONTS_DIR / "DejaVuSans-Bold.ttf", "DejaVu Sans Bold 24", "DejaVu Sans", "bold", 24,
               GRUB_FONTS_DIR / "dejavu_sans_bold_24.pf2")

    generate_9slice_theme_assets(GRUB_THEME_DIR, EDITIONS["base"], include_shared=True)

    for name, svg_tpl in ICON_SVGS.items():
        svg_p = GRUB_ICONS_SRC / f"{name}.svg"
        svg_p.write_text(svg_tpl.replace("#ACCENT#", EDITIONS["base"]["accent"]) + "\n",
                         encoding="utf-8", newline="\n")
        rasterize_svg(svg_p, GRUB_ICONS_DIR / f"{name}.png", 28)

    cut_cache: dict[tuple[str, str], Image.Image] = {}

    for ed, cfg in EDITIONS.items():
        cache_key = (cfg["raw"], cfg["key"])
        if cache_key not in cut_cache:
            print(f"[branding] Détourage ({cfg['key']}) {cfg['raw']}...")
            cut_cache[cache_key] = cutout_chromakey(RAW_DIR / cfg["raw"], cfg["key"])
        emblem = cut_cache[cache_key].copy()

        if cfg["recolor"]:
            emblem = recolor_fur(emblem, cfg["recolor"])

        emblem.save(LOGOS_DIR / f"{ed}.png", optimize=True)

        ed_dir = EDITIONS_DIR / ed
        ed_dir.mkdir(parents=True, exist_ok=True)
        logo_512 = emblem.resize((512, 512), Image.Resampling.LANCZOS)
        logo_512.save(ed_dir / "logo.png", optimize=True)
        emblem.resize((96, 96), Image.Resampling.LANCZOS).save(ed_dir / "watermark.png", optimize=True)
        make_grub_logo(emblem, cfg).save(ed_dir / "grub-logo.png", optimize=True)
        # Petites tailles : premier logo (tête de trois quarts), l'animal entier y devient illisible.
        shutil.copy2(RAW_DIR / "icones" / f"{ed}.png", ed_dir / "icon.png")
        icon = Image.open(ed_dir / "icon.png").convert("RGBA")
        icon_28 = icon.resize((28, 28), Image.Resampling.LANCZOS)
        icon_28.save(ed_dir / "icon-28.png", optimize=True)
        icon_28.save(GRUB_ICONS_DIR / f"gulos-{ed}.png", optimize=True)
        if ed == "base":
            icon_28.save(GRUB_ICONS_DIR / "gulos.png", optimize=True)

        (ed_dir / "logo.svg").write_text(make_svg_wrapper(logo_512, 512, 512), encoding="utf-8", newline="\n")

        print(f"[branding] Génération fonds d'écran & GRUB pour {ed}...")
        wp, g1080, g800 = compose_wallpaper(ed, emblem)
        wp.save(ed_dir / "wallpaper.png", optimize=True)
        save_plain_wallpaper(ed)
        save_multires_wallpapers(ed)
        g1080.save(ed_dir / "grub-bg.png", optimize=True)
        g800.save(ed_dir / "grub-bg-800x600.png", optimize=True)
        (ed_dir / "wallpaper.svg").write_text(make_svg_wrapper(wp, 1920, 1080), encoding="utf-8", newline="\n")

        ed_grub = ed_dir / "grub"
        ed_grub_icons = ed_grub / "icons"
        ed_grub_icons.mkdir(parents=True, exist_ok=True)
        generate_9slice_theme_assets(ed_grub, cfg, include_shared=False)
        shutil.copy2(ed_dir / "grub-bg.png", ed_grub / "background.png")
        shutil.copy2(ed_dir / "grub-logo.png", ed_grub / "logo.png")
        for name, svg_tpl in ICON_SVGS.items():
            tmp_svg = ed_grub_icons / f".{name}.svg"
            tmp_svg.write_text(svg_tpl.replace("#ACCENT#", cfg["accent"]) + "\n", encoding="utf-8", newline="\n")
            rasterize_svg(tmp_svg, ed_grub_icons / f"{name}.png", 28)
            tmp_svg.unlink()

        theme_conf = f'ACCENT="{cfg["accent"]}"\nTAGLINE="{cfg["tagline"].upper()}"\n'
        # Teinte des fonds et couleur Papirus des dossiers : voir base/config/hooks/normal/0520-theme.hook.chroot
        theme_conf += f'NEUTRE="{cfg["neutre"]}"\nDOSSIERS="{cfg["dossiers"]}"\n'
        (ed_dir / "theme.conf").write_text(theme_conf, encoding="utf-8", newline="\n")

    shutil.copy2(EDITIONS_DIR / "base" / "logo.svg", BRANDING / "logo.svg")
    shutil.copy2(EDITIONS_DIR / "base" / "icon.png", BRANDING / "icon.png")
    shutil.copy2(EDITIONS_DIR / "base" / "wallpaper.svg", BRANDING / "wallpaper.svg")
    shutil.copy2(EDITIONS_DIR / "base" / "wallpaper-sans-logo.jpg", BRANDING / "wallpaper-sans-logo.jpg")
    dst_base_wp = BRANDING / "wallpapers"
    shutil.rmtree(dst_base_wp, ignore_errors=True)
    shutil.copytree(EDITIONS_DIR / "base" / "wallpapers", dst_base_wp)
    shutil.copy2(EDITIONS_DIR / "base" / "theme.conf", BRANDING / "theme.conf")
    shutil.copy2(EDITIONS_DIR / "base" / "grub-bg.png", GRUB_THEME_DIR / "background.png")
    shutil.copy2(EDITIONS_DIR / "base" / "grub-logo.png", GRUB_THEME_DIR / "logo.png")

    print("[branding] Génération des aperçus visuels...")
    build_contact_sheets()
    print("[branding] Terminé avec succès.")


if __name__ == "__main__":
    main()
