# Los Ñiños Adventure — notas para Claude

Proyecto de Rukia ("Topo"): plataformero 2D pixel art en Godot 4.3 con su grupo de amigos.
Ella no es programadora: explicar en español, simple y paso a paso.

## Al terminar CADA cambio (pedido explícito de la usuaria)
1. Correr las pruebas (tools/prueba_*.tscn, tools/bot_*.tscn) en modo headless.
2. Commit y push a `main`.
3. **Exportar y publicar SIEMPRE el .exe y la versión web/celular:**
   - `tools/exportar.sh <godot> <carpeta>` (necesita las plantillas de exportación 4.3).
   - Subir el contenido de `<carpeta>/web` (incluye el ZIP de Windows) a la rama `gh-pages`.
   - Links: https://rukiatopo.github.io/LosNinosAdventure/ y
     https://rukiatopo.github.io/LosNinosAdventure/LosNinosAdventure-Windows.zip
4. Avisarle con qué hay de nuevo, los links y capturas.

## Detalles útiles
- Los mapas de niveles son .txt en `niveles/` (se generan con tools/generar_nivel_0X.py).
- El arte se genera con tools/generar_sprites.py y tools/generar_mundo.py; la música con tools/generar_musica.py.
- La versión web no trae flechas Unicode en la letra: no usarlas en textos del juego.
- La partida se guarda solo con Teddy (user://partida.cfg).
