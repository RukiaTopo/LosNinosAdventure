# Los Ñiños Adventure 🎮

Plataformero 2D en pixel art protagonizado por nuestro grupo de amigos:
**Conejito, Pavito, Tortugo, Chivo, Cris y Topo**
¡y además se desbloquean **Clau y Mariel** (jefas del Nivel 1) y **Benjis y Nati**
(jefes del Nivel 2)!

## Cómo jugar

1. Instala **Godot 4.3 o superior** (gratis): https://godotengine.org/download
2. Abre Godot → **Importar** → elige el archivo `project.godot` de esta carpeta.
3. Pulsa **F5** (o el botón ▶ arriba a la derecha).
4. En la pantalla de título elige el nivel con ↑ ↓ y pulsa **Enter**.

> **¿Ya tenías una versión anterior?** Descarga el ZIP nuevo, descomprímelo
> (puedes borrar la carpeta vieja) e impórtalo igual que antes. Tu progreso
> (personajes desbloqueados) se guarda aparte, así que no se pierde.

## Controles

| Acción | Teclado | Mando |
|---|---|---|
| Moverse | A / D o ← / → | Stick / cruceta |
| Saltar | Espacio, W o ↑ | A |
| Ataque básico | J o Z | X |
| Súper poder | K o X | Y / B |
| Cambiar personaje | Q / E o teclas 1-9 y 0 | LB / RB |
| Agacharse (Benjis) | mantener S / ↓ | |
| Escarbar hacia abajo (Topo) | mantener S/↓ + súper | |
| Reiniciar nivel | R | Back |
| Siguiente nivel (al ganar) | Enter | Start |
| Volver al menú | Esc | |

## Nivel 1: cada amigo tiene su momento

| Obstáculo | Quién lo supera |
|---|---|
| Muro de tierra blanda | 🦫 **Topo** escarba (K) |
| Muro alto | 🐐 **Chivo** trepa (empuja contra la pared y mantén Espacio) |
| Sello maldito morado | 🐰 **Conejito** con su Despertar Milenario (K), tocándolo |
| Estrellas ocultas | 🦃 **Pavito** las revela con su Auditoría (K) |
| Pasillo de pinchos | 🐢 **Tortugo** rueda con su Caparazón Viajero (K) |
| El Supervisor (ojo gigante) | 🍄 **Cris** pasa camuflado (K) |
| Muchos Trámites juntos | 🐐 **Chivo** con el Paper Definitivo (K) |
| **Jefas: Clau 🐱 y Mariel 🐈** | ¡Todos! Hay que derrotar a las dos |

## Nivel 2: La Montaña Ardiente

Una escalada en zigzag: sube por los huecos del techo. Mientras más alto,
más rojo el cielo, más brasas... ¡y más fuego!

| Obstáculo | Quién lo supera |
|---|---|
| Chorros de fuego | ¡Todos! Pasa cuando se apagan (parpadean antes de encenderse) |
| Tierra blanda | 🦫 **Topo** escarba (K) |
| Pared altísima | 🐐 **Chivo** trepa |
| Sello maldito | 🐰 **Conejito** con su Despertar Milenario (K) |
| Río de lava | 🐢 **Tortugo** rueda con su Caparazón (K) |
| El Supervisor | 🍄 **Cris** pasa camuflado (K) |
| Mar de lava enorme | 🦃 **Pavito** sube a las plataformas y planea (mantén Espacio) |
| Estrellas ocultas | 🦃 **Pavito** con su Auditoría (K) |
| Pasadizo bajito (secreto, al inicio) | 🦦 **Benjis** se agacha (S) — cuando ya lo tengas |
| **Jefes: Benjis 🦦 y Nati 🐕** | ¡Todos! Hay que derrotar a los dos |

**Benjis** (hurón, TENS): lanza jeringas certeras, embiste a toda velocidad,
tira meeples de juegos de mesa y se cura con un masaje (¡pégale para cortárselo!).
**Nati** (pastor alemán, agrónoma): dispara ráfagas de semillas, siembra plantas
con espinas y atropella con su tractor estilo GTA.

Los faroles son **puntos de control**: si pierdes, vuelves al último que encendiste.
El progreso (personajes desbloqueados) se guarda solo.

## Estructura del proyecto

```
data/personajes.json     ← datos de los 10 personajes (stats, ataques, poderes)
docs/personajes.md       ← ficha de personajes para leer
niveles/nivel_01.txt     ← ¡los niveles son mapas de texto! (leyenda dentro)
niveles/nivel_02.txt     ← la montaña (se genera con tools/generar_nivel_02.py)
assets/sprites/          ← pixel art (provisional, se puede reemplazar)
assets/audio/            ← música 8-bit y efectos (generados por tools/generar_musica.py)
scripts/                 ← código del juego (GDScript)
scenes/titulo.tscn       ← pantalla de título (menú de niveles)
scenes/main.tscn         ← escena que arma el nivel elegido
tools/                   ← generador de sprites y bots de prueba
```

### Cambiar el arte
Los sprites de personajes están en `assets/sprites/personajes/` (64×16 px,
4 cuadros de 16×16: quieto, paso A, paso B, salto). Dibuja encima con
Aseprite / LibreSprite / Piskel respetando el tamaño y el juego los usará.

### Editar el nivel
Abre `niveles/nivel_01.txt` con cualquier editor de texto. Cada carácter es
un bloque: `#` suelo, `D` tierra blanda, `-` plataforma, `E` enemigo,
`*` estrella, `?` estrella secreta, `P` inicio, `F` meta, `i` cartel,
`M` sello maldito, `W` pinchos, `V` Supervisor, `C` punto de control,
`A` reja de la arena, `1` y `2` los jefes, `L` lava, `T` techo bajito,
`f` chorro de fuego. La leyenda completa está dentro del archivo.
Las líneas que empiezan con `;@` configuran el nivel (título, música, jefes y
textos de los carteles).
