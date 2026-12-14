#!/usr/bin/env bash
# Convierte el contenedor en un switch con VLANs (bridge de Linux con vlan_filtering)
#   eth1 = acceso VLAN 10
#   eth2 = acceso VLAN 20
#   eth3 = troncal 802.1Q (VLAN 10 y 20 etiquetadas)
set -e

ip link add br0 type bridge vlan_filtering 1
ip link set br0 up

for p in eth1 eth2 eth3; do
  ip link set "$p" master br0
  ip link set "$p" up
  bridge vlan del dev "$p" vid 1        # quitamos la VLAN 1 por defecto
done

# Puertos de acceso: pvid = VLAN nativa del puerto, untagged = sale sin etiqueta
bridge vlan add dev eth1 vid 10 pvid untagged
bridge vlan add dev eth2 vid 20 pvid untagged

# Puerto troncal: las VLAN viajan etiquetadas
bridge vlan add dev eth3 vid 10
bridge vlan add dev eth3 vid 20
