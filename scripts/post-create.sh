#!/usr/bin/env bash
# Se ejecuta una sola vez, cuando se crea el Codespace.
set -euo pipefail
cd "$(dirname "$0")/.."

echo ">> Esperando a que Docker este listo..."
for i in $(seq 1 30); do
  docker info >/dev/null 2>&1 && break
  sleep 2
done

echo ">> Construyendo imagen redes2/linux (hosts, switches, servidores)..."
docker build -t redes2/linux:1.0 images/linux

echo ">> Construyendo imagen redes2/frr (routers)..."
docker build -t redes2/frr:1.0 images/frr

echo ">> Instalando Ansible..."
if command -v uv >/dev/null 2>&1; then
  uv tool install ansible-core || true
else
  python3 -m pip install --user --break-system-packages ansible-core
fi

mkdir -p capturas
chmod +x scripts/*.sh

echo ""
echo "Listo. Prueba con:  cd labs/s01-intro && sudo containerlab deploy"
