#!/usr/bin/env bash
# Switch simple (sin VLANs ni STP): une en un bridge los puertos indicados.
# Uso: bash bridge.sh eth1 eth2 eth3 ...
#      bash bridge.sh            (sin argumentos: todos los ethN menos eth0)
set -e
PUERTOS="$*"
[ -n "$PUERTOS" ] || PUERTOS=$(ls /sys/class/net | grep -E '^eth[1-9][0-9]*$')
ip link add br0 type bridge
for p in $PUERTOS; do
  ip link set "$p" master br0
  ip link set "$p" up
done
ip link set br0 up
