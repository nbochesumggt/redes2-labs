#!/usr/bin/env bash
# Crea la carpeta de configuracion de un router FRR nuevo dentro de un lab.
# Uso:  ./scripts/nuevo-router.sh labs/s01-intro r9
set -euo pipefail
LAB="$1"; R="$2"
RAIZ="$(dirname "$0")/.."
mkdir -p "$LAB/$R"
cp "$RAIZ/labs/common/daemons" "$RAIZ/labs/common/vtysh.conf" "$LAB/$R/"
[ -f "$LAB/$R/frr.conf" ] || printf 'frr defaults traditional\nhostname %s\nlog stdout\nip forwarding\nipv6 forwarding\n!\n' "$R" > "$LAB/$R/frr.conf"
echo "Creado $LAB/$R (daemons, vtysh.conf, frr.conf). Agregalo al .clab.yml con:"
echo "    $R:"
echo "      kind: linux"
echo "      image: redes2/frr:1.0"
echo "      binds:"
echo "        - $R:/etc/frr"
