#!/usr/bin/env bash
# Exporta el juego para Windows (.exe) y para el navegador (web, con botones táctiles en celular).
# Uso: tools/exportar.sh <ruta_a_godot_4.3> <carpeta_de_salida>
# Requiere las "plantillas de exportación" de Godot 4.3 instaladas.
set -euo pipefail
GODOT="$1"
SALIDA="$2"
cd "$(dirname "$0")/.."
mkdir -p "$SALIDA/web" "$SALIDA/windows"
"$GODOT" --headless --import
"$GODOT" --headless --export-release "Web" "$SALIDA/web/index.html"
"$GODOT" --headless --export-release "Windows" "$SALIDA/windows/Los Ninos Adventure.exe"
touch "$SALIDA/web/.nojekyll"
cat > "$SALIDA/windows/COMO JUGAR.txt" <<'TXT'
LOS ÑIÑOS ADVENTURE

1. Haz doble clic en "Los Ninos Adventure.exe".
2. Si Windows muestra "Windows protegió tu PC":
   haz clic en "Más información" y luego en "Ejecutar de todas formas".
   (Sale porque el juego es casero y no está "firmado"; es seguro.)

Controles: A/D o flechas moverse, Espacio saltar, J atacar, K súper,
Q/E o 1-9 y 0 cambiar personaje, R reiniciar, Esc menú.
TXT
(cd "$SALIDA/windows" && rm -f ../LosNinosAdventure-Windows.zip && zip -q -9 ../LosNinosAdventure-Windows.zip ./*)
cp "$SALIDA/LosNinosAdventure-Windows.zip" "$SALIDA/web/"
echo "Listo: $SALIDA/web (subir a la rama gh-pages) y $SALIDA/LosNinosAdventure-Windows.zip"
