"""Genera el pixel art PROVISIONAL del juego.

Uso (desde la carpeta del proyecto):
    python3 tools/generar_sprites.py

Cada personaje es una hoja de 64x16 px con 4 cuadros de 16x16:
    0 = quieto, 1 = paso A, 2 = paso B, 3 = salto
Puedes reemplazar cualquier PNG de assets/sprites por tu propio dibujo
(respetando el tamaño) y el juego lo usará automáticamente.
"""
from pathlib import Path
import random

from PIL import Image, ImageDraw

RAIZ = Path(__file__).resolve().parent.parent
SPRITES = RAIZ / "assets" / "sprites"
CONTORNO = "#1b1428"


def hex_a_rgba(h):
    h = h.lstrip("#")
    return tuple(int(h[i:i + 2], 16) for i in (0, 2, 4)) + (255,)


def pintar(img, filas, paleta, dx=0, dy=0):
    for y, fila in enumerate(filas):
        fila = fila.ljust(16, ".")[:16]
        for x, c in enumerate(fila):
            if c == ".":
                continue
            color = CONTORNO if c == "k" else paleta[c]
            img.putpixel((dx + x, dy + y), hex_a_rgba(color))


# ---------------------------------------------------------------- personajes
# 14 filas de cuerpo (0-13) + 2 filas de patas (14-15) que cambian al caminar.
PATAS = {
    "quieto": ["....kffk.kffk...", "....kkkk.kkkk..."],
    "pasoA": ["...kffk...kffk..", "...kkkk...kkkk.."],
    "pasoB": [".....kffkffk....", ".....kkkkkkk...."],
    "salto": [".....kffkffk....", "................"],
}

PERSONAJES = {
    "conejito": {
        "paleta": {"w": "#f7f7fb", "s": "#c9c9d9", "p": "#f3a0b5", "r": "#e0242b", "f": "#f3d6de"},
        "cuerpo": [
            "....kk..kk......",
            "...kwpk.kwpk....",
            "...kwpk.kwpk....",
            "...kwpk.kwpk....",
            "...kwwkkkwwk....",
            "..kwwwwwwwwwk...",
            "..kwwwwwwwwwwk..",
            "..kwwwwwwwrrwk..",
            "..kwwwwwwwrrwwk.",
            "..kwpwwwwwwwwpk.",
            "...kwwwwwwwwwk..",
            "...kswwwwwwwsk..",
            "...kswwwwwwwsk..",
            "....kswwwwwsk...",
        ],
    },
    "pavito": {
        "paleta": {"h": "#e8b4a0", "o": "#f0a030", "r": "#d8342c", "b": "#7a4a2a",
                   "B": "#4a2c18", "y": "#d9a441", "f": "#f0a030"},
        "cuerpo": [
            "................",
            "..kkk....kkkk...",
            ".kyrrk..khhhhk..",
            "kyrryyk.khhhhhk.",
            "kyrryyk.khhkkhok",
            "kyyrryk.khhhhhrk",
            ".kyyrrkkbbhhhrk.",
            "..kyyBkbbbbbkk..",
            "..kBBbbbbbbbk...",
            "..kBBbbbbbbbk...",
            "...kBbbbbbbk....",
            "...kBbbbbbbk....",
            "....kBbbbbk.....",
            ".....kkkkk......",
        ],
    },
    "tortugo": {
        "paleta": {"S": "#6b4423", "s": "#a0703a", "g": "#4e9a3a", "G": "#2f6b25",
                   "w": "#ffffff", "f": "#4e9a3a"},
        "cuerpo": [
            "................",
            "................",
            "................",
            "....kkkkk.......",
            "...kSsSsSk..kkk.",
            "..kSsSsSsSk.kggk",
            ".kSsSsSsSsSkgwkk",
            ".ksSsSsSsSskgggk",
            ".kkkkkkkkkkkggk.",
            "..kggggggggggk..",
            "..kgGggggggGgk..",
            "...kgggggggggk..",
            "....kgggggggk...",
            ".....kkkkkkk....",
        ],
    },
    "chivo": {
        "paleta": {"w": "#e6dcc8", "s": "#b8aa8c", "H": "#5a4a3a", "e": "#cdbfa5",
                   "b": "#3a2e26", "T": "#2b2b2b", "r": "#d8342c", "f": "#5a4a3a"},
        "cuerpo": [
            ".....kk..kk.....",
            "....kHHkkHHk....",
            "...kHk..kHk.....",
            "..kkkkkkkkkk....",
            ".kekwwwwwwwkek..",
            "..kwwwwwwwwwk...",
            "..kwwwwwwkwwk...",
            "..kwwwwwwwwwwk..",
            "...kwwwwwwwwsk..",
            "....kkwwwwbbk...",
            "...kTTTTkbbk....",
            "...kTTTTTkbk....",
            "...kTTrTTTTk....",
            "....kkkkkkk.....",
        ],
    },
    "cris": {
        "paleta": {"c": "#e8b07a", "h": "#3f7a3a", "H": "#2a4f26", "w": "#cfe8ff",
                   "g": "#8b5a2b", "G": "#5e3b1a", "f": "#5e3b1a"},
        "cuerpo": [
            "................",
            ".....kkkkk......",
            "....khhhhhk.....",
            "...khhhhhhhk....",
            ".kkHHHHHHHHHkk..",
            "..kcccccccccck..",
            "..kccccckkkkck..",
            "..kcccckwkwkck..",
            "..kccccckkkkck..",
            "...kcccccccck...",
            "...kgggggggk....",
            "..kcgggGgggck...",
            "...kgggggggk....",
            "....kkkkkkk.....",
        ],
    },
    "topo": {
        "paleta": {"m": "#5a4a5e", "l": "#7d6a82", "p": "#f2a7b5", "G": "#222222",
                   "w": "#bfe3ff", "f": "#f2a7b5"},
        "cuerpo": [
            "................",
            "................",
            ".....kkkkkk.....",
            "....kmmmmmmk....",
            "...kmmmmmmmmk...",
            "..kmmmmmmmmmmk..",
            "..kmmmGGGGGGmk..",
            "..kmmGwwGwwGmk..",
            "..kmmmGGGGGGmmpk",
            "..kmmmmmmmmmmpk.",
            "...kmlllllllmk..",
            "..pkmlllllllmkp.",
            "...kmlllllllmk..",
            "....kkkkkkkkk...",
        ],
    },
}


def generar_personajes():
    carpeta = SPRITES / "personajes"
    carpeta.mkdir(parents=True, exist_ok=True)
    for nombre, d in PERSONAJES.items():
        hoja = Image.new("RGBA", (64, 16), (0, 0, 0, 0))
        for i, pose in enumerate(["quieto", "pasoA", "pasoB", "salto"]):
            dy = -1 if pose == "salto" else 0
            cuerpo = d["cuerpo"][1:] + ["."] if dy else d["cuerpo"]
            pintar(hoja, cuerpo + PATAS[pose], d["paleta"], dx=i * 16)
        hoja.save(carpeta / f"{nombre}.png")


# ------------------------------------------------------------------ enemigo
def generar_enemigo():
    """'Trámite': una hoja de papeleo gruñona que camina (mira a la izquierda)."""
    paleta = {"w": "#fbfbf2", "s": "#d9d6c3", "l": "#8aa0c8", "r": "#d8342c", "f": "#3a3a4a"}
    cuerpo = [
        "................",
        "..kkkkkkkkk.....",
        "..kwwwwwwwwkk...",
        "..kwlllllwwsk...",
        "..kwwwwwwwwssk..",
        "..kkkwwkkwwwwk..",
        "..kwkkwwkkwwwk..",
        "..kwwwwwwwwwwk..",
        "..kwrrrrrrwwwk..",
        "..kwwwwwwwwwwk..",
        "..kwlllllllwwk..",
        "..kwwwwwwwwwwk..",
        "..kwlllllwwwwk..",
        "..kkkkkkkkkkkk..",
    ]
    hoja = Image.new("RGBA", (32, 16), (0, 0, 0, 0))
    patas = [["....kf....kf....", "...kk....kk....."], [".....kf..kf.....", ".....kk..kk....."]]
    for i in range(2):
        pintar(hoja, cuerpo + patas[i], paleta, dx=i * 16)
    hoja.save(SPRITES / "enemigo.png")


# ------------------------------------------------------------------- bloques
def generar_bloques():
    """0 = pasto, 1 = tierra blanda (se puede escarbar), 2 = suelo, 3 = plataforma."""
    rnd = random.Random(7)
    img = Image.new("RGBA", (64, 16), (0, 0, 0, 0))
    d = ImageDraw.Draw(img)

    def suelo(ox, base, oscuro, claro):
        d.rectangle([ox, 0, ox + 15, 15], fill=base)
        for _ in range(10):
            x, y = rnd.randrange(16), rnd.randrange(16)
            img.putpixel((ox + x, y), hex_a_rgba(oscuro))
        for _ in range(4):
            x, y = rnd.randrange(16), rnd.randrange(16)
            img.putpixel((ox + x, y), hex_a_rgba(claro))

    # pasto
    suelo(0, "#8b5a2b", "#6e4422", "#a36c38")
    d.rectangle([0, 0, 15, 3], fill="#5cb85c")
    d.line([0, 0, 15, 0], fill="#8fd16a")
    for x in range(0, 16, 3):
        d.point((x, 4), fill="#5cb85c")
    # tierra blanda: más clara, con piedritas y borde punteado
    suelo(16, "#c08a52", "#9a6a3a", "#d8a670")
    for x in range(0, 16, 2):
        d.point((16 + x, 0), fill="#7a5230")
        d.point((16 + x + 1, 15), fill="#7a5230")
    for y in range(0, 16, 2):
        d.point((16, y + 1), fill="#7a5230")
        d.point((31, y), fill="#7a5230")
    for (x, y) in [(4, 5), (10, 9), (6, 12)]:
        d.rectangle([16 + x, y, 16 + x + 1, y + 1], fill="#8c8c8c")
    # suelo interior
    suelo(32, "#7a4c24", "#5e3a1b", "#8b5a2b")
    # plataforma de madera (solo 5 px de alto)
    d.rectangle([48, 0, 63, 4], fill="#c98a4b")
    d.line([48, 0, 63, 0], fill="#e2a96a")
    d.line([48, 4, 63, 4], fill="#7a4a22")
    d.point((52, 2), fill="#7a4a22")
    d.point((59, 2), fill="#7a4a22")
    img.save(SPRITES / "bloques.png")


# -------------------------------------------------------------------- objetos
def generar_objetos():
    """items.png (8x8): 0 estrella, 1 corazón lleno, 2 corazón vacío."""
    img = Image.new("RGBA", (24, 8), (0, 0, 0, 0))
    estrella = ["...k....", "..kyk...", "kkkyykkk", "kyyyyyyk", ".kyyyyk.",
                ".kyykyk.", "kyk..kyk", "kk....kk"]
    corazon = [".kk.kk..", "krrkrrk.", "krwrrrk.", "krrrrrk.", ".krrrk..",
               "..krk...", "...k....", "........"]
    pintar(img, estrella, {"y": "#ffd23f"}, dx=0)
    pintar(img, corazon, {"r": "#e8384f", "w": "#ffb3c0"}, dx=8)
    pintar(img, corazon, {"r": "#4a3f55", "w": "#4a3f55"}, dx=16)
    img.save(SPRITES / "items.png")

    # proyectiles.png (8x8): 0 mirada, 1 corcho, 2 orbe, 3 tiza, 4 dado, 5 golpe
    img = Image.new("RGBA", (48, 8), (0, 0, 0, 0))
    formas = [
        (["........", "........", ".rrrrr..", "rRRRRRRr", "rRRRRRRr", ".rrrrr..", "........", "........"],
         {"r": "#e0242b", "R": "#ff8a8a"}),
        (["........", "........", "..kkkk..", ".kcCCck.", ".kcCCck.", "..kkkk..", "........", "........"],
         {"c": "#b07a45", "C": "#d9a670"}),
        (["..pppp..", ".pPPPPp.", "pPwwPPPp", "pPwPPPPp", "pPPPPPPp", "pPPPPPPp", ".pPPPPp.", "..pppp.."],
         {"p": "#7b3fe4", "P": "#b388ff", "w": "#ffffff"}),
        (["........", "........", "........", ".wwwwww.", ".wwwwwws", "........", "........", "........"],
         {"w": "#ffffff", "s": "#c9c9c9"}),
        (["kkkkkkk.", "kwwwwwk.", "kwkwwwk.", "kwwwwwk.", "kwwwkwk.", "kwwwwwk.", "kkkkkkk.", "........"],
         {"w": "#ffffff"}),
        (["...ww...", ".....w..", "......w.", "......w.", "......w.", "......w.", ".....w..", "...ww..."],
         {"w": "#ffffff"}),
    ]
    for i, (filas, pal) in enumerate(formas):
        pintar(img, filas, pal, dx=i * 8)
    img.save(SPRITES / "proyectiles.png")

    # meta.png (16x32): bandera de llegada
    img = Image.new("RGBA", (16, 32), (0, 0, 0, 0))
    d = ImageDraw.Draw(img)
    d.rectangle([3, 2, 4, 31], fill="#3b3b4f")
    d.rectangle([2, 0, 5, 2], fill="#ffd23f")
    d.polygon([(5, 3), (15, 7), (5, 11)], fill="#e8384f")
    d.point((9, 7), fill="#ffd23f")
    img.save(SPRITES / "meta.png")


# --------------------------------------------------------------------- fondo
def generar_fondo():
    w, h = 320, 180
    img = Image.new("RGBA", (w, h))
    d = ImageDraw.Draw(img)
    arriba, abajo = (98, 173, 255), (190, 232, 255)
    for y in range(h):
        t = y / h
        d.line([0, y, w, y], fill=tuple(int(a + (b - a) * t) for a, b in zip(arriba, abajo)))
    rnd = random.Random(3)
    for _ in range(5):  # nubes
        cx, cy = rnd.randrange(0, w), rnd.randrange(15, 70)
        for dx, dy, r in [(0, 0, 9), (10, 2, 7), (-10, 2, 7), (5, -5, 7)]:
            d.ellipse([cx + dx - r, cy + dy - r // 2, cx + dx + r, cy + dy + r // 2 + 2], fill="#ffffff")
    for capa, (color, base, amp) in enumerate([("#9fd0a0", 120, 25), ("#6fb46f", 140, 18)]):
        puntos = [(0, h)]
        for x in range(0, w + 1, 4):
            import math
            y = base - amp * (0.5 + 0.5 * math.sin((x / w) * math.tau * (2 + capa) + capa))
            puntos.append((x, int(y)))
        puntos.append((w, h))
        d.polygon(puntos, fill=color)
    img.save(SPRITES / "fondo.png")


if __name__ == "__main__":
    SPRITES.mkdir(parents=True, exist_ok=True)
    generar_personajes()
    generar_enemigo()
    generar_bloques()
    generar_objetos()
    generar_fondo()
    print("Sprites generados en", SPRITES)
