#!/usr/bin/env bash
# Instala Godot (y opcionalmente plantillas de exportación) verificando el SHA-512 oficial.
#   herramientas/instalar_godot.sh                      -> solo el editor
#   herramientas/instalar_godot.sh "web_nothreads_*"    -> editor + plantillas que calcen con el patrón
set -euo pipefail
VERSION="${GODOT_VERSION:-4.7.2}"
DESTINO="${GODOT_DIR:-$HOME/godot}"
BASE="https://github.com/godotengine/godot/releases/download/${VERSION}-stable"
BIN="Godot_v${VERSION}-stable_linux.x86_64"

mkdir -p "$DESTINO"
cd "$DESTINO"
curl -fsSLo SHA512-SUMS.txt "$BASE/SHA512-SUMS.txt"

if [ ! -x "$BIN" ]; then
  curl -fsSLO "$BASE/$BIN.zip"
  grep " $BIN.zip\$" SHA512-SUMS.txt | sha512sum -c -
  unzip -q "$BIN.zip" && rm "$BIN.zip"
fi
ln -sf "$DESTINO/$BIN" "$DESTINO/godot"

if [ "$#" -gt 0 ]; then
  PLANTILLAS="$HOME/.local/share/godot/export_templates/${VERSION}.stable"
  if [ ! -f "$PLANTILLAS/version.txt" ]; then
    TPZ="Godot_v${VERSION}-stable_export_templates.tpz"
    curl -fsSLO "$BASE/$TPZ"
    grep " $TPZ\$" SHA512-SUMS.txt | sha512sum -c -
    patrones=("templates/version.txt")
    for p in "$@"; do patrones+=("templates/$p"); done
    unzip -q "$TPZ" "${patrones[@]}" && rm "$TPZ"
    mkdir -p "$PLANTILLAS"
    mv templates/* "$PLANTILLAS/" && rmdir templates
  fi
fi

if [ -n "${GITHUB_PATH:-}" ]; then
  echo "$DESTINO" >> "$GITHUB_PATH"
fi
"$DESTINO/godot" --version
