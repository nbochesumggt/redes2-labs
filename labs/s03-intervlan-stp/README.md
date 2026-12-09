# Sesión 3 — Enrutamiento inter-VLAN y STP

Esta carpeta tiene **dos** laboratorios. Despliega uno a la vez indicando el archivo con `-t`.

---

## Parte A — Router-on-a-stick

```
 h1 192.168.10.11 (V10) ─┐
                         sw1 ══trunk══ r1   eth1.10 = 192.168.10.1
 h2 192.168.20.12 (V20) ─┘                 eth1.20 = 192.168.20.1
```

El switch usa el mismo `switch.sh` de la sesión 2. El router tiene **una sola** interfaz física hacia el switch y dos subinterfaces, una por VLAN.

```bash
cd labs/s03-intervlan-stp
sudo containerlab deploy -t a-intervlan.clab.yml
```

1. Revisa las subinterfaces en Linux y en FRR:

   ```bash
   docker exec -it clab-s03a-r1 ip -d link show eth1.10     # busca "vlan protocol 802.1Q id 10"
   docker exec -it clab-s03a-r1 vtysh -c "show interface brief"
   ```

2. Prueba el enrutamiento entre VLANs:

   ```bash
   docker exec -it clab-s03a-h1 ping -c 3 192.168.20.12
   docker exec -it clab-s03a-h1 traceroute 192.168.20.12   # el primer salto es el router
   ```

3. Captura en el trunk (`clab-s03a-sw1 eth3`) mientras haces el ping: verás **el mismo paquete dos veces**, una con VID 10 (subiendo al router) y otra con VID 20 (bajando). Explica por qué.

```bash
sudo containerlab destroy -t a-intervlan.clab.yml
```

---

## Parte B — Spanning Tree

```
          sw1
         /   \
       sw2 ── sw3        h1 en sw1, h2 en sw3
```

Hay un bucle físico. Sin STP, un solo broadcast daría vueltas para siempre (tormenta de difusión).

```bash
sudo containerlab deploy -t b-stp.clab.yml
sleep 10      # espera la convergencia (forward delay = 4 s)
```

1. Ubica el root bridge y el estado de cada puerto en los tres switches:

   ```bash
   for s in sw1 sw2 sw3; do echo "== $s"; docker exec clab-s03b-$s bridge link show; done
   docker exec clab-s03b-sw1 ip -d link show br0 | grep -o "root_id [^ ]*\|bridge_id [^ ]*\|root_port [^ ]*"
   ```

   Exactamente un puerto debe aparecer como `blocking`. Anota cuál es y explica por qué fue ese.

2. Elige tú el root bridge: dale a sw2 la prioridad más baja.

   ```bash
   docker exec clab-s03b-sw2 ip link set br0 type bridge priority 4096
   sleep 10
   for s in sw1 sw2 sw3; do echo "== $s"; docker exec clab-s03b-$s bridge link show; done
   ```

   ¿Cambió el puerto bloqueado?

3. Simula la caída de un enlace y observa la reconvergencia:

   ```bash
   docker exec -it clab-s03b-h1 ping 192.168.50.2          # déjalo corriendo
   docker exec clab-s03b-sw1 ip link set eth2 down         # en otra terminal
   ```

   ¿Cuántos pings se perdieron? Relaciónalo con los temporizadores de STP.

4. Captura las BPDU: `../../scripts/capturar.sh clab-s03b-sw1 eth1 stp`. Ubica en Wireshark el Root Identifier, el Bridge Identifier y el Root Path Cost.

```bash
sudo containerlab destroy -t b-stp.clab.yml
```

## Tarea

Cuadro comparativo de STP (802.1D), RSTP (802.1w) y MSTP (802.1s): tiempos de convergencia, estados de puerto y cuándo usar cada uno.
