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
    # --- Jefas del nivel 1 (luego personajes desbloqueables) ---
    "clau": {  # gata blanca como "la Blanca", con estetoscopio de veterinaria
        "paleta": {"w": "#fbfbff", "s": "#d0d0e0", "p": "#f3a0b5", "b": "#4cc9f0",
                   "t": "#6c7a99", "o": "#d8dee9", "f": "#f3d6de"},
        "cuerpo": [
            "................",
            "..kk......kk....",
            "..kpk....kpk....",
            "..kppkkkkppk....",
            "..kwwwwwwwwwk...",
            ".kwwwwwwwwwwwk..",
            ".kwwkkwwwkkwwk..",
            ".kwwkbwwwkbwwk..",
            ".kwwwwwpwwwwwk..",
            ".kwwwwkwkwwwwk..",
            "..kwwwwwwwwwk...",
            "..kttttottttk...",
            "..kswwwwwwwsk...",
            "...kwwwwwwwk....",
        ],
    },
    "mariel": {  # gata blanca con franjas grises en la cabecita, como Isis
        "paleta": {"w": "#f4f4f8", "g": "#8d8d99", "s": "#d0d0e0", "p": "#f3a0b5",
                   "e": "#3fbf6f", "f": "#d0d0e0"},
        "cuerpo": [
            "................",
            "..kk......kk....",
            "..kgk....kgk....",
            "..kgpkkkkgpk....",
            "..kwgwgwgwwwk...",
            ".kwwgwgwgwwwwk..",
            ".kwwkkwwwkkwwk..",
            ".kwwkewwwkewwk..",
            ".kwwwwwpwwwwwk..",
            ".kwwwwkwkwwwwk..",
            "..kwwwwwwwwwk...",
            "..kswwwwwwwsk...",
            "..kswwwwwwwsk...",
            "...kwwwwwwwk....",
        ],
    },
    # --- Jefes del nivel 2 (luego personajes desbloqueables) ---
    "benjis": {  # hurón blanquecino con chocolate: torso largo, en cuatro patas
        "paleta": {"w": "#f3eadb", "c": "#6b4226", "p": "#f3a0b5", "f": "#6b4226"},
        "cuerpo": [
            "................",
            "................",
            "................",
            "................",
            "................",
            "...........k.k..",
            "..........kckck.",
            "..........kwwwwk",
            "kk.......kcckcck",
            "kck.kkkkkkwwwwpk",
            ".kckwwwwwwwwwwk.",
            "..kwwwwwwwwwwk..",
            "..kcwwwwwwwwck..",
            "...kkkkkkkkkk...",
        ],
        "patas": {
            "quieto": ["...kc.kc..kc.kc.", "...kk.kk..kk.kk."],
            "pasoA": ["..kc..kc...kc.kc", "..kk..kk...kk.kk"],
            "pasoB": ["....kckc.kckc...", "....kkkk.kkkk..."],
            "salto": ["....kc....kc....", "................"],
        },
    },
    "nati": {  # cachorrita pastor alemán
        "paleta": {"b": "#2b2420", "t": "#c8894a", "w": "#ffffff", "f": "#c8894a"},
        "cuerpo": [
            "................",
            "..kk.......kk...",
            ".kbbk.....kbbk..",
            ".kbtbk...kbtbk..",
            "..kbbkkkkkbbk...",
            "..kbbbbbbbbbk...",
            ".ktbbbbbbbbbtk..",
            ".kttkwtttkwttk..",
            ".kttkktttkkttk..",
            "..ktttkkkttttk..",
            "..kttttkttttk...",
            "..kbbbbbbbbbk...",
            "..ktbbbbbbbtk...",
            "...kttttttttk...",
        ],
    },
    # --- Nivel 3: mini jefa y jefes finales (luego personajes desbloqueables) ---
    "anita": {  # hámster con moño rosado (fan del k-pop)
        "paleta": {"o": "#e89a4a", "c": "#fbe6c8", "p": "#ff7fb0", "P": "#ffc0da", "f": "#e89a4a"},
        "cuerpo": [
            "................",
            "................",
            "........kkk.....",
            "..kk...kpPpk.kk.",
            ".kock..kkpkk.kok",
            ".kook.kooooookk.",
            "..kooooooooook..",
            ".kooooooooooook.",
            ".kookkooookkook.",
            ".kocckooookccok.",
            ".kocccckkccccok.",
            "..kccccppccccok.",
            "..kocccccccccok.",
            "...kooooooook...",
        ],
    },
    "caro": {  # conejita chiquitita beige amarillo de ojos cafés
        "paleta": {"y": "#ecd08a", "s": "#cfae62", "p": "#f3a0b5", "e": "#6b4226", "f": "#f3dca8"},
        "cuerpo": [
            "................",
            "................",
            "................",
            ".....kk..kk.....",
            "....kypk.kypk...",
            "....kypk.kypk...",
            "....kyykkkyyk...",
            "...kyyyyyyyyyk..",
            "...kyekyyyekyk..",
            "...kyeeyyyeeyk..",
            "...kpyyyeyyypk..",
            "....kyyyyyyyk...",
            "....ksyyyyysk...",
            ".....kssssk.....",
        ],
        "patas": {
            "quieto": [".....kfk.kfk....", ".....kkk.kkk...."],
            "pasoA": ["....kfk...kfk...", "....kkk...kkk..."],
            "pasoB": ["......kfkfk.....", "......kkkkk....."],
            "salto": ["......kfkfk.....", "................"],
        },
    },
    "maikol": {  # perrito chiquitito negro de ojos cafés, con gorrita de comida rápida
        "paleta": {"n": "#2a2530", "g": "#4a4452", "r": "#e8384f", "y": "#ffd23f",
                   "e": "#8a5a2b", "w": "#ffffff", "f": "#2a2530"},
        "cuerpo": [
            "................",
            "................",
            "................",
            "......kkkkk.....",
            ".....krryrrk....",
            "..kkkrrrrrrkkk..",
            ".knnkkkkkkkknnk.",
            ".knnnnnnnnnnnk..",
            "..knewnnnnewk...",
            "..knnnnnnnnnk...",
            "..knnnngknnnk...",
            "...knnnnnnnk....",
            "...kgnnnnngk....",
            "....knnnnnk.....",
        ],
        "patas": {
            "quieto": [".....kfk.kfk....", ".....kkk.kkk...."],
            "pasoA": ["....kfk...kfk...", "....kkk...kkk..."],
            "pasoB": ["......kfkfk.....", "......kkkkk....."],
            "salto": ["......kfkfk.....", "................"],
        },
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
            patas = d.get("patas", PATAS)[pose]
            pintar(hoja, cuerpo + patas, d["paleta"], dx=i * 16)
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
    """0 pasto, 1 tierra blanda, 2 suelo, 3 plataforma, 4 sello maldito, 5 pinchos, 6 reja."""
    rnd = random.Random(7)
    img = Image.new("RGBA", (176, 16), (0, 0, 0, 0))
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
    # sello maldito (solo lo rompe el Despertar Milenario de Conejito)
    d.rectangle([64, 0, 79, 15], fill="#2a0f40")
    d.rectangle([65, 1, 78, 14], fill="#4a1f6e")
    for (x, y) in [(3, 3), (4, 3), (5, 4), (9, 3), (10, 4), (10, 5), (4, 9), (5, 10),
                   (6, 10), (10, 9), (11, 10), (7, 6), (8, 7), (7, 8)]:
        d.point((64 + x, y), fill="#d39bff")
    d.point((64 + 7, 7), fill="#ff5d8f")
    # pinchos (sin colisión: hacen daño)
    for i in range(4):
        x0 = 80 + i * 4
        d.polygon([(x0, 15), (x0 + 1.5, 8), (x0 + 3, 15)], fill="#c8ccd8", outline="#4a4a5a")
    d.line([80, 15, 95, 15], fill="#4a4a5a")
    # reja de la arena del jefe
    d.rectangle([96, 0, 111, 15], fill="#1b1428")
    for x in (97, 101, 105, 109):
        d.rectangle([x, 0, x + 1, 15], fill="#8a8fa8")
    d.rectangle([96, 0, 111, 1], fill="#5a5f78")
    d.rectangle([96, 14, 111, 15], fill="#5a5f78")
    # roca volcánica (con grietas brillantes)
    suelo(112, "#3a2226", "#281619", "#55333a")
    for (x0, y0, x1, y1) in [(2, 3, 6, 5), (9, 9, 13, 12), (4, 12, 6, 14)]:
        d.line([112 + x0, y0, 112 + x1, y1], fill="#ff6a2a")
    # lava
    d.rectangle([128, 0, 143, 15], fill="#d8341c")
    d.rectangle([128, 0, 143, 3], fill="#ff8a1c")
    for (x, y) in [(2, 1), (7, 2), (12, 1), (4, 7), (10, 10), (13, 6)]:
        d.point((128 + x, y), fill="#ffe14a")
    for (x, y) in [(3, 9), (9, 5), (6, 13), (12, 12)]:
        d.point((128 + x, y), fill="#a01c10")
    # piedra gris de montaña
    suelo(144, "#7d6e66", "#5e524c", "#988a80")
    d.line([144, 0, 159, 0], fill="#a89c94")
    # estalactitas: techo bajo (solo se pasa agachado)
    d.rectangle([160, 0, 175, 4], fill="#5e524c")
    for i in range(4):
        x0 = 160 + i * 4
        d.polygon([(x0, 4), (x0 + 1.5, 9), (x0 + 3, 4)], fill="#7d6e66", outline="#3a322e")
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

    # proyectiles.png (8x8): 0 mirada, 1 corcho, 2 orbe, 3 tiza, 4 dado, 5 golpe,
    #                         6 pescado, 7 cupcake, 8 empanada
    img = Image.new("RGBA", (144, 8), (0, 0, 0, 0))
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
        (["........", ".kkkk.k.", "kbbbbkbk", "kbkbbbbk", "kbbbbkbk", ".kkkk.k.", "........", "........"],
         {"b": "#7fa8d8"}),
        (["...rr...", "..kppk..", ".kppppk.", "kppwpppk", "kkkkkkkk", ".kycyck.", ".kcycyk.", "..kkkk.."],
         {"r": "#e8384f", "p": "#ff9ecf", "w": "#ffffff", "y": "#e8b07a", "c": "#c08a52"}),
        (["........", "........", "...kkk..", "..kyyyk.", ".kyyyyyk", "kyzyzyzk", ".kkkkkk.", "........"],
         {"y": "#e8b45a", "z": "#b07a2a"}),
        (["........", "........", "......k.", "kkkkkkwk", "kbbbwwwk", "kkkkkkwk", "......k.", "........"],
         {"b": "#4cc9f0", "w": "#e8ecf4"}),
        (["........", "........", "..kkkk..", ".krrwwk.", ".krrwwk.", "..kkkk..", "........", "........"],
         {"r": "#e8384f", "w": "#ffffff"}),
        (["...kk...", "..kyyk..", "...kk...", ".kyyyyk.", "kyyyyyyk", "..kyyk..", ".kyk.kyk", ".kk...kk"],
         {"y": "#ffd23f"}),
        (["........", "........", "...kk...", "..kssk..", "..ksgk..", "...kk...", "........", "........"],
         {"s": "#c8a24a", "g": "#6fbf4a"}),
        # 13 corazón k-pop (finger heart)
        (["........", ".kk.kk..", "kppkPpk.", "kpppppk.", ".kpppk..", "..kpk...", "...k....", "........"],
         {"p": "#ff5d8f", "P": "#ffc0da"}),
        # 14 tubo de ensayo
        (["........", "...kkk..", "...kwk..", "...kwk..", "..krrk..", "..krrk..", "..kkk...", "........"],
         {"w": "#e8f4ff", "r": "#e8384f"}),
        # 15 papas fritas
        (["..y.y.y.", ".yky.yk.", ".kyyyyk.", "krrrrrrk", "krryyrrk", "krrrrrrk", ".kkkkkk.", "........"],
         {"y": "#ffd23f", "r": "#e8384f"}),
        # 16 hamburguesa
        (["........", "..kkkk..", ".kbbbbk.", "kggggggk", "knnnnnnk", "kyyyyyyk", ".kbbbbk.", "..kkkk.."],
         {"b": "#d9973a", "g": "#6fbf4a", "n": "#6b3a1e", "y": "#ffd23f"}),
        # 17 bola de rayo ñoño
        (["..kkkk..", ".kcccck.", "kcwwwcck", "kcwwwwck", "kcwwwwck", "kccwwcck", ".kcccck.", "..kkkk.."],
         {"c": "#4cc9f0", "w": "#ffffff"}),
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

    # vigilante.png (16x16 x2): el "Supervisor", 0 = mirando, 1 = confundido
    img = Image.new("RGBA", (32, 16), (0, 0, 0, 0))
    d = ImageDraw.Draw(img)
    for i in range(2):
        ox = i * 16
        d.ellipse([ox + 1, 3, ox + 14, 12], fill="#ffffff", outline=CONTORNO)
        if i == 0:
            d.ellipse([ox + 5, 4, ox + 10, 11], fill="#e8384f")
            d.rectangle([ox + 7, 6, ox + 8, 9], fill=CONTORNO)
            d.point((ox + 6, 5), fill="#ffffff")
        else:
            d.line([ox + 3, 8, ox + 12, 8], fill=CONTORNO)
    for (x, y) in [(5, 0), (6, 0), (7, 0), (8, 1), (7, 2), (6, 3), (6, 5)]:
        img.putpixel((16 + x + 6, y), hex_a_rgba("#ffd166"))
    img.save(SPRITES / "vigilante.png")

    # control.png (16x16 x2): farol de punto de control, 0 = apagado, 1 = encendido
    img = Image.new("RGBA", (32, 16), (0, 0, 0, 0))
    d = ImageDraw.Draw(img)
    for i, luz in enumerate(["#6b6b7b", "#ffd23f"]):
        ox = i * 16
        d.rectangle([ox + 7, 6, ox + 8, 15], fill="#8b5a2b")
        d.rectangle([ox + 4, 0, ox + 11, 6], fill=CONTORNO)
        d.rectangle([ox + 5, 1, ox + 10, 5], fill=luz)
        if i == 1:
            d.point((ox + 6, 2), fill="#ffffff")
    img.save(SPRITES / "control.png")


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


def generar_peligros():
    """peligros.png (16x32 c/u): 0 llama A, 1 llama B, 2 boquilla apagada, 3 planta espinosa,
    4 bola de lava (arriba) / roca volcánica (abajo)."""
    img = Image.new("RGBA", (80, 32), (0, 0, 0, 0))
    d = ImageDraw.Draw(img)
    for i, ancho in enumerate([6, 5]):
        ox = i * 16
        d.polygon([(ox + 8 - ancho, 31), (ox + 8, 2 + i * 3), (ox + 8 + ancho, 31)], fill="#ff6a2a")
        d.polygon([(ox + 8 - ancho + 2, 31), (ox + 8, 10 + i * 2), (ox + 8 + ancho - 2, 31)], fill="#ffd23f")
        d.polygon([(ox + 7, 31), (ox + 8, 20), (ox + 9, 31)], fill="#ffffff")
    for ox in (0, 16, 32):  # boquilla de roca en la base
        d.rectangle([ox + 3, 28, ox + 12, 31], fill="#3a2226")
        d.rectangle([ox + 5, 28, ox + 10, 29], fill="#ff6a2a" if ox == 32 else "#ffd23f")
    # planta espinosa
    d.rectangle([48 + 7, 22, 48 + 8, 31], fill="#3f7a3a")
    for (x, y, r) in [(4, 24, 3), (11, 22, 3), (8, 19, 3)]:
        d.ellipse([48 + x - r, y - r, 48 + x + r, y + r], fill="#5cb85c", outline="#2f6b25")
    for (x, y) in [(1, 23), (14, 21), (8, 15), (3, 20), (12, 26)]:
        d.point((48 + x, y), fill="#ffffff")
    d.point((48 + 8, 18), fill="#ff5d8f")
    # bola de lava que salta
    d.ellipse([64 + 2, 2, 64 + 13, 13], fill="#ff6a2a", outline="#5a1010")
    d.ellipse([64 + 4, 4, 64 + 10, 10], fill="#ffd23f")
    d.point((64 + 6, 5), fill="#ffffff")
    d.point((64 + 7, 5), fill="#ffffff")
    # roca volcánica que cae
    d.ellipse([64 + 3, 19, 64 + 12, 29], fill="#4a3038", outline=CONTORNO)
    d.line([64 + 5, 22, 64 + 9, 26], fill="#ff6a2a")
    d.point((64 + 10, 21), fill="#ffd23f")
    img.save(SPRITES / "peligros.png")

    # tractor.png (32x16) para el "Modo GTA" de Nati
    img = Image.new("RGBA", (32, 16), (0, 0, 0, 0))
    d = ImageDraw.Draw(img)
    d.rectangle([6, 5, 27, 11], fill="#3f9a3a", outline=CONTORNO)
    d.rectangle([7, 0, 16, 6], outline=CONTORNO)
    d.rectangle([22, 1, 23, 5], fill="#3a3a4a")
    d.ellipse([3, 6, 14, 16], fill="#2b2b2b", outline=CONTORNO)
    d.ellipse([7, 10, 10, 13], fill="#ffd23f")
    d.ellipse([21, 10, 28, 16], fill="#2b2b2b", outline=CONTORNO)
    d.point((24, 13), fill="#ffd23f")
    d.rectangle([27, 7, 29, 8], fill="#ffd23f")
    img.save(SPRITES / "tractor.png")


def generar_fondo_montana():
    import math
    w, h = 320, 180
    img = Image.new("RGBA", (w, h))
    d = ImageDraw.Draw(img)
    arriba, abajo = (120, 150, 230), (240, 200, 190)
    for y in range(h):
        t = y / h
        d.line([0, y, w, y], fill=tuple(int(a + (b - a) * t) for a, b in zip(arriba, abajo)))
    # montañas lejanas
    for capa, (color, base, amp, frec) in enumerate([("#8a7f9a", 110, 60, 1.5), ("#5e5068", 140, 45, 2.5)]):
        puntos = [(0, h)]
        for x in range(0, w + 1, 4):
            y = base - amp * abs(math.sin((x / w) * math.pi * frec + capa))
            puntos.append((x, int(y)))
        puntos.append((w, h))
        d.polygon(puntos, fill=color)
    # volcán al fondo con brillo de lava
    d.polygon([(150, 150), (200, 40), (220, 40), (270, 150)], fill="#4a3240")
    d.polygon([(200, 40), (220, 40), (214, 52), (206, 50)], fill="#ff6a2a")
    img.save(SPRITES / "fondo_montana.png")


def generar_fondo_volcan():
    """Cielo rojo oscuro y un volcán en erupción (se repite cada 320 px)."""
    import math
    w, h = 320, 180
    img = Image.new("RGBA", (w, h))
    d = ImageDraw.Draw(img)
    arriba, abajo = (40, 10, 22), (150, 40, 24)
    for y in range(h):
        t = y / h
        d.line([0, y, w, y], fill=tuple(int(a + (b - a) * t) for a, b in zip(arriba, abajo)))
    rnd = random.Random(11)
    for _ in range(40):  # ceniza / brasas en el cielo
        d.point((rnd.randrange(w), rnd.randrange(0, 110)), fill=rnd.choice(["#ffb04a", "#ff6a2a", "#6a4a50"]))
    # humo de la erupción
    for (cx, cy, r) in [(160, 30, 22), (140, 18, 16), (182, 16, 18), (162, 6, 14), (120, 8, 12), (200, 4, 12)]:
        d.ellipse([cx - r, cy - r * 0.7, cx + r, cy + r * 0.7], fill="#3a2a30")
    # cerros lejanos (sin cortes al repetir)
    puntos = [(0, h)]
    for x in range(0, w + 1, 4):
        y = 128 - 14 * (0.5 + 0.5 * math.sin((x / w) * math.tau * 3))
        puntos.append((x, int(y)))
    puntos.append((w, h))
    d.polygon(puntos, fill="#4a1e26")
    # el volcán
    d.polygon([(70, 160), (146, 52), (174, 52), (250, 160)], fill="#2e1a22")
    d.polygon([(146, 52), (174, 52), (168, 60), (152, 60)], fill="#ff6a2a")
    # ríos de lava bajando
    for (x0, x1, y1) in [(152, 128, 120), (160, 166, 140), (168, 196, 115)]:
        d.line([x0, 58, (x0 + x1) // 2, (58 + y1) // 2 + 4, x1, y1], fill="#ff6a2a", width=2)
        d.line([x0, 58, (x0 + x1) // 2, (58 + y1) // 2 + 4], fill="#ffd23f", width=1)
    # chorro de la erupción
    for (x, y) in [(158, 46), (162, 40), (156, 36), (166, 44), (160, 30), (152, 42), (170, 36)]:
        d.ellipse([x - 3, y - 3, x + 3, y + 3], fill="#ff6a2a")
        d.point((x, y), fill="#ffd23f")
    # cerros cercanos
    puntos = [(0, h)]
    for x in range(0, w + 1, 4):
        y = 156 - 10 * (0.5 + 0.5 * math.sin((x / w) * math.tau * 2 + 1))
        puntos.append((x, int(y)))
    puntos.append((w, h))
    d.polygon(puntos, fill="#1e1016")
    img.save(SPRITES / "fondo_volcan.png")


if __name__ == "__main__":
    SPRITES.mkdir(parents=True, exist_ok=True)
    generar_personajes()
    generar_enemigo()
    generar_bloques()
    generar_objetos()
    generar_fondo()
    generar_peligros()
    generar_fondo_montana()
    generar_fondo_volcan()
    print("Sprites generados en", SPRITES)
