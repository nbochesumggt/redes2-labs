#!/usr/bin/env bash
# Switch con Spanning Tree (802.1D) activado.
# forward_delay 400 = 4 s (el valor por defecto es 15 s) para que la
# convergencia se pueda observar en clase sin esperar tanto.
set -e

ip link add br0 type bridge stp_state 1 forward_delay 400 hello_time 200
# Agrega al bridge todos los puertos ethN que tenga el switch (menos eth0, la de gestion)
for p in $(ls /sys/class/net | grep -E '^eth[1-9][0-9]*$'); do
  ip link set "$p" master br0
  ip link set "$p" up
done
ip link set br0 up
