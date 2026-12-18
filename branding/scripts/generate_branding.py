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
        "key": "cobalt",
        "accent": "#F59E0B",
        "accent_bar": "#B87206",
        "tagline": "",
        "bg_base": "#070E1A",
        "bg_mid": "#102038",
        "bg_high": "#1B355C",
        "rim_tint": "#FDE68A",
        "glow_tint": "#F59E0B",
        "glow_strength": 0.24,
        "grain": 1.05,
        "recolor": {
            "shadow": "#0B1C36",
            "mid": "#1E4273",
            "high": "#3B6CA8",
            "white": "#FFFBEB",
            "accent_boost": "#F59E0B",
        },
    },
    "den": {
        "name": "GulOS Den",
        "raw": "den.jpg",
        "key": "cobalt",
        "accent": "#F59E0B",
        "accent_bar": "#B87206",
        "tagline": "Den",
        "bg_base": "#070E1A",
        "bg_mid": "#102038",
        "bg_high": "#1B355C",
        "rim_tint": "#FDE68A",
        "glow_tint": "#F59E0B",
        "glow_strength": 0.24,
        "grain": 1.05,
        "recolor": {
            "shadow": "#0B1C36",
            "mid": "#1E4273",
            "high": "#3B6CA8",
            "white": "#FFFBEB",
            "accent_boost": "#F59E0B",
        },
    },
    "frenzy": {
        "name": "GulOS Frenzy",
        "raw": "frenzy.jpg",
        "key": "cobalt",
        "accent": "#FF5A00",
        "accent_bar": "#C94100",
        "tagline": "Frenzy",
        "bg_base": "#10060B",
        "bg_mid": "#1D0B14",
        "bg_high": "#311322",
        "rim_tint": "#FFB88A",
        "glow_tint": "#FF5A00",
        "glow_strength": 0.28,
        "grain": 1.05,
        "recolor": {
            "shadow": "#180710",
            "mid": "#421426",
            "high": "#75243A",
            "white": "#FFF4E8",
            "accent_boost": "#FF5A00",
        },
    },
    "hunter": {
        "name": "GulOS Hunter",
        "raw": "hunter.jpg",
        "key": "cobalt",
        "accent": "#00E5FF",
        "accent_bar": "#008FA3",
        "tagline": "Hunter",
        "bg_base": "#040C18",
        "bg_mid": "#0A1B33",
        "bg_high": "#123059",
        "rim_tint": "#8CEBFF",
        "glow_tint": "#00E5FF",
        "glow_strength": 0.25,
        "grain": 1.05,
        "recolor": {
            "shadow": "#071733",
            "mid": "#133C75",
            "high": "#276AB0",
            "white": "#F0FAFF",
            "accent_boost": "#00E5FF",
        },
    },
    "ghost": {
        "name": "GulOS Ghost",
        "raw": "ghost.jpg",
        "key": "cobalt",
        "accent": "#8B5CF6",
        "accent_bar": "#6333CC",
        "tagline": "Ghost",
        "bg_base": "#090514",
        "bg_mid": "#150C2B",
        "bg_high": "#26164D",
        "rim_tint": "#D4C6FF",
        "glow_tint": "#D946EF",
        "glow_strength": 0.24,
        "grain": 1.10,
        "recolor": {
            "shadow": "#110726",
            "mid": "#34166E",
            "high": "#6331B5",
            "white": "#E6DEFF",
            "accent_boost": "#A855F7",
        },
    },
    "kit": {
        "name": "GulOS Kit",
        "raw": "kit.jpg",
        "key": "cobalt",
        "accent": "#10B981",
        "accent_bar": "#0B825B",
        "tagline": "Kit",
        "bg_base": "#04100C",
        "bg_mid": "#0A211A",
        "bg_high": "#12382C",
        "rim_tint": "#A7F3D0",
        "glow_tint": "#2DD4BF",
        "glow_strength": 0.23,
        "grain": 0.90,
        "recolor": {
            "shadow": "#06362A",
            "mid": "#0D6E55",
            "high": "#1CB88E",
            "white": "#F0FDF4",
            "accent_boost": "#2DD4BF",
        },
    },
    "master": {
        "name": "GulOS Master",
        "raw": "master_edition.jpg",
        "key": "cobalt",
        "accent": "#FACC15",
        "accent_bar": "#B58E09",
        "tagline": "Master",
        "bg_base": "#070917",
        "bg_mid": "#111530",
        "bg_high": "#1E244F",
        "rim_tint": "#F1F5F9",
        "glow_tint": "#FACC15",
        "glow_strength": 0.24,
        "grain": 1.05,
        "recolor": {
            "shadow": "#111538",
            "mid": "#262D66",
            "high": "#4B56A8",
            "white": "#F8FAFC",
            "accent_boost": "#FACC15",
        },
    },
}


# ---------------------------------------------------------------------------
# 1. Détourage chroma-key chirurgical
# ---------------------------------------------------------------------------
def cutout_chromakey(src_path: Path, key_mode: str = "cobalt") -> Image.Image:
    """Détoure proprement le fond bleu cobalt (#0044FF) et normalise dans un carré 1024x1024."""
    img = Image.open(src_path).convert("RGB")
    arr = np.asarray(img, dtype=np.float32)
    h, w, _ = arr.shape
    r, g, b = arr[:, :, 0], arr[:, :, 1], arr[:, :, 2]

    if key_mode != "cobalt":
        raise ValueError(f"Mode chroma-key non supporté : {key_mode}")

    excess = b - np.maximum(r, g)
    bg_candidate = (r < 55.0) & (g < 120.0) & (b > 170.0) & (excess > 70.0)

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

    alpha = np.where(visited, 0.0, 255.0).astype(np.float32)

    bg_img = Image.fromarray((visited * 255).astype(np.uint8))
    dilated_1 = np.asarray(bg_img.filter(ImageFilter.MaxFilter(3))) > 0
    dilated_2 = np.asarray(bg_img.filter(ImageFilter.MaxFilter(5))) > 0
    edge_band = dilated_2 & ~visited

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

    rgba = np.stack([r_clean, g_clean, b_clean, alpha], axis=-1)
    out = Image.fromarray(np.clip(np.round(rgba), 0, 255).astype(np.uint8), "RGBA")

    mask = out.getchannel("A").point(lambda p: 255 if p > 16 else 0)
    bbox = mask.getbbox()
    if not bbox:
        raise RuntimeError(f"Détourage vide pour {src_path}")
    cropped = out.crop(bbox)
    cw, ch = cropped.size
    canvas_size = 1024
    target = int(canvas_size * 0.80)
    scale = min(target / cw, target / ch)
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


def compose_wallpaper(edition: str, logo_rgba: Image.Image) -> tuple[Image.Image, Image.Image, Image.Image]:
    cfg = EDITIONS[edition]
    base_field = load_edition_backdrop(edition, 1920, 1080, cfg=cfg, center_dim=0.0, hero_dim=True)
    wp = base_field.convert("RGBA")

    cx = 1310
    logo_size = 286
    logo_y = 172

    c_bg = hex_rgb(cfg["bg_base"])
    shadow_layer = Image.new("RGBA", wp.size, (0, 0, 0, 0))
    sd = ImageDraw.Draw(shadow_layer)
    sd.ellipse([cx - 210, logo_y - 26, cx + 210, logo_y + logo_size + 55], fill=c_bg + (185,))
    sd.ellipse([cx - 250, 460, cx + 250, 710], fill=c_bg + (165,))
    shadow_layer = shadow_layer.filter(ImageFilter.GaussianBlur(46))
    wp.alpha_composite(shadow_layer)

    logo_scaled = logo_rgba.resize((logo_size, logo_size), Image.Resampling.LANCZOS)
    wp.alpha_composite(logo_scaled, (cx - logo_size // 2, logo_y))

    overlay = Image.new("RGBA", wp.size, (0, 0, 0, 0))
    draw = ImageDraw.Draw(overlay)

    f_bold = ImageFont.truetype(str(FONTS_DIR / "DejaVuSans-Bold.ttf"), 104)
    f_ed = ImageFont.truetype(str(FONTS_DIR / "DejaVuSans-Bold.ttf"), 32)

    txt_left = "Gul"
    txt_right = "OS"
    w_left = draw.textlength(txt_left, font=f_bold)
    w_right = draw.textlength(txt_right, font=f_bold)
    total_w = w_left + w_right
    tx = cx - total_w / 2.0
    ty = 480

    draw.text((tx, ty + 3), txt_left + txt_right, font=f_bold, fill=c_bg + (210,))
    draw.text((tx, ty), txt_left, font=f_bold, fill=(248, 250, 252, 255))
    draw.text((tx + w_left, ty), txt_right, font=f_bold, fill=hex_rgb(cfg["rim_tint"]) + (252,))

    line_y = 608
    rule_w = max(440, int(total_w) + 72)
    rx0 = cx - rule_w // 2
    rx1 = cx + rule_w // 2
    acc_rgba = hex_rgb(cfg["accent"]) + (255,)
    draw.rectangle([rx0, line_y, rx0 + 96, line_y + 4], fill=acc_rgba)
    draw.rectangle([rx0 + 102, line_y + 1, rx1, line_y + 3], fill=hex_rgb(cfg["rim_tint"]) + (165,))

    # Affiche simplement le nom de la distribution (Den, Frenzy, Hunter, Ghost, Kit, Master)
    if cfg["tagline"]:
        ed_txt = cfg["tagline"].upper()
        sub_y = 634
        tracking = 11.0
        chars = list(ed_txt)
        widths = [draw.textlength(c, font=f_ed) for c in chars]
        ed_total_w = sum(widths) + tracking * max(0, len(chars) - 1)
        cur_x = cx - ed_total_w / 2.0
        col = hex_rgb(cfg["rim_tint"]) + (250,)
        for idx, ch in enumerate(chars):
            draw.text((cur_x, sub_y + 2), ch, font=f_ed, fill=c_bg + (195,))
            draw.text((cur_x, sub_y), ch, font=f_ed, fill=col)
            cur_x += widths[idx] + tracking

    wp.alpha_composite(overlay)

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


def render_grub_image(edition: str, width: int, height: int) -> Image.Image:
    ed_dir = EDITIONS_DIR / edition
    cfg = EDITIONS[edition]
    bg_name = "grub-bg.png" if width >= 1200 else "grub-bg-800x600.png"
    bg = Image.open(ed_dir / bg_name).convert("RGBA").resize((width, height), Image.Resampling.LANCZOS)

    if height >= 900:
        logo_sz = 112
        logo_y = int(height * 0.06)
        f_title = ImageFont.truetype(str(FONTS_DIR / "DejaVuSans-Bold.ttf"), 24)
        f_sub = ImageFont.truetype(str(FONTS_DIR / "DejaVuSans-Bold.ttf"), 16)
        f_hint = ImageFont.truetype(str(FONTS_DIR / "DejaVuSans.ttf"), 14)
        f_item = ImageFont.truetype(str(FONTS_DIR / "DejaVuSans.ttf"), 16)
        f_sel = ImageFont.truetype(str(FONTS_DIR / "DejaVuSans-Bold.ttf"), 16)
        title_y = logo_y + logo_sz + 8
        sub_y = title_y + 32
        menu_x = int(width * 0.18)
        menu_w = int(width * 0.64)
        menu_y = int(height * 0.35)
        menu_h = int(height * 0.45)
        item_h = 42
        item_sp = 6
        prog_x = int(width * 0.26)
        prog_w = int(width * 0.48)
        prog_y = int(height * 0.84)
        prog_h = 22
        help_y = height - 38
    else:
        logo_sz = 88
        logo_y = int(height * 0.05)
        f_title = ImageFont.truetype(str(FONTS_DIR / "DejaVuSans-Bold.ttf"), 22)
        f_sub = ImageFont.truetype(str(FONTS_DIR / "DejaVuSans-Bold.ttf"), 15)
        f_hint = ImageFont.truetype(str(FONTS_DIR / "DejaVuSans.ttf"), 13)
        f_item = ImageFont.truetype(str(FONTS_DIR / "DejaVuSans.ttf"), 15)
        f_sel = ImageFont.truetype(str(FONTS_DIR / "DejaVuSans-Bold.ttf"), 15)
        title_y = logo_y + logo_sz + 6
        sub_y = title_y + 28
        menu_x = int(width * 0.11)
        menu_w = int(width * 0.78)
        menu_y = int(height * 0.35)
        menu_h = int(height * 0.45)
        item_h = 40
        item_sp = 5
        prog_x = int(width * 0.21)
        prog_w = int(width * 0.58)
        prog_y = int(height * 0.84)
        prog_h = 20
        help_y = height - 34

    logo = Image.open(ed_dir / "grub-logo.png").convert("RGBA").resize((logo_sz, logo_sz), Image.Resampling.LANCZOS)
    bg.alpha_composite(logo, (width // 2 - logo_sz // 2, logo_y))

    draw = ImageDraw.Draw(bg)
    tw = draw.textlength("GulOS", font=f_title)
    draw.text((width / 2 - tw / 2, title_y), "GulOS", font=f_title, fill=(246, 248, 252, 255))
    ed_lbl = cfg["tagline"].upper()
    if ed_lbl:
        sw = draw.textlength(ed_lbl, font=f_sub)
        draw.text((width / 2 - sw / 2, sub_y), ed_lbl, font=f_sub, fill=hex_rgb(cfg["rim_tint"]) + (235,))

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
    order = ["den", "frenzy", "hunter", "ghost", "kit", "master"]
    titles = {
        "den": ("DEN", "Bleu royal & Or ambré"),
        "frenzy": ("FRENZY", "Pourpre & Orange"),
        "hunter": ("HUNTER", "Cobalt & Cyan"),
        "ghost": ("GHOST", "Indigo & Violet"),
        "kit": ("KIT", "Forêt & Émeraude"),
        "master": ("MASTER", "Cosmique & Or impérial"),
    }

    cw, ch = 380, 430
    cols, rows = 3, 2
    sheet = Image.new("RGB", (cols * cw + 60, rows * ch + 70), hex_rgb("#07080D"))
    sd = ImageDraw.Draw(sheet)
    f_lbl = ImageFont.truetype(str(FONTS_DIR / "DejaVuSans-Bold.ttf"), 18)
    f_hex = ImageFont.truetype(str(FONTS_DIR / "DejaVuSansMono.ttf"), 13)

    for idx, ed in enumerate(order):
        r, c = divmod(idx, cols)
        x0 = 30 + c * cw
        y0 = 35 + r * ch
        col_hex = EDITIONS[ed]["accent"]
        card_bg = hex_rgb(EDITIONS[ed]["bg_base"])
        card_bg = (min(255, card_bg[0] + 10), min(255, card_bg[1] + 10), min(255, card_bg[2] + 12))
        sd.rounded_rectangle([x0 + 10, y0 + 10, x0 + cw - 10, y0 + ch - 10],
                             radius=16, fill=card_bg, outline=hex_rgb(EDITIONS[ed]["bg_high"]), width=2)
        logo = Image.open(EDITIONS_DIR / ed / "logo.png").convert("RGBA").resize((278, 278), Image.Resampling.LANCZOS)
        sheet.paste(logo, (x0 + (cw - 278) // 2, y0 + 24), logo)
        t_main, t_tone = titles[ed]
        tw = sd.textlength(t_main, font=f_lbl)
        sd.text((x0 + cw / 2 - tw / 2, y0 + 324), t_main, font=f_lbl, fill=hex_rgb("#F8FAFC"))
        sub_txt = f"{t_tone} · {col_hex}"
        hw = sd.textlength(sub_txt, font=f_hex)
        px = x0 + cw / 2 - (18 + 8 + hw) / 2
        sd.rounded_rectangle([px, y0 + 358, px + 18, y0 + 372], radius=3, fill=hex_rgb(col_hex))
        sd.text((px + 26, y0 + 357), sub_txt, font=f_hex, fill=hex_rgb("#B6C0D0"))
    sheet.save(PREVIEWS_DIR / "carcajou-variants.png", optimize=True)

    tw_wp, th_wp = 640, 360
    grid = Image.new("RGB", (3 * tw_wp + 40, 2 * th_wp + 30), hex_rgb("#06070A"))
    for idx, ed in enumerate(order):
        r, c = divmod(idx, 3)
        wp = Image.open(EDITIONS_DIR / ed / "wallpaper.png").resize((tw_wp, th_wp), Image.Resampling.LANCZOS)
        grid.paste(wp, (10 + c * (tw_wp + 10), 10 + r * (th_wp + 10)))
    grid.save(PREVIEWS_DIR / "wallpapers-grid.png", optimize=True)

    grub_grid = Image.new("RGB", (3 * tw_wp + 40, 2 * th_wp + 30), hex_rgb("#06070A"))
    for idx, ed in enumerate(order):
        r, c = divmod(idx, 3)
        g_img = render_grub_image(ed, 1920, 1080).resize((tw_wp, th_wp), Image.Resampling.LANCZOS)
        grub_grid.paste(g_img, (10 + c * (tw_wp + 10), 10 + r * (th_wp + 10)))
    grub_grid.save(PREVIEWS_DIR / "grub-variants-grid.png", optimize=True)

    render_grub_image("frenzy", 1920, 1080).save(PREVIEWS_DIR / "grub-preview-1080p.png", optimize=True)
    render_grub_image("hunter", 800, 600).save(PREVIEWS_DIR / "grub-preview-800x600.png", optimize=True)


def main() -> None:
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
        emblem.resize((128, 128), Image.Resampling.LANCZOS).save(ed_dir / "grub-logo.png", optimize=True)
        icon_28 = emblem.resize((28, 28), Image.Resampling.LANCZOS)
        icon_28.save(ed_dir / "icon-28.png", optimize=True)
        icon_28.save(GRUB_ICONS_DIR / f"gulos-{ed}.png", optimize=True)
        if ed == "base":
            icon_28.save(GRUB_ICONS_DIR / "gulos.png", optimize=True)

        (ed_dir / "logo.svg").write_text(make_svg_wrapper(logo_512, 512, 512), encoding="utf-8", newline="\n")

        print(f"[branding] Génération fonds d'écran & GRUB pour {ed}...")
        wp, g1080, g800 = compose_wallpaper(ed, emblem)
        wp.save(ed_dir / "wallpaper.png", optimize=True)
        save_plain_wallpaper(ed)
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
        (ed_dir / "theme.conf").write_text(theme_conf, encoding="utf-8", newline="\n")

    shutil.copy2(EDITIONS_DIR / "base" / "logo.svg", BRANDING / "logo.svg")
    shutil.copy2(EDITIONS_DIR / "base" / "wallpaper.svg", BRANDING / "wallpaper.svg")
    shutil.copy2(EDITIONS_DIR / "base" / "wallpaper-sans-logo.jpg", BRANDING / "wallpaper-sans-logo.jpg")
    shutil.copy2(EDITIONS_DIR / "base" / "theme.conf", BRANDING / "theme.conf")
    shutil.copy2(EDITIONS_DIR / "base" / "grub-bg.png", GRUB_THEME_DIR / "background.png")
    shutil.copy2(EDITIONS_DIR / "base" / "grub-logo.png", GRUB_THEME_DIR / "logo.png")

    print("[branding] Génération des aperçus visuels...")
    build_contact_sheets()
    print("[branding] Terminé avec succès.")


if __name__ == "__main__":
    main()
