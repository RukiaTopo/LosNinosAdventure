# Los Ñiños Adventure 🎮

Plataformero 2D en pixel art protagonizado por nuestro grupo de amigos:
**Conejito, Pavito, Tortugo, Chivo, Cris y Topo**
(¡y Clau y Mariel, que se desbloquean al derrotarlas como jefas del Nivel 1!).

## Cómo jugar

1. Instala **Godot 4.3 o superior** (gratis): https://godotengine.org/download
2. Abre Godot → **Importar** → elige el archivo `project.godot` de esta carpeta.
3. Pulsa **F5** (o el botón ▶ arriba a la derecha).

## Controles

| Acción | Teclado | Mando |
|---|---|---|
| Moverse | A / D o ← / → | Stick / cruceta |
| Saltar | Espacio, W o ↑ | A |
| Ataque básico | J o Z | X |
| Súper poder | K o X | Y / B |
| Cambiar personaje | Q / E o teclas 1-8 | LB / RB |
| Escarbar hacia abajo (Topo) | mantener S/↓ + súper | |
| Reiniciar nivel | R | Back |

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

Los faroles son **puntos de control**: si pierdes, vuelves al último que encendiste.
El progreso (personajes desbloqueados) se guarda solo.

## Estructura del proyecto

```
data/personajes.json     ← datos de los 6 personajes (stats, ataques, poderes)
docs/personajes.md       ← ficha de personajes para leer
niveles/nivel_01.txt     ← ¡el nivel es un mapa de texto! (leyenda dentro)
assets/sprites/          ← pixel art (provisional, se puede reemplazar)
assets/audio/            ← música 8-bit y efectos (generados por tools/generar_musica.py)
scripts/                 ← código del juego (GDScript)
scenes/main.tscn         ← escena principal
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
`A` reja de la arena, `1` Clau, `2` Mariel. La leyenda completa está dentro del archivo.
