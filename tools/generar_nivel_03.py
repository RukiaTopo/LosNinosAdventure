"""Genera niveles/nivel_03.txt: El Volcán (nivel horizontal en la cima).
Lava que salta, rocas que caen, una mini jefa a mitad de camino (Anita)
y los jefes finales Caro y Maikol. Uso: python3 tools/generar_nivel_03.py
"""
import os

W, ALTO = 222, 15
SUELO = 12            # fila donde se para el jugador = 11
g = [["." for _ in range(W)] for _ in range(ALTO)]
pistas = []


def pon(x, y, c):
    g[y][x] = c


def fila(y, x1, x2, c):
    for x in range(x1, x2 + 1):
        g[y][x] = c


def pista(x, texto, y=10):
    pon(x, y, "i")
    pistas.append((y, x, texto))


# suelo de roca volcánica y paredes
fila(SUELO, 0, W - 1, "#")
fila(SUELO + 1, 0, W - 1, "#")
fila(SUELO + 2, 0, W - 1, "#")
for y in range(ALTO):
    pon(0, y, "#")
    pon(W - 1, y, "#")


def pozo(x1, x2, bolas=()):
    """Hueco en el suelo con lava al fondo (y bolas de lava que saltan)."""
    fila(SUELO, x1, x2, ".")
    fila(SUELO + 1, x1, x2, "L")
    for x in bolas:
        pon(x, SUELO + 1, "b")


def lago(x1, x2, bolas=()):
    """Lava sobre el suelo: no se puede pisar."""
    fila(SUELO - 1, x1, x2, "L")
    for x in bolas:
        pon(x, SUELO - 1, "b")


# ---- 1. Llegada a la cima: pozos con lava que salta
pon(3, 11, "P")
pista(7, "¡La cima del volcán! La lava salta: | espera a que baje y cruza")
pozo(13, 15, bolas=[14])
pon(14, 8, "*")
pozo(21, 23, bolas=[22])
pon(22, 8, "*")
pon(27, 11, "f")
pon(31, 11, "E")
pozo(35, 37, bolas=[36])
pon(36, 8, "*")
pon(40, 11, "C")

# ---- 2. Lluvia de rocas
pista(43, "¡Lluvia de rocas! | Mira las sombras en el suelo")
for x in (47, 51, 55, 59):
    pon(x, 11, "R")
pon(49, 11, "*")
pon(57, 11, "*")
pon(53, 11, "E")

# ---- 3. Lago de lava con plataformas
pon(63, 11, "C")
lago(66, 80, bolas=[69, 73, 77])
for x1 in (67, 71, 75, 79):
    fila(10, x1, x1 + 1, "-")
for x in (68, 72, 76):
    pon(x, 7, "*")
pista(65, "Salta por las plataformas... | ¡ojo con las bolas de lava!")

# ---- 4. Río de lava (Tortugo / Pavito)
pon(83, 11, "C")
pista(85, "Río de lava: Tortugo (3) rueda (K) | o Pavito (2) planea (Espacio)")
fila(10, 86, 87, "#")  # escalón para tomar altura antes de planear
fila(11, 86, 87, "#")
lago(88, 98)
pon(93, 8, "?")
pon(95, 8, "?")
pon(102, 11, "E")

# ---- 5. Mini arena: Anita
pon(106, 11, "C")
pon(108, 11, "a")
fila(8, 114, 118, "-")
fila(8, 126, 130, "-")
pon(116, 6, "*")
pon(128, 6, "*")
pon(124, 11, "3")
pon(134, 11, "z")
pista(111, "Se escucha k-pop a todo volumen...")

# ---- 6. Acantilado (Chivo) y mar de lava (Pavito)
pon(137, 11, "C")
pista(140, "¡Acantilado! Chivo (4) trepa, | ¡y desde arriba Pavito (2) planea!")
for y in range(4, SUELO):
    fila(y, 146, 152, "#")
pon(149, 3, "*")
lago(153, 172, bolas=[157, 162, 167])
for x in (158, 163, 168):
    pon(x, 7, "*")
pon(174, 11, "C")

# ---- 7. Último tramo: rocas, fuego y trámites
for x in (178, 184):
    pon(x, 11, "R")
pon(181, 11, "f")
pon(180, 11, "E")
pon(186, 11, "E")
pon(176, 8, "*")

# ---- 8. Arena final: Caro y Maikol
pon(189, 11, "C")
pon(191, 11, "A")
pista(193, "Huele a papas fritas... | y se escucha un opening de anime")
fila(8, 198, 202, "-")
fila(8, 210, 214, "-")
fila(5, 204, 208, "-")
pon(206, 3, "*")
pon(204, 11, "1")
pon(212, 11, "2")
pon(217, 11, "F")

pistas.sort(key=lambda p: (-p[0], p[1]))
cab = [
    ";@titulo=Nivel 3: El Volcán",
    ";@tema=volcan",
    ";@musica=volcan",
    ";@musica_mini=jefe",
    ";@musica_jefe=jefe3",
    ";@minijefe=anita",
    ";@jefes=caro,maikol",
] + [";@pista=" + t for _, _, t in pistas] + [
    "; ---------------------------------------------------------------",
    "; NIVEL 3 - generado con tools/generar_nivel_03.py",
    ";   L lava   b lava con bola de fuego que salta   R caen rocas aquí",
    ";   a / z  entrada y salida de la mini arena   3 Anita (mini jefa)",
    ";   A reja de la arena final   1 Caro   2 Maikol",
    "; ---------------------------------------------------------------",
]
ruta = os.path.join(os.path.dirname(__file__), "..", "niveles", "nivel_03.txt")
with open(ruta, "w", encoding="utf-8") as f:
    f.write("\n".join(cab + ["".join(r) for r in g]) + "\n")
print("ok", W, "x", ALTO)
