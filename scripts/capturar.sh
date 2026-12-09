#!/usr/bin/env bash
# Captura trafico de una interfaz de un nodo del lab y lo guarda en capturas/
# Uso:   ./scripts/capturar.sh <contenedor> <interfaz> [filtro]
# Ej.:   ./scripts/capturar.sh clab-s01-r1 eth1 icmp
# Detener con Ctrl+C. Luego, en el explorador de VS Code: clic derecho
# sobre el .pcap > Download, y abrirlo con Wireshark en tu computadora.
set -euo pipefail

if [ $# -lt 2 ]; then
  echo "Uso: $0 <contenedor> <interfaz> [filtro tcpdump]"
  echo "Contenedores activos:"
  docker ps --format '  {{.Names}}' | grep clab- || true
  exit 1
fi

NODO="$1"; IFACE="$2"; shift 2
DIR="$(dirname "$0")/../capturas"
mkdir -p "$DIR"
ARCHIVO="$DIR/${NODO}-${IFACE}-$(date +%H%M%S).pcap"

echo ">> Capturando en $NODO:$IFACE -> $ARCHIVO  (Ctrl+C para terminar)"
docker exec "$NODO" tcpdump -U -n -i "$IFACE" -w - "$@" > "$ARCHIVO"
