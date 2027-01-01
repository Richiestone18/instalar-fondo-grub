#!/usr/bin/env bash
# Instala instalar-fondo-grub en /usr/local/sbin (Debian y derivados).
#   curl -fsSL https://raw.githubusercontent.com/Richiestone18/instalar-fondo-grub/main/install-instalar-fondo-grub.sh | sudo bash
set -euo pipefail

NOMBRE="instalar-fondo-grub"
REPO="Richiestone18/$NOMBRE"
URL="https://raw.githubusercontent.com/$REPO/main/$NOMBRE.sh"
DESTINO="/usr/local/sbin/$NOMBRE"
TMP=$(mktemp)
trap 'rm -f "$TMP"' EXIT

morir() { echo "ERROR: $*" >&2; exit 1; }

if [ "$(id -u)" -ne 0 ]; then
    if command -v sudo >/dev/null 2>&1 && sudo -n true 2>/dev/null; then exec sudo -n "$0" "$@"; fi
    morir "instala con sudo: curl -fsSL .../install-$NOMBRE.sh | sudo bash"
fi

echo "Bajando $NOMBRE desde $REPO..."
curl -fsSL "$URL" -o "$TMP" || morir "no pude descargar $URL"
[ -s "$TMP" ] || morir "el archivo bajo vacio"
bash -n "$TMP" || morir "el script bajo con errores de sintaxis"

install -m 0755 "$TMP" "$DESTINO"
echo "Instalado en $DESTINO"
echo
echo "Aplica el fondo:   sudo $NOMBRE"
echo "Ayuda:             sudo $NOMBRE --help"
echo "Deshace:           sudo $NOMBRE --restaurar"
