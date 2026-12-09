"""Genera niveles/nivel_02.txt: La Montaña Ardiente (nivel vertical).
Se sube en zigzag: cada piso tiene un hueco en el techo, una vez a la izquierda
y otra a la derecha. Uso: python3 tools/generar_nivel_02.py
"""
import os

W = 40
K = 14            # suelo de la arena
H_ = K + 6        # piso sobre la cámara de lava (planeo)
G = H_ + 13       # suelo de la cámara de lava
E8 = G + 3
D7 = E8 + 3
C6 = D7 + 3
B5 = C6 + 3
A4 = B5 + 13      # cámara del acantilado (Chivo): pared de 10 bloques
P3 = A4 + 3
P2 = P3 + 3
P1 = P2 + 3
F0 = P1 + 3       # suelo inicial
ALTO = F0 + 2

g = [["." for _ in range(W)] for _ in range(ALTO)]
pistas = []  # (fila, x, texto)


def pon(x, y, c):
    g[y][x] = c


def fila(y, x1, x2, c):
    for x in range(x1, x2 + 1):
        g[y][x] = c


def piso(y, hueco):
    """Suelo de un piso con hueco de 4 bloques a la izquierda o derecha y un escalón."""
    if hueco == "izq":
        fila(y, 5, 38, "#")
        fila(y + 1, 3, 4, "-")
    else:
        fila(y, 1, 34, "#")
        fila(y + 1, 35, 36, "-")


def pista(x, y, texto):
    pon(x, y, "i")
    pistas.append((y, x, texto))


# paredes de los costados
for y in range(ALTO):
    pon(0, y, "#")
    pon(W - 1, y, "#")
fila(F0, 0, W - 1, "#")
fila(F0 + 1, 0, W - 1, "#")

# --- Inicio + pasadizo secreto de Benjis
pon(12, F0 - 1, "P")
fila(F0 - 2, 1, 7, "#")
fila(F0 - 1, 5, 7, "T")
for x in (2, 3, 4):
    pon(x, F0 - 1, "*")
pista(10, F0 - 1, "¡Escala la Montaña Ardiente! | Sube por los huecos del techo")
pista(22, F0 - 1, "Pasadizo bajito: Benjis (9) se agacha | con S y pasa (cuando lo tengas)")
pon(28, F0 - 1, "*")
pon(31, F0 - 1, "E")

# --- Piso 1: chorros de fuego
piso(P1, "der")
pista(31, P1 - 1, "¡Chorros de fuego! Pasa | cuando se apaguen")
for x in (24, 17, 10):
    pon(x, P1 - 1, "f")
for x in (20, 13):
    pon(x, P1 - 1, "*")

# --- Piso 2: tierra blanda (Topo)
piso(P2, "izq")
pon(7, P2 - 1, "C")
pista(12, P2 - 1, "¿Tierra blanda? Topo (6) | escarba con K")
fila(P2 - 2, 20, 21, "D")
fila(P2 - 1, 20, 21, "D")
pon(26, P2 - 1, "*")
pon(30, P2 - 1, "E")

# --- Piso 3: trámites
piso(P3, "der")
pon(32, P3 - 1, "C")
for x in (24, 12):
    pon(x, P3 - 1, "E")
for x in (28, 18, 8):
    pon(x, P3 - 1, "*")

# --- Piso 4: cámara del acantilado (Chivo)
piso(A4, "izq")
pon(7, A4 - 1, "C")
pista(18, A4 - 1, "¡Pared altísima! Chivo (4) trepa: | empuja contra ella y mantén Espacio")
for y in range(B5 + 3, A4):
    fila(y, 30, 38, "#")
pon(26, A4 - 1, "*")
pon(14, A4 - 5, "?")
pon(16, A4 - 6, "?")
pon(18, A4 - 5, "?")

# --- Piso 5: sello maldito (Conejito)
piso(B5, "der")
pon(31, B5 - 1, "C")
pista(26, B5 - 1, "Sello maldito: Conejito (1) | lo rompe con su súper (K)")
fila(B5 - 2, 17, 18, "M")
fila(B5 - 1, 17, 18, "M")
pon(10, B5 - 1, "*")

# --- Piso 6: río de lava (Tortugo)
piso(C6, "izq")
pon(6, C6 - 1, "C")
pista(8, C6 - 1, "¡Lava! Tortugo (3) pasa rodando | con su Caparazón Viajero (K)")
fila(C6 - 1, 11, 20, "L")
pon(16, C6 - 2, "*")
pon(29, C6 - 1, "C")

# --- Piso 7: el Supervisor (Cris)
piso(D7, "der")
pista(30, D7 - 1, "¡El Supervisor vigila! Cris (5) | pasa camuflado (K)")
pon(5, D7 - 1, "V")
pon(25, D7 - 1, "*")

# --- Piso 8: trámites y fuego
piso(E8, "izq")
pon(7, E8 - 1, "C")
for x in (13, 22, 30):
    pon(x, E8 - 1, "E")
for x in (18, 26):
    pon(x, E8 - 1, "f")
for x in (11, 34):
    pon(x, E8 - 1, "*")

# --- Cámara de lava: planear con Pavito
piso(G, "der")
fila(G - 1, 9, 26, "L")
pon(33, G - 1, "C")
pista(30, G - 1, "¡Un mar de lava! Sube y planea | con Pavito (2): mantén Espacio")
for y, x1, x2 in ((G - 2, 31, 33), (G - 4, 34, 36), (G - 6, 31, 33), (G - 8, 34, 36),
                  (G - 10, 26, 31)):
    fila(y, x1, x2, "-")
for y, x1, x2 in ((G - 2, 5, 7), (G - 4, 2, 4), (G - 6, 5, 7), (G - 8, 2, 4),
                  (G - 10, 5, 7)):
    fila(y, x1, x2, "-")
for x, y in ((22, G - 8), (17, G - 7), (12, G - 6)):
    pon(x, y, "*")

# --- Piso 10: cerca de la cima
piso(H_, "izq")
pon(6, H_ - 1, "C")
pista(9, H_ - 1, "Algo huele raro... la Auditoría | de Pavito (2) revela secretos")
for x in (14, 16, 18):
    pon(x, H_ - 1, "?")
pon(23, H_ - 1, "f")
pon(28, H_ - 1, "E")
pon(33, H_ - 1, "f")

# --- Piso 11
piso(H_ - 3, "der")
pon(32, H_ - 4, "C")
for x in (27, 19, 11):
    pon(x, H_ - 4, "f")
for x in (23, 15):
    pon(x, H_ - 4, "E")
pon(7, H_ - 4, "*")

# --- Arena en la cima
piso(K, "izq")
pon(5, K - 1, "C")
pon(7, K - 1, "A")
pista(11, K - 1, "Huele a aceite de masaje... | y a pasto recién cortado")
fila(K - 4, 12, 16, "-")
fila(K - 4, 27, 31, "-")
fila(K - 7, 19, 24, "-")
pon(22, K - 1, "1")
pon(32, K - 1, "2")
pon(36, K - 1, "F")
pon(21, K - 8, "*")

pistas.sort(key=lambda p: (-p[0], p[1]))
cab = [
    ";@titulo=Nivel 2: La Montaña Ardiente",
    ";@tema=montana",
    ";@musica=montana",
    ";@musica_jefe=jefe2",
    ";@jefes=benjis,nati",
] + [";@pista=" + t for _, _, t in pistas] + [
    "; ---------------------------------------------------------------",
    "; NIVEL 2 - generado con tools/generar_nivel_02.py",
    ";   L lava (Tortugo/Nati la cruzan)   T techo bajito (Benjis agachado)",
    ";   f chorro de fuego   1 Benjis   2 Nati   (resto igual que el nivel 1)",
    "; ---------------------------------------------------------------",
]
ruta = os.path.join(os.path.dirname(__file__), "..", "niveles", "nivel_02.txt")
with open(ruta, "w", encoding="utf-8") as f:
    f.write("\n".join(cab + ["".join(r) for r in g]) + "\n")
print("ok", W, "x", ALTO)
