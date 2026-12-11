"""Compone y sintetiza la música 8-bit y los efectos de sonido del juego.

Uso (desde la carpeta del proyecto):
    python3 tools/generar_musica.py

Necesita numpy y ffmpeg (para convertir la música a .ogg).
Toda la música es original, compuesta nota por nota en este archivo.
"""
from pathlib import Path
import subprocess
import wave

import numpy as np

RAIZ = Path(__file__).resolve().parent.parent
AUDIO = RAIZ / "assets" / "audio"
SR = 32000  # frecuencia de muestreo


def frecuencia(midi):
    return 440.0 * 2 ** ((midi - 69) / 12)


# ------------------------------------------------------------- osciladores
def cuadrada(f, dur, ciclo=0.5):
    t = np.arange(int(SR * dur)) / SR
    return np.where((t * f) % 1.0 < ciclo, 1.0, -1.0)


def triangular(f, dur):
    t = np.arange(int(SR * dur)) / SR
    return 2 * np.abs(2 * ((t * f) % 1.0) - 1) - 1


def ruido(dur, semilla=0):
    return np.random.default_rng(semilla).uniform(-1, 1, int(SR * dur))


def envolvente(n, ataque=0.005, caida=0.6):
    """Ataque corto y caída exponencial suave (sonido tipo consola)."""
    t = np.arange(n) / SR
    env = np.exp(-t * (1.0 / max(caida, 1e-3)))
    a = int(SR * ataque)
    if a > 0:
        env[:a] *= np.linspace(0, 1, a)
    rel = min(int(SR * 0.01), n)
    env[n - rel:] *= np.linspace(1, 0, rel)
    return env


def barrido(f0, f1, dur, forma="cuadrada", ciclo=0.5):
    n = int(SR * dur)
    f = np.linspace(f0, f1, n)
    fase = np.cumsum(f) / SR
    if forma == "cuadrada":
        return np.where(fase % 1.0 < ciclo, 1.0, -1.0)
    return 2 * np.abs(2 * (fase % 1.0) - 1) - 1


# ---------------------------------------------------------------- secuenciador
def pista(notas, paso, voz, volumen, caida=0.5, ciclo=0.5):
    """notas: lista de (midi o None, duración en semicorcheas)."""
    total = sum(d for _, d in notas)
    out = np.zeros(int(SR * paso * total) + SR)
    pos = 0
    for midi, d in notas:
        dur = paso * d
        if midi is not None:
            if voz == "cuadrada":
                s = cuadrada(frecuencia(midi), dur * 0.95, ciclo)
            else:
                s = triangular(frecuencia(midi), dur * 0.95)
            s = s * envolvente(len(s), caida=caida) * volumen
            i = int(SR * paso * pos)
            out[i:i + len(s)] += s
        pos += d
    return out[: int(SR * paso * total)]


def bateria(patron, compases, paso, volumen=0.35):
    """patron: dict con listas de posiciones (0-15) para bombo, caja y platillo."""
    largo = int(SR * paso * 16 * compases)
    out = np.zeros(largo + SR)
    bombo = barrido(150, 40, 0.12, "triangular") * envolvente(int(SR * 0.12), caida=0.05)
    caja = ruido(0.1, 1) * envolvente(int(SR * 0.1), caida=0.04)
    plat = ruido(0.03, 2) * envolvente(int(SR * 0.03), caida=0.01) * 0.4
    for c in range(compases):
        for nombre, sonido in (("bombo", bombo), ("caja", caja), ("plat", plat)):
            for p in patron.get(nombre, []):
                i = int(SR * paso * (c * 16 + p))
                out[i:i + len(sonido)] += sonido * volumen
    return out[:largo]


def acordes_arpegio(acordes, paso, volumen):
    """acordes: lista de (lista de notas, semicorcheas). Arpegio en semicorcheas."""
    notas = []
    for tonos, d in acordes:
        for i in range(d):
            notas.append((tonos[i % len(tonos)] + 12, 1))
    return pista(notas, paso, "cuadrada", volumen, caida=0.08, ciclo=0.125)


def bajo(acordes, paso, volumen, pulso=2):
    notas = []
    for tonos, d in acordes:
        raiz = tonos[0] - 12
        for i in range(d // pulso):
            notas.append((raiz + (12 if i % 2 else 0), pulso))
    return pista(notas, paso, "triangular", volumen, caida=0.3)


def mezclar(*capas):
    n = min(len(c) for c in capas)
    m = sum(c[:n] for c in capas)
    return m / max(1.0, np.max(np.abs(m)) / 0.9)


def guardar_wav(ruta, datos):
    datos = np.clip(datos, -1, 1)
    with wave.open(str(ruta), "wb") as w:
        w.setnchannels(1)
        w.setsampwidth(2)
        w.setframerate(SR)
        w.writeframes((datos * 32000).astype("<i2").tobytes())


def guardar_ogg(nombre, datos):
    tmp = AUDIO / f"_{nombre}.wav"
    guardar_wav(tmp, datos)
    subprocess.run(["ffmpeg", "-y", "-loglevel", "error", "-i", str(tmp),
                    "-c:a", "libvorbis", "-q:a", "5", str(AUDIO / f"{nombre}.ogg")], check=True)
    tmp.unlink()


# ---------------------------------------------------------------- canciones
C, Am, F, G, Em, Dm, E = ([60, 64, 67, 72], [57, 60, 64, 69], [53, 57, 60, 65],
                          [55, 59, 62, 67], [52, 55, 59, 64], [50, 53, 57, 62], [52, 56, 59, 64])


def tema_nivel():
    """'¡Vamos, Ñiños!' — Do mayor, 150 BPM, alegre."""
    paso = 60 / 150 / 4
    melodia = [
        (76, 4), (79, 4), (84, 4), (79, 4),
        (81, 6), (79, 2), (76, 4), (72, 4),
        (77, 4), (81, 4), (84, 6), (81, 2),
        (83, 4), (81, 2), (79, 2), (74, 8),
        (76, 2), (76, 2), (79, 4), (84, 4), (88, 4),
        (86, 4), (84, 4), (81, 4), (76, 4),
        (77, 4), (81, 4), (79, 4), (83, 4),
        (84, 12), (None, 4),
        (81, 2), (84, 2), (81, 2), (77, 2), (72, 4), (77, 4),
        (83, 2), (86, 2), (83, 2), (79, 2), (74, 4), (79, 4),
        (79, 4), (83, 4), (88, 4), (86, 4),
        (84, 6), (83, 2), (81, 8),
        (77, 2), (79, 2), (81, 4), (84, 4), (81, 4),
        (83, 4), (86, 4), (91, 4), (89, 4),
        (89, 4), (86, 4), (83, 4), (79, 4),
        (84, 8), (79, 4), (72, 4),
    ]
    acordes = [(C, 16), (Am, 16), (F, 16), (G, 16), (C, 16), (Am, 16), (F, 8), (G, 8), (C, 16),
               (F, 16), (G, 16), (Em, 16), (Am, 16), (F, 16), (G, 16), (Dm, 8), (G, 8), (C, 16)]
    compases = 16
    return mezclar(
        pista(melodia, paso, "cuadrada", 0.30, caida=0.35),
        acordes_arpegio(acordes, paso, 0.10),
        bajo(acordes, paso, 0.40),
        bateria({"bombo": [0, 6, 8], "caja": [4, 12], "plat": [0, 2, 4, 6, 8, 10, 12, 14]},
                compases, paso, 0.30),
    )


def tema_jefe():
    """'Clau y Mariel' — La menor, 172 BPM, intenso."""
    paso = 60 / 172 / 4
    frase = [
        (81, 2), (81, 2), (84, 2), (81, 2), (88, 4), (86, 4),
        (84, 4), (81, 4), (77, 4), (81, 4),
        (83, 2), (83, 2), (86, 2), (83, 2), (91, 4), (89, 4),
        (88, 8), (80, 4), (83, 4),
        (81, 4), (88, 4), (93, 4), (91, 4),
        (89, 4), (88, 4), (84, 4), (81, 4),
        (86, 4), (89, 4), (93, 4), (89, 4),
        (92, 4), (88, 4), (83, 4), (80, 4),
    ]
    grave = [(n - 12 if n else None, d) for n, d in frase[:19]] + frase[19:]
    melodia = frase + grave
    vuelta = [(Am, 16), (F, 16), (G, 16), (E, 16), (Am, 16), (F, 16), (Dm, 16), (E, 16)]
    acordes = vuelta * 2
    return mezclar(
        pista(melodia, paso, "cuadrada", 0.30, caida=0.25, ciclo=0.25),
        acordes_arpegio(acordes, paso, 0.10),
        bajo(acordes, paso, 0.45, pulso=1),
        bateria({"bombo": [0, 4, 8, 10, 12], "caja": [4, 12], "plat": list(range(0, 16, 2))},
                16, paso, 0.32),
    )


Dm, Bb, Gm, A = [62, 65, 69, 74], [58, 62, 65, 70], [55, 58, 62, 67], [57, 61, 64, 69]
Em, D, B = [64, 67, 71, 76], [62, 66, 69, 74], [59, 63, 66, 71]


def tema_montana():
    """'Cuesta Arriba' — Re menor, 156 BPM, aventurero y con tensión."""
    paso = 60 / 156 / 4
    melodia = [
        (74, 4), (77, 4), (81, 6), (79, 2),
        (77, 4), (74, 4), (70, 8),
        (72, 4), (76, 4), (79, 4), (84, 4),
        (81, 8), (76, 4), (72, 4),
        (74, 2), (74, 2), (77, 2), (81, 2), (86, 4), (84, 4),
        (82, 4), (81, 4), (77, 4), (74, 4),
        (79, 4), (82, 4), (86, 4), (82, 4),
        (81, 8), (73, 4), (76, 4),
        (86, 4), (84, 4), (81, 4), (77, 4),
        (82, 6), (81, 2), (77, 8),
        (79, 4), (84, 4), (88, 4), (84, 4),
        (81, 6), (79, 2), (76, 8),
        (74, 4), (77, 4), (81, 4), (86, 4),
        (89, 4), (86, 4), (82, 4), (77, 4),
        (79, 4), (82, 4), (81, 4), (79, 4),
        (81, 8), (76, 4), (73, 4),
    ]
    acordes = [(Dm, 16), (Bb, 16), (C, 16), (Am, 16), (Dm, 16), (Bb, 16), (Gm, 16), (A, 16)] * 2
    return mezclar(
        pista(melodia, paso, "cuadrada", 0.30, caida=0.3, ciclo=0.25),
        acordes_arpegio(acordes, paso, 0.10),
        bajo(acordes, paso, 0.42),
        bateria({"bombo": [0, 3, 8, 11], "caja": [4, 12], "plat": [0, 2, 4, 6, 8, 10, 12, 14]},
                16, paso, 0.30),
    )


def tema_jefe2():
    """'Duelo en la Cima' — Mi menor, 176 BPM, para Benjis y la Nati."""
    paso = 60 / 176 / 4
    frase = [
        (76, 2), (76, 2), (79, 2), (76, 2), (83, 4), (81, 4),
        (79, 4), (76, 4), (72, 4), (76, 4),
        (78, 2), (78, 2), (81, 2), (78, 2), (86, 4), (84, 4),
        (83, 8), (75, 4), (78, 4),
        (76, 4), (83, 4), (88, 4), (86, 4),
        (84, 4), (83, 4), (79, 4), (76, 4),
        (81, 4), (86, 4), (90, 4), (86, 4),
        (87, 4), (83, 4), (78, 4), (75, 4),
    ]
    aguda = [(n + 12 if n else None, d) for n, d in frase[:19]] + frase[19:]
    acordes = [(Em, 16), (C, 16), (D, 16), (B, 16)] * 4
    return mezclar(
        pista(frase + aguda, paso, "cuadrada", 0.28, caida=0.22, ciclo=0.5),
        acordes_arpegio(acordes, paso, 0.11),
        bajo(acordes, paso, 0.45, pulso=1),
        bateria({"bombo": [0, 2, 8, 10], "caja": [4, 12, 14], "plat": list(range(0, 16, 2))},
                16, paso, 0.33),
    )


Cm, Ab, Gs, Fm = [60, 63, 67, 72], [56, 60, 63, 68], [55, 59, 62, 67], [53, 56, 60, 65]


def tema_volcan():
    """'Corazón de Magma' — Do menor, 144 BPM, para el volcán."""
    paso = 60 / 144 / 4
    melodia = [
        (72, 4), (75, 2), (74, 2), (72, 4), (67, 4),
        (68, 4), (72, 4), (75, 6), (None, 2),
        (70, 4), (74, 2), (72, 2), (70, 4), (67, 4),
        (71, 4), (74, 4), (79, 6), (None, 2),
        (79, 2), (77, 2), (75, 4), (74, 2), (75, 2), (72, 4),
        (80, 4), (79, 4), (77, 4), (75, 4),
        (74, 2), (75, 2), (77, 4), (79, 4), (74, 4),
        (72, 8), (None, 4), (67, 4),
    ]
    acordes = [(Cm, 16), (Ab, 16), (Bb, 16), (Gs, 16), (Cm, 16), (Fm, 16), (Gs, 16), (Cm, 16)]
    return mezclar(
        pista(melodia * 2, paso, "cuadrada", 0.26, caida=0.3, ciclo=0.25),
        acordes_arpegio(acordes * 2, paso, 0.1),
        bajo(acordes * 2, paso, 0.5, pulso=1),
        bateria({"bombo": [0, 3, 8, 11], "caja": [4, 12], "plat": list(range(0, 16, 2))},
                16, paso, 0.32),
    )


def tema_jefe3():
    """'Ñoños al Ataque' — La menor, 184 BPM, para Caro y Maikol (y la mini jefa Anita)."""
    paso = 60 / 184 / 4
    frase = [
        (69, 2), (72, 2), (76, 2), (81, 2), (80, 4), (76, 4),
        (77, 2), (76, 2), (74, 2), (72, 2), (71, 8),
        (69, 2), (72, 2), (76, 2), (81, 2), (83, 4), (84, 4),
        (83, 2), (81, 2), (80, 4), (76, 8),
        (84, 4), (83, 4), (81, 4), (77, 4),
        (79, 4), (77, 4), (76, 4), (72, 4),
        (74, 4), (77, 4), (81, 4), (80, 4),
        (81, 12), (None, 4),
    ]
    acordes = [(Am, 16), (F, 16), (Am, 16), (E, 16), (F, 16), (C, 16), (Dm, 16), (E, 16)]
    return mezclar(
        pista(frase * 2, paso, "cuadrada", 0.27, caida=0.2, ciclo=0.5),
        acordes_arpegio(acordes * 2, paso, 0.11),
        bajo(acordes * 2, paso, 0.45, pulso=1),
        bateria({"bombo": [0, 4, 8, 10, 12], "caja": [4, 12], "plat": list(range(0, 16, 1))},
                16, paso, 0.3),
    )


def tema_mapa():
    """'Paseo por el Barrio' — Fa mayor, 120 BPM, para caminar por el mapa."""
    paso = 60 / 120 / 4
    F2, C2, Dm2, Bb2 = [53, 57, 60, 65], [48, 52, 55, 60], [50, 53, 57, 62], [46, 50, 53, 58]
    melodia = [
        (72, 2), (None, 2), (69, 2), (72, 2), (74, 4), (72, 4),
        (77, 4), (76, 2), (74, 2), (72, 8),
        (70, 2), (None, 2), (69, 2), (70, 2), (72, 4), (74, 4),
        (72, 4), (70, 2), (69, 2), (67, 8),
        (72, 2), (None, 2), (69, 2), (72, 2), (74, 4), (77, 4),
        (79, 4), (77, 2), (76, 2), (74, 8),
        (74, 2), (76, 2), (77, 4), (74, 4), (70, 4),
        (72, 4), (67, 4), (65, 8),
    ]
    acordes = [(F2, 16), (Dm2, 16), (Bb2, 16), (C2, 16), (F2, 16), (Dm2, 16), (Bb2, 16), (C2, 8), (F2, 8)]
    return mezclar(
        pista(melodia * 2, paso, "triangular", 0.42, caida=0.5),
        acordes_arpegio(acordes * 2, paso, 0.08),
        bajo(acordes * 2, paso, 0.42, pulso=2),
        bateria({"bombo": [0, 8], "caja": [4, 12], "plat": [0, 4, 8, 12]}, 16, paso, 0.22),
    )


def tema_hogar():
    """'Hogar, Dulce Teddy' — Do mayor, 92 BPM, tranquila (casa de Teddy y tienda)."""
    paso = 60 / 92 / 4
    melodia = [
        (76, 4), (79, 4), (84, 6), (83, 2),
        (81, 4), (79, 4), (76, 8),
        (77, 4), (81, 4), (84, 4), (81, 4),
        (79, 12), (None, 4),
        (76, 4), (79, 4), (84, 6), (86, 2),
        (88, 4), (86, 4), (84, 8),
        (81, 4), (77, 4), (79, 4), (74, 4),
        (72, 12), (None, 4),
    ]
    acordes = [(C, 16), (Am, 16), (F, 16), (G, 16), (C, 16), (Am, 16), (F, 8), (G, 8), (C, 16)]
    return mezclar(
        pista(melodia * 2, paso, "cuadrada", 0.2, caida=0.7, ciclo=0.125),
        acordes_arpegio(acordes * 2, paso, 0.09),
        bajo(acordes * 2, paso, 0.35, pulso=4),
    )


def tema_castillo():
    """'Salón de las Puertas' — Re menor, 108 BPM, solemne y aventurera."""
    paso = 60 / 108 / 4
    melodia = [
        (62, 4), (65, 4), (69, 6), (67, 2),
        (65, 4), (64, 4), (62, 8),
        (70, 4), (69, 4), (67, 4), (65, 4),
        (64, 4), (65, 4), (67, 8),
        (69, 4), (74, 4), (72, 6), (70, 2),
        (69, 4), (67, 4), (65, 8),
        (67, 4), (69, 4), (70, 4), (64, 4),
        (62, 12), (None, 4),
    ]
    acordes = [(Dm, 16), (Gm, 16), (Bb, 16), (A, 16), (Dm, 16), (Bb, 16), (Gm, 8), (A, 8), (Dm, 16)]
    return mezclar(
        pista(melodia * 2, paso, "cuadrada", 0.24, caida=0.6, ciclo=0.5),
        acordes_arpegio(acordes * 2, paso, 0.08),
        bajo(acordes * 2, paso, 0.45, pulso=4),
        bateria({"bombo": [0, 6, 8], "caja": [12]}, 16, paso, 0.25),
    )


def fanfarria():
    """Jingle de victoria."""
    paso = 60 / 150 / 4
    melodia = [(79, 2), (84, 2), (88, 2), (91, 6), (88, 2), (91, 10)]
    acordes = [(C, 24)]
    return mezclar(pista(melodia, paso, "cuadrada", 0.35, caida=0.5),
                   acordes_arpegio(acordes, paso, 0.12), bajo(acordes, paso, 0.4))


# ------------------------------------------------------------ efectos (SFX)
def sfx():
    def env(s, caida):
        return s * envolvente(len(s), caida=caida)

    efectos = {
        "salto": env(barrido(300, 650, 0.12, ciclo=0.5), 0.15) * 0.5,
        "ataque": env(barrido(900, 350, 0.08, ciclo=0.25), 0.05) * 0.45,
        "estrella": np.concatenate([env(cuadrada(frecuencia(83), 0.06), 0.1),
                                    env(cuadrada(frecuencia(88), 0.14), 0.12)]) * 0.4,
        "dano": (env(barrido(420, 110, 0.28), 0.2) * 0.5 + env(ruido(0.28, 3), 0.08) * 0.2),
        "super": np.concatenate([env(cuadrada(frecuencia(n), 0.05, 0.25), 0.08)
                                 for n in (72, 76, 79, 84, 88, 91)]) * 0.4,
        "golpe": env(ruido(0.09, 4), 0.03) * 0.6,
        "jefe_golpe": (env(barrido(200, 70, 0.15), 0.1) * 0.5 + env(ruido(0.15, 5), 0.05) * 0.4),
        "control": np.concatenate([env(triangular(frecuencia(n), 0.08), 0.2)
                                   for n in (79, 84, 88)]) * 0.6,
        "alarma": np.concatenate([env(cuadrada(f, 0.12, 0.5), 0.3) for f in (880, 660, 880)]) * 0.35,
        "escarbar": env(ruido(0.12, 6), 0.05) * 0.5,
        "fuego": env(ruido(0.35, 7), 0.15) * 0.35,
        "lava": env(barrido(120, 380, 0.18, "triangular"), 0.1) * 0.45 + env(ruido(0.18, 9), 0.05) * 0.2,
        "rayo": env(barrido(1400, 300, 0.45, ciclo=0.125), 0.35) * 0.35,
        "comprar": np.concatenate([env(cuadrada(frecuencia(n), 0.05, 0.25), 0.1) for n in (88, 91, 96)]) * 0.4,
        "guardar": np.concatenate([env(triangular(frecuencia(n), 0.1), 0.25) for n in (72, 76, 79, 84)]) * 0.6,
        "ladrido": (env(barrido(700, 380, 0.09, ciclo=0.3), 0.06) * 0.45
                    + env(ruido(0.09, 10), 0.04) * 0.15),
        "pocion": np.concatenate([env(barrido(400, 900, 0.12, "triangular"), 0.15),
                                  env(cuadrada(frecuencia(91), 0.08, 0.25), 0.1)]) * 0.45,
        "puerta": env(barrido(160, 90, 0.16, ciclo=0.4), 0.1) * 0.4 + env(ruido(0.16, 11), 0.05) * 0.15,
        "escudo": env(barrido(1200, 600, 0.2, "triangular"), 0.15) * 0.45,
        "tractor": (env(barrido(90, 140, 0.4, ciclo=0.3), 0.3) * 0.4 + env(ruido(0.4, 8), 0.2) * 0.15),
    }
    for nombre, datos in efectos.items():
        guardar_wav(AUDIO / f"{nombre}.wav", datos)


if __name__ == "__main__":
    AUDIO.mkdir(parents=True, exist_ok=True)
    guardar_ogg("musica_nivel", tema_nivel())
    guardar_ogg("musica_jefe", tema_jefe())
    guardar_ogg("victoria", fanfarria())
    guardar_ogg("musica_montana", tema_montana())
    guardar_ogg("musica_jefe2", tema_jefe2())
    guardar_ogg("musica_volcan", tema_volcan())
    guardar_ogg("musica_jefe3", tema_jefe3())
    guardar_ogg("musica_mapa", tema_mapa())
    guardar_ogg("musica_hogar", tema_hogar())
    guardar_ogg("musica_castillo", tema_castillo())
    sfx()
    print("Audio generado en", AUDIO)
