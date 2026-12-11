# Los Ñiños Adventure 🎮

Plataformero 2D en pixel art protagonizado por nuestro grupo de amigos:
**Conejito, Pavito, Tortugo, Chivo, Cris y Topo**
¡y además se desbloquean **Clau y Mariel** (jefas del Nivel 1), **Benjis y Nati**
(jefes del Nivel 2) y **Anita, Caro y Maikol** (jefes del Nivel 3)!

## 🎮 Jugar sin instalar Godot

- **En el navegador o en el celular** (con botones en la pantalla):
  👉 https://rukiatopo.github.io/LosNinosAdventure/
  En el celular, ponlo **horizontal**. Funciona en Android y iPhone.
- **En Windows**: descarga
  👉 https://rukiatopo.github.io/LosNinosAdventure/LosNinosAdventure-Windows.zip
  Descomprímelo y haz doble clic en `Los Ninos Adventure.exe`. Si Windows dice
  "Windows protegió tu PC", elige **Más información → Ejecutar de todas formas**.

> El progreso del navegador y el del .exe se guardan por separado.

## Cómo jugar con Godot (para editar el juego)

1. Instala **Godot 4.3 o superior** (gratis): https://godotengine.org/download
2. Abre Godot → **Importar** → elige el archivo `project.godot` de esta carpeta.
3. Pulsa **F5** (o el botón ▶ arriba a la derecha).
4. Elige **Continuar** o **Nueva partida**: apareces en el mapa.

> **¿Ya tenías una versión anterior?** Descarga el ZIP nuevo, descomprímelo
> (puedes borrar la carpeta vieja) e impórtalo igual que antes. Tu progreso
> anterior (personajes desbloqueados y niveles) se carga con **Continuar**.

## 🗺️ El mapa

Después del título apareces en un mapita verde con caminos de tierra. Camina con
las flechas (o WASD) y pulsa **J** (ataque básico) frente a cada lugar para entrar:

| Lugar | Qué hay adentro |
|---|---|
| 🐩 **Casa de Teddy** | La casita kawaii de Teddy, el poodle beige. Háblale con **J** para **guardar la partida** (¡o para hacerle cariño!). |
| 🏪 **Tienda** | 🐭 **Gringo** (ratón rubio con lentes) vende **pociones** y 🐭 **Xelox** (ratón gris oscuro con lentes) vende **mejoras**. Se paga con estrellas. |
| 🏰 **Castillo** | Un salón con una puerta por nivel. Las puertas con reja todavía están bloqueadas. |

**Las estrellas son tu plata:** cuando terminas un nivel, las estrellas que juntaste
pasan a tu **monedero**. Puedes repetir niveles para juntar más.

**Guardar:** la partida se guarda **solo con Teddy**. Si cierras el juego sin
guardar, pierdes lo que hiciste desde la última vez (arriba a la izquierda dice
"Partida sin guardar" cuando tienes cambios).

### Tienda

| Objeto | Precio | Qué hace |
|---|---|---|
| 🧪 Poción de Cura | 5 ★ | Recupera 2 corazones. Úsala con **F** (máximo 9). |
| 🧪 Poción Ctrl+Z | 15 ★ | Automática: si pierdes todos los corazones, revives con la vida llena (máximo 3). |
| ❤️ Corazón de Silicio | 25 ★ / 45 ★ | +1 corazón máximo para toda la pandilla (se compra 2 veces). |
| 🧲 Imán USB | 20 ★ | Las estrellas cercanas vuelan hacia ti. |
| 👟 Zapatillas Gamer | 25 ★ | Corres 10% más rápido. |
| ⌨️ Teclado Mecánico | 30 ★ | El ataque básico se puede usar 25% más seguido. |
| 💾 RAM Extra | 35 ★ | El súper se recarga 30% más rápido. |
| 🛡️ Firewall | 40 ★ | Un escudo bloquea el primer golpe; se recarga en cada farol. |

Los precios y textos están en `data/tienda.json` (se pueden cambiar).

## Controles

| Acción | Teclado | Mando |
|---|---|---|
| Moverse | A / D o ← / → | Stick / cruceta |
| Saltar | Espacio, W o ↑ | A |
| Ataque básico | J o Z | X |
| Súper poder | K o X | Y / B |
| Cambiar personaje | Q / E o teclas 1-9 y 0 (Anita, Caro y Maikol: solo Q / E) | LB / RB |
| Agacharse (Benjis) | mantener S / ↓ | |
| Escarbar hacia abajo (Topo) | mantener S/↓ + súper | |
| Reiniciar nivel | R | Back |
| Tomar Poción de Cura | F | Clic stick izq. |
| Volver al castillo (al ganar) | Enter | Start |
| Salir del nivel al castillo | Esc | |
| **En el mapa:** caminar | Flechas o WASD | Stick / cruceta |
| **En el mapa:** entrar / hablar | J | X |
| **En el mapa:** salir de un lugar | Esc o K (o pisar la alfombra de la puerta) | |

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

## Nivel 3: El Volcán

En la cima de la montaña, un recorrido horizontal con un volcán en erupción de fondo.

| Obstáculo | Quién lo supera |
|---|---|
| Pozos de lava con **bolas de lava que saltan** | ¡Todos! Espera a que la bola baje y salta |
| **Lluvia de rocas volcánicas** | ¡Todos! Mira la sombra en el suelo y esquívala |
| Lago de lava con plataformas | ¡Todos! Salta de plataforma en plataforma |
| Río de lava | 🐢 **Tortugo** rueda (K) o 🦃 **Pavito** planea |
| Acantilado | 🐐 **Chivo** trepa |
| Mar de lava enorme | 🦃 **Pavito** planea desde lo alto del acantilado |
| **Mini jefa: Anita 🐹** (a mitad de camino) | ¡Todos! La reja no se abre hasta vencerla |
| **Jefes finales: Caro 🐰 y Maikol 🐶** | ¡Todos! Hay que derrotar a los dos |

**Anita** (hámster contadora, fan del k-pop): lanza abanicos de boletas, explota en
corazones, se pone a bailar una coreografía girando por la arena y a veces llora
con un k-drama (¡ahí recibe el doble de daño!).
**Caro** (conejita chiquitita, ñoña): salta muchísimo, lanza tubos de ensayo y carga
su **Rayo Ñoño**: cuando la veas brillar, ¡salta por encima del rayo!
**Maikol** (perrito negro, comida rápida): dispara papas fritas, lanza hamburguesas,
hace llover comida en la *hora punta* y una vez se come una hamburguesa para curarse.

Los faroles son **puntos de control**: si pierdes, vuelves al último que encendiste.
El progreso (personajes desbloqueados) se guarda solo.

## Estructura del proyecto

```
data/personajes.json     ← datos de los 13 personajes (stats, ataques, poderes)
docs/personajes.md       ← ficha de personajes para leer
niveles/nivel_01.txt     ← ¡los niveles son mapas de texto! (leyenda dentro)
niveles/nivel_02.txt     ← la montaña (se genera con tools/generar_nivel_02.py)
niveles/nivel_03.txt     ← el volcán (se genera con tools/generar_nivel_03.py)
assets/sprites/          ← pixel art (provisional, se puede reemplazar)
assets/audio/            ← música 8-bit y efectos (generados por tools/generar_musica.py)
scripts/                 ← código del juego (GDScript)
data/tienda.json         ← lo que venden Gringo y Xelox (precios y textos)
scenes/titulo.tscn       ← pantalla de título (Continuar / Nueva partida)
scenes/mundo.tscn        ← el mapa, la casa de Teddy, la tienda y el castillo
scenes/main.tscn         ← escena que arma el nivel elegido
tools/                   ← generadores, bots de prueba y exportar.sh (crea el .exe y la versión web)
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
`f` chorro de fuego, `b` lava con bola que salta, `R` roca que cae,
`a` / `z` rejas de entrada / salida de la mini arena, `3` la mini jefa. La leyenda completa está dentro del archivo.
Las líneas que empiezan con `;@` configuran el nivel (título, música, jefes y
textos de los carteles).
