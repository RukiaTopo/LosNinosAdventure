"""Genera el pixel art del MAPA del mundo y sus lugares.

Uso (desde la carpeta del proyecto):
    python3 tools/generar_mundo.py

Crea:
    assets/sprites/personajes/teddy.png, gringo.png, xelox.png   (NPC, 64x16 como los personajes)
    assets/sprites/mundo/mapa.png        el mapita verde con caminos de tierra
    assets/sprites/mundo/casa_teddy.png  la casita kawaii de Teddy (por dentro)
    assets/sprites/mundo/tienda.png      la tienda de Gringo y Xelox (por dentro)
    assets/sprites/mundo/castillo.png    el salón del castillo con las puertas de los niveles
    assets/sprites/mundo/reja.png        reja con candado para las puertas bloqueadas
    assets/sprites/mundo/objetos.png     íconos 16x16 de lo que se vende en la tienda
"""
import math
import random

from PIL import Image, ImageDraw

from generar_sprites import SPRITES, pintar, CONTORNO

MUNDO = SPRITES / "mundo"
K = CONTORNO

# ------------------------------------------------------------------ NPC
NPC = {
    "teddy": {  # perrito poodle beige, crespito
        "paleta": {"b": "#ecd3a4", "B": "#d2b07a", "n": "#3a2a20", "p": "#f58aa6", "f": "#d2b07a"},
        "cuerpo": [
            "................",
            ".....kkkkkk.....",
            "....kbBbbBbk....",
            "...kbbBbbBbbk...",
            "..kkkbbbbbbkkk..",
            ".kBbBbbbbbbBbBk.",
            ".kbBBbkbbkbBBbk.",
            ".kBbBbkbbkbBbBk.",
            ".kbBBbbnnbbBBbk.",
            ".kBbBbbppbbBbBk.",
            "..kBbBbbbbBbBk..",
            "...kkkbbbbkkk...",
            "....kbBbbBbk.kk.",
            "....kbbbbbbkkBk.",
        ],
    },
    "gringo": {  # ratón rubio con lentes (informático)
        "paleta": {"o": "#f2cf62", "O": "#d9ae3c", "p": "#f5a3b8", "P": "#ffd0dc", "g": "#bfe8ff",
                   "e": "#1b1428", "c": "#fff1c9", "w": "#ffffff", "q": "#f5a3b8", "f": "#d9ae3c"},
        "cuerpo": [
            "................",
            "..kkk......kkk..",
            ".kpPpk....kpPpk.",
            ".kpPpkkkkkkpPpk.",
            "..kooooooooook..",
            ".kokkkkookkkkok.",
            ".kokgekkkkegkok.",
            ".kokggkookggkok.",
            ".kokkkkookkkkok.",
            "..koooonnooook..",
            "..kocccwwcccok..",
            "...kcccccccck.q.",
            "....kooooooook.q",
            "....kOooooOkqq..",
        ],
    },
    "xelox": {  # ratón gris oscuro con lentes (informático)
        "paleta": {"o": "#5a5566", "O": "#433f4d", "p": "#f5a3b8", "P": "#ffd0dc", "g": "#bfe8ff",
                   "e": "#1b1428", "c": "#9b96a8", "w": "#ffffff", "q": "#f5a3b8", "f": "#433f4d"},
        "cuerpo": [
            "................",
            "..kkk......kkk..",
            ".kpPpk....kpPpk.",
            ".kpPpkkkkkkpPpk.",
            "..kooooooooook..",
            ".kokkkkookkkkok.",
            ".kokgekkkkegkok.",
            ".kokggkookggkok.",
            ".kokkkkookkkkok.",
            "..koooonnooook..",
            "..kocccwwcccok..",
            "...kcccccccck.q.",
            "....kooooooook.q",
            "....kOooooOkqq..",
        ],
    },
}
for d in NPC.values():
    d["paleta"].setdefault("n", "#f58aa6")

PATAS = {
    "quieto": ["....kffk.kffk...", "....kkkk.kkkk..."],
    "pasoA": ["...kffk...kffk..", "...kkkk...kkkk.."],
    "pasoB": [".....kffkffk....", ".....kkkkkkk...."],
    "salto": [".....kffkffk....", "................"],
}


def generar_npc():
    carpeta = SPRITES / "personajes"
    for nombre, d in NPC.items():
        hoja = Image.new("RGBA", (64, 16), (0, 0, 0, 0))
        for i, pose in enumerate(["quieto", "pasoA", "pasoB", "salto"]):
            dy = -1 if pose == "salto" else 0
            cuerpo = d["cuerpo"][1:] + ["."] if dy else d["cuerpo"]
            pintar(hoja, cuerpo + PATAS[pose], d["paleta"], dx=i * 16)
        hoja.save(carpeta / f"{nombre}.png")


# ------------------------------------------------------------- utilidades
def arbol(d, x, y, r=11):
    d.rectangle([x - 2, y, x + 2, y + 8], fill="#8a5a33", outline=K)
    d.ellipse([x - r, y - r * 1.6, x + r, y + 2], fill="#3f9b4a", outline=K)
    d.ellipse([x - r + 3, y - r * 1.6 + 3, x + 1, y - r * 0.6], fill="#5cc062")


def flor(d, x, y, color):
    d.point((x, y - 1), fill=color)
    d.point((x - 1, y), fill=color)
    d.point((x + 1, y), fill=color)
    d.point((x, y + 1), fill=color)
    d.point((x, y), fill="#ffd23f")


def camino(d, puntos, ancho=12):
    for borde, color in ((ancho + 4, "#b8925a"), (ancho, "#dcbb84")):
        d.line(puntos, fill=color, width=borde, joint="curve")
        for p in puntos:
            d.ellipse([p[0] - borde / 2, p[1] - borde / 2, p[0] + borde / 2, p[1] + borde / 2], fill=color)


# ------------------------------------------------------------------- mapa
def generar_mapa():
    w, h = 320, 180
    img = Image.new("RGBA", (w, h), "#7ccf5e")
    d = ImageDraw.Draw(img)
    rnd = random.Random(5)
    for _ in range(260):  # pastito
        x, y = rnd.randrange(w), rnd.randrange(h)
        d.line([x, y, x, y - 2], fill="#5fae48")
        d.point((x + 1, y - 1), fill="#5fae48")

    # caminos de tierra (café clarito)
    camino(d, [(160, 70), (160, 122)])
    camino(d, [(160, 122), (160, 180)])
    camino(d, [(160, 122), (61, 122), (61, 104)])
    camino(d, [(160, 122), (262, 122), (262, 104)])
    d.ellipse([140, 106, 180, 138], fill="#b8925a")
    d.ellipse([142, 108, 178, 136], fill="#dcbb84")
    for _ in range(40):  # piedritas del camino
        x, y = rnd.randrange(w), rnd.randrange(h)
        if img.getpixel((x, y))[:3] == (0xdc, 0xbb, 0x84):
            d.point((x, y), fill="#c4a06a")

    # laguna
    d.ellipse([14, 138, 92, 172], fill="#3f7fc4", outline=K)
    d.ellipse([20, 142, 86, 166], fill="#5aa9e6")
    d.line([30, 150, 44, 150], fill="#bfe8ff")
    d.line([56, 158, 70, 158], fill="#bfe8ff")
    d.ellipse([70, 146, 78, 152], fill="#4fb35a", outline=K)  # hoja de nenúfar

    # flores (lejos de los caminos)
    for _ in range(70):
        x, y = rnd.randrange(4, w - 4), rnd.randrange(70, h - 4)
        if img.getpixel((x, y))[:3] == (0x7c, 0xcf, 0x5e) and img.getpixel((x, y + 3))[:3] != (0xb8, 0x92, 0x5a):
            flor(d, x, y, rnd.choice(["#ffffff", "#ff8fb5", "#b388ff", "#ffd23f"]))

    # ---------------- castillo (arriba al centro)
    piedra, sombra, techo = "#c9c3d9", "#9a93b0", "#c04a6a"
    d.rectangle([118, 18, 202, 64], fill=piedra, outline=K)
    for x in range(118, 202, 8):  # almenas
        d.rectangle([x, 12, x + 4, 18], fill=piedra, outline=K)
    for y in range(26, 64, 8):  # bloques
        d.line([119, y, 201, y], fill=sombra)
    for tx in (108, 192):  # torres
        d.rectangle([tx, 10, tx + 20, 64], fill=piedra, outline=K)
        d.polygon([(tx - 3, 10), (tx + 10, -8), (tx + 23, 10)], fill=techo, outline=K)
        d.rectangle([tx + 8, 24, tx + 12, 32], fill="#3a2f55", outline=K)
        d.line([tx + 10, -8, tx + 10, -14], fill=K)
    d.rectangle([146, 0, 174, 18], fill=piedra, outline=K)  # torre central
    d.rectangle([156, 4, 164, 12], fill="#3a2f55", outline=K)
    d.polygon([(165, -2), (176, 2), (165, 6)], fill="#ffd23f")  # bandera
    d.chord([148, 36, 172, 64], 180, 360, fill="#6b3f22", outline=K)  # portón
    d.rectangle([148, 50, 172, 64], fill="#6b3f22", outline=K)
    for x in (154, 160, 166):
        d.line([x, 40, x, 63], fill="#4a2a16")
    d.point((165, 54), fill="#ffd23f")

    # ---------------- casita de perrito de Teddy (izquierda)
    d.rectangle([42, 84, 80, 104], fill="#f2c48d", outline=K)
    for y in range(88, 104, 4):
        d.line([43, y, 79, y], fill="#d9a66a")
    d.polygon([(36, 86), (61, 64), (86, 86)], fill="#e0525a", outline=K)
    d.line([46, 82, 61, 69, 76, 82], fill="#ff8a8f")
    d.chord([52, 88, 70, 112], 180, 360, fill="#4a2e2e", outline=K)
    d.rectangle([52, 100, 70, 104], fill="#4a2e2e")
    d.line([52, 104, 70, 104], fill=K)
    # huesito sobre la puerta
    d.rectangle([56, 78, 66, 80], fill="#ffffff", outline=K)
    d.ellipse([53, 76, 57, 82], fill="#ffffff", outline=K)
    d.ellipse([65, 76, 69, 82], fill="#ffffff", outline=K)
    # platito de comida
    d.ellipse([84, 104, 96, 110], fill="#5a8be6", outline=K)
    d.ellipse([86, 104, 94, 107], fill="#8a5a33")

    # ---------------- tienda (derecha)
    d.rectangle([234, 74, 290, 104], fill="#f7e3c0", outline=K)
    d.polygon([(228, 74), (240, 58), (284, 58), (296, 74)], fill="#3fa7a0", outline=K)
    d.line([236, 66, 288, 66], fill="#62c9c1")
    for i, x in enumerate(range(234, 290, 7)):  # toldo a rayas
        d.rectangle([x, 74, x + 7, 80], fill="#e8384f" if i % 2 == 0 else "#ffffff")
    d.line([234, 80, 290, 80], fill=K)
    d.rectangle([238, 84, 252, 96], fill="#bfe8ff", outline=K)  # vitrina
    for i, c in enumerate(["#e8384f", "#4fb35a", "#7b3fe4"]):
        d.rectangle([240 + i * 4, 90, 242 + i * 4, 95], fill=c)
    d.rectangle([274, 84, 286, 96], fill="#bfe8ff", outline=K)
    d.line([276, 88, 284, 88], fill="#4fb35a")
    d.line([276, 91, 282, 91], fill="#4fb35a")  # "código" en la pantalla
    d.rectangle([256, 86, 268, 104], fill="#4a7fd4", outline=K)  # puerta
    d.point((265, 96), fill="#ffd23f")
    d.rectangle([246, 50, 278, 57], fill="#8a5a33", outline=K)  # letrero

    # árboles alrededor
    for (x, y) in [(14, 30), (36, 20), (78, 34), (96, 52), (226, 36), (250, 24), (284, 28), (308, 46),
                   (10, 70), (306, 84), (112, 92), (210, 92), (300, 120), (108, 160), (216, 160),
                   (300, 168), (252, 150)]:
        arbol(d, x, y)
    MUNDO.mkdir(parents=True, exist_ok=True)
    img.save(MUNDO / "mapa.png")


# ------------------------------------------------------- casa de Teddy
def generar_casa():
    w, h = 320, 180
    img = Image.new("RGBA", (w, h), "#ffd3e2")
    d = ImageDraw.Draw(img)
    # papel mural con corazones y huesitos
    for fila, y in enumerate(range(8, 60, 14)):
        for x in range(6 + (fila % 2) * 12, w, 24):
            if (x // 24 + fila) % 2 == 0:
                d.polygon([(x, y), (x + 2, y - 2), (x + 4, y), (x + 2, y + 3)], fill="#ff9cc0")
                d.polygon([(x + 4, y), (x + 6, y - 2), (x + 8, y), (x + 4, y + 4)], fill="#ff9cc0")
            else:
                d.line([x + 1, y, x + 7, y], fill="#ffffff", width=2)
                d.point((x, y - 1), fill="#ffffff")
                d.point((x + 8, y - 1), fill="#ffffff")
                d.point((x, y + 1), fill="#ffffff")
                d.point((x + 8, y + 1), fill="#ffffff")
    d.rectangle([0, 0, w, 3], fill="#e88fb0")
    d.rectangle([0, 62, w, 67], fill="#c97a9a")
    d.line([0, 67, w, 67], fill=K)
    # piso de madera
    d.rectangle([0, 68, w, h], fill="#f0c08a")
    for i, y in enumerate(range(68, h, 10)):
        d.line([0, y, w, y], fill="#d9a56c")
        for x in range((i % 2) * 20, w, 40):
            d.line([x, y, x, y + 10], fill="#d9a56c")
    # ventana
    d.rectangle([36, 12, 84, 46], fill="#ffffff", outline=K)
    d.rectangle([40, 16, 80, 42], fill="#9fd8ff")
    d.ellipse([46, 22, 62, 30], fill="#ffffff")
    d.ellipse([54, 20, 70, 30], fill="#ffffff")
    d.line([60, 16, 60, 42], fill="#ffffff", width=2)
    d.polygon([(32, 10), (44, 10), (38, 48), (32, 48)], fill="#ff7fb0", outline=K)  # cortinas
    d.polygon([(76, 10), (88, 10), (88, 48), (82, 48)], fill="#ff7fb0", outline=K)
    # cuadro con la pandilla
    d.rectangle([138, 14, 182, 42], fill="#c99a5a", outline=K)
    d.rectangle([142, 18, 178, 38], fill="#bfe8ff")
    d.rectangle([142, 32, 178, 38], fill="#7ccf5e")
    for i, c in enumerate(["#ffffff", "#8a5a33", "#4fb35a", "#f2f2f2", "#e0a060", "#5a5566"]):
        d.ellipse([144 + i * 6, 26, 148 + i * 6, 32], fill=c, outline=K)
    # repisa con trofeo y libros
    d.rectangle([208, 40, 252, 43], fill="#8a5a33", outline=K)
    d.polygon([(214, 28), (222, 28), (220, 34), (216, 34)], fill="#ffd23f", outline=K)
    d.rectangle([216, 34, 220, 39], fill="#ffd23f", outline=K)
    for i, c in enumerate(["#7b3fe4", "#3fa7a0", "#e8384f", "#ffd23f"]):
        d.rectangle([230 + i * 5, 28 + (i % 2) * 2, 234 + i * 5, 39], fill=c, outline=K)
    # alfombra redonda
    d.ellipse([100, 100, 220, 148], fill="#b49cf0", outline=K)
    d.ellipse([110, 106, 210, 142], fill="#c9b6ff")
    d.ellipse([150, 118, 170, 130], fill="#ffd3e2")
    # camita de Teddy
    d.ellipse([224, 92, 296, 134], fill="#ff7f9e", outline=K)
    d.ellipse([232, 98, 288, 128], fill="#ffd3e2")
    d.ellipse([240, 104, 280, 124], fill="#ffe8f0")
    # platitos de comida y agua
    d.ellipse([34, 116, 54, 126], fill="#5a8be6", outline=K)
    d.ellipse([37, 116, 51, 121], fill="#8a5a33")
    d.ellipse([58, 116, 78, 126], fill="#ff7fb0", outline=K)
    d.ellipse([61, 116, 75, 121], fill="#9fd8ff")
    # juguetes: pelota y hueso
    d.ellipse([92, 150, 102, 160], fill="#e8384f", outline=K)
    d.line([94, 153, 100, 157], fill="#ffffff")
    d.rectangle([228, 152, 240, 155], fill="#ffffff", outline=K)
    d.ellipse([225, 150, 230, 157], fill="#ffffff", outline=K)
    d.ellipse([238, 150, 243, 157], fill="#ffffff", outline=K)
    # huellitas
    for (x, y) in [(130, 160), (146, 166), (180, 158), (196, 164)]:
        d.ellipse([x, y, x + 4, y + 3], fill="#e0a878")
        for dx in (-1, 2, 5):
            d.point((x + dx, y - 2), fill="#e0a878")
    # alfombra de la salida
    d.rectangle([140, 168, 180, 180], fill="#b07a45", outline=K)
    d.line([144, 173, 176, 173], fill="#d9a56c")
    MUNDO.mkdir(parents=True, exist_ok=True)
    img.save(MUNDO / "casa_teddy.png")


# ------------------------------------------------------------- tienda
def generar_tienda():
    w, h = 320, 180
    img = Image.new("RGBA", (w, h), "#a8754a")
    d = ImageDraw.Draw(img)
    for x in range(0, w, 16):  # paneles de madera
        d.line([x, 0, x, 70], fill="#8f6038")
    # repisas con pociones y cajas
    rnd = random.Random(3)
    for y in (24, 48):
        d.rectangle([8, y, 312, y + 3], fill="#6b3f22", outline=K)
        x = 12
        while x < 306:
            if 132 <= x <= 188:
                x += 6
                continue
            if rnd.random() < 0.75:
                c = rnd.choice(["#e8384f", "#4fb35a", "#7b3fe4", "#3fa7e0", "#ffd23f"])
                d.rectangle([x, y - 8, x + 4, y - 1], fill=c, outline=K)
                d.rectangle([x + 1, y - 10, x + 3, y - 8], fill="#c99a5a")
                x += 7
            else:
                d.rectangle([x, y - 9, x + 10, y - 1], fill="#d9a56c", outline=K)
                x += 13
    # monitor con código en la pared (son informáticos)
    d.rectangle([136, 8, 184, 44], fill="#2a2530", outline=K)
    d.rectangle([140, 12, 180, 38], fill="#10221a")
    for i, y in enumerate(range(15, 37, 4)):
        d.line([142 + (i % 3) * 3, y, 150 + (i * 7) % 26, y], fill="#4fe08a")
    d.rectangle([156, 44, 164, 50], fill="#2a2530", outline=K)
    # suelo de baldosas
    d.rectangle([0, 70, w, h], fill="#e9e2d0")
    for y in range(70, h, 12):
        for x in range(0, w, 12):
            if ((x // 12) + (y // 12)) % 2 == 0:
                d.rectangle([x, y, x + 11, y + 11], fill="#d4cbb5")
    d.line([0, 70, w, 70], fill=K)
    # mesón
    d.rectangle([60, 74, 260, 80], fill="#e0b07a", outline=K)
    d.rectangle([62, 80, 258, 98], fill="#8a5a33", outline=K)
    for x in range(70, 258, 24):
        d.rectangle([x, 83, x + 16, 95], outline="#6b3f22")
    # caja registradora y laptop
    d.rectangle([76, 66, 94, 74], fill="#9b96a8", outline=K)
    d.rectangle([80, 62, 90, 66], fill="#4fe08a", outline=K)
    d.polygon([(226, 74), (246, 74), (244, 72), (228, 72)], fill="#c9c3d9", outline=K)
    d.rectangle([229, 62, 243, 72], fill="#2a2530", outline=K)
    d.point((236, 66), fill="#ffffff")
    # plantas en las esquinas
    for x in (14, 296):
        d.rectangle([x - 6, 150, x + 6, 164], fill="#c0603a", outline=K)
        d.ellipse([x - 10, 128, x + 10, 152], fill="#3f9b4a", outline=K)
        d.ellipse([x - 6, 132, x + 2, 142], fill="#5cc062")
    # alfombra de la salida
    d.rectangle([140, 168, 180, 180], fill="#3fa7a0", outline=K)
    d.line([144, 173, 176, 173], fill="#62c9c1")
    img.save(MUNDO / "tienda.png")


# ----------------------------------------------------------- castillo
EMBLEMAS = ["pradera", "montana", "volcan"]
PUERTAS_X = [80, 160, 240]


def generar_castillo():
    w, h = 320, 180
    img = Image.new("RGBA", (w, h), "#6b6480")
    d = ImageDraw.Draw(img)
    for i, y in enumerate(range(0, 100, 10)):  # bloques de piedra
        d.line([0, y, w, y], fill="#4a4460")
        for x in range((i % 2) * 12, w, 24):
            d.line([x, y, x, y + 10], fill="#4a4460")
    # suelo de losas
    d.rectangle([0, 100, w, h], fill="#8f89a3")
    for y in range(100, h, 16):
        d.line([0, y, w, y], fill="#7a7490")
        for x in range((y // 16 % 2) * 16, w, 32):
            d.line([x, y, x, y + 16], fill="#7a7490")
    d.line([0, 100, w, 100], fill=K)
    # alfombra roja
    d.rectangle([150, 100, 170, h], fill="#b8283c")
    d.line([150, 100, 150, h], fill="#ffd23f")
    d.line([170, 100, 170, h], fill="#ffd23f")
    d.rectangle([60, 100, 260, 112], fill="#b8283c")
    d.line([60, 112, 150, 112], fill="#ffd23f")
    d.line([170, 112, 260, 112], fill="#ffd23f")
    # puertas
    for n, cx in enumerate(PUERTAS_X):
        d.rectangle([cx - 20, 50, cx + 20, 100], fill="#4a4460")
        d.chord([cx - 18, 44, cx + 18, 80], 180, 360, fill="#6b3f22", outline=K)
        d.rectangle([cx - 18, 62, cx + 18, 100], fill="#6b3f22", outline=K)
        for x in range(cx - 12, cx + 13, 6):
            d.line([x, 50, x, 99], fill="#4a2a16")
        d.rectangle([cx - 18, 70, cx + 18, 72], fill="#3a3540")
        d.rectangle([cx - 18, 88, cx + 18, 90], fill="#3a3540")
        d.ellipse([cx + 10, 78, cx + 14, 82], fill="#ffd23f", outline=K)
        # emblema del nivel
        ey = 32
        d.ellipse([cx - 11, ey - 11, cx + 11, ey + 11], fill="#ffd23f", outline=K)
        d.ellipse([cx - 9, ey - 9, cx + 9, ey + 9], fill="#bfe8ff")
        tema = EMBLEMAS[n]
        if tema == "pradera":
            d.chord([cx - 9, ey - 2, cx + 9, ey + 14], 180, 360, fill="#4fb35a")
            d.ellipse([cx + 1, ey - 7, cx + 6, ey - 2], fill="#ffd23f")
        elif tema == "montana":
            d.rectangle([cx - 9, ey - 9, cx + 9, ey + 9], fill=None)
            d.polygon([(cx - 8, ey + 6), (cx, ey - 7), (cx + 8, ey + 6)], fill="#8a3a2a")
            d.polygon([(cx - 2, ey - 3), (cx, ey - 7), (cx + 2, ey - 3)], fill="#ff8a3a")
        else:
            d.polygon([(cx - 8, ey + 6), (cx - 3, ey - 3), (cx + 3, ey - 3), (cx + 8, ey + 6)], fill="#2e1a22")
            d.polygon([(cx - 3, ey - 3), (cx + 3, ey - 3), (cx, ey - 8)], fill="#ff6a2a")
    # estandartes entre las puertas
    for cx in (120, 200):
        d.rectangle([cx - 6, 16, cx + 6, 52], fill="#b8283c", outline=K)
        d.polygon([(cx - 6, 52), (cx, 46), (cx + 6, 52), (cx + 6, 58), (cx, 52), (cx - 6, 58)], fill="#b8283c")
        d.line([cx - 4, 18, cx - 4, 50], fill="#ffd23f")
        d.ellipse([cx - 3, 28, cx + 3, 34], fill="#ffd23f")
    # antorchas (la llama se anima en el juego)
    for cx in (24, 296):
        d.rectangle([cx - 2, 44, cx + 2, 56], fill="#6b3f22", outline=K)
        d.rectangle([cx - 4, 42, cx + 4, 45], fill="#9a93b0", outline=K)
    # arco de salida
    d.rectangle([140, 170, 180, 180], fill="#3a3540")
    img.save(MUNDO / "castillo.png")

    # reja con candado para niveles bloqueados (36x50)
    reja = Image.new("RGBA", (36, 50), (0, 0, 0, 0))
    r = ImageDraw.Draw(reja)
    for x in range(2, 36, 6):
        r.rectangle([x, 4, x + 2, 49], fill="#9a93b0", outline=K)
    for y in (10, 28, 44):
        r.rectangle([0, y, 35, y + 2], fill="#9a93b0", outline=K)
    r.rectangle([12, 22, 24, 34], fill="#ffd23f", outline=K)
    r.arc([13, 14, 23, 28], 180, 360, fill=K, width=2)
    r.point((18, 27), fill=K)
    r.point((18, 28), fill=K)
    reja.save(MUNDO / "reja.png")


# ------------------------------------------------------- íconos de tienda
def generar_objetos():
    """objetos.png: íconos de 16x16, en el orden de data/tienda.json ("icono")."""
    img = Image.new("RGBA", (16 * 8, 16), (0, 0, 0, 0))
    d = ImageDraw.Draw(img)

    def botella(x, liquido, brillo):
        d.rectangle([x + 6, 1, x + 9, 4], fill="#c99a5a", outline=K)
        d.rectangle([x + 5, 4, x + 10, 6], fill="#e9f4ff", outline=K)
        d.ellipse([x + 2, 5, x + 13, 15], fill="#e9f4ff", outline=K)
        d.chord([x + 3, 6, x + 12, 14], 0, 180, fill=liquido)
        d.rectangle([x + 3, 9, x + 12, 10], fill=liquido)
        d.point((x + 5, 8), fill=brillo)

    botella(0, "#e8384f", "#ffffff")  # 0 poción de cura
    botella(16, "#4fd17a", "#ffffff")  # 1 poción Ctrl+Z
    d.arc([16 + 5, 8, 16 + 11, 13], 200, 340, fill="#ffffff")
    d.point((16 + 5, 10), fill="#ffffff")
    # 2 corazón de silicio
    x = 32
    d.polygon([(x + 8, 14), (x + 1, 7), (x + 1, 4), (x + 4, 2), (x + 8, 5), (x + 12, 2), (x + 15, 4),
               (x + 15, 7)], fill="#e8384f", outline=K)
    d.line([x + 4, 6, x + 7, 6, x + 7, 9], fill="#7ff0ff")
    d.line([x + 12, 5, x + 10, 5, x + 10, 10], fill="#7ff0ff")
    d.point((x + 7, 9), fill="#ffffff")
    d.point((x + 10, 10), fill="#ffffff")
    # 3 teclado mecánico
    x = 48
    d.rectangle([x + 1, 5, x + 14, 12], fill="#5a5566", outline=K)
    for fx in range(x + 3, x + 13, 3):
        for fy in (7, 10):
            d.point((fx, fy), fill="#ff7fb0" if (fx + fy) % 2 else "#7ff0ff")
    # 4 RAM extra
    x = 64
    d.rectangle([x + 1, 5, x + 14, 11], fill="#2e9b52", outline=K)
    for fx in range(x + 3, x + 13, 4):
        d.rectangle([fx, 6, fx + 2, 9], fill="#1b1428")
    for fx in range(x + 2, x + 14, 2):
        d.point((fx, 12), fill="#ffd23f")
    # 5 imán USB
    x = 80
    d.arc([x + 2, 2, x + 14, 14], 0, 180, fill="#e8384f", width=3)
    d.rectangle([x + 2, 3, x + 5, 8], fill="#e8384f")
    d.rectangle([x + 11, 3, x + 14, 8], fill="#e8384f")
    d.rectangle([x + 2, 1, x + 5, 3], fill="#e9f4ff")
    d.rectangle([x + 11, 1, x + 14, 3], fill="#e9f4ff")
    # 6 zapatillas gamer
    x = 96
    d.polygon([(x + 2, 6), (x + 7, 6), (x + 9, 9), (x + 14, 10), (x + 14, 13), (x + 2, 13)],
              fill="#e8384f", outline=K)
    d.rectangle([x + 2, 12, x + 14, 13], fill="#ffffff")
    d.line([x + 4, 8, x + 8, 10], fill="#7ff0ff")
    # 7 firewall (escudo)
    x = 112
    d.polygon([(x + 3, 2), (x + 13, 2), (x + 13, 8), (x + 8, 14), (x + 3, 8)], fill="#3f7fe0", outline=K)
    d.polygon([(x + 8, 4), (x + 11, 8), (x + 8, 11), (x + 5, 8)], fill="#ff8a3a")
    d.point((x + 8, 8), fill="#ffd23f")
    img.save(MUNDO / "objetos.png")


if __name__ == "__main__":
    MUNDO.mkdir(parents=True, exist_ok=True)
    generar_npc()
    generar_mapa()
    generar_casa()
    generar_tienda()
    generar_castillo()
    generar_objetos()
    print("Mundo generado en", MUNDO)
