# Sesión 4 — Tabla de enrutamiento y rutas estáticas

**Objetivo:** que las tres LAN se comuniquen con rutas estáticas, y que el tráfico entre r1 y r3 use un camino de respaldo cuando cae el enlace directo.

```
                 r2 ── h2  192.168.2.0/24
   10.0.12.0/30 /  \ 10.0.23.0/30
               /    \
 h1 ── r1 ──────────── r3 ── h3
 192.168.1.0/24  10.0.13.0/30  192.168.3.0/24
```

| Router | eth1 | eth2 | eth3 (LAN) |
| --- | --- | --- | --- |
| r1 | 10.0.12.1/30 → r2 | 10.0.13.1/30 → r3 | 192.168.1.1/24 |
| r2 | 10.0.12.2/30 → r1 | 10.0.23.1/30 → r3 | 192.168.2.1/24 |
| r3 | 10.0.23.2/30 → r2 | 10.0.13.2/30 → r1 | 192.168.3.1/24 |

```bash
cd labs/s04-estaticas
sudo containerlab deploy
```

## 1. Punto de partida

```bash
docker exec -it clab-s04-h1 ping -c 2 192.168.3.10     # falla
docker exec -it clab-s04-r1 vtysh -c "show ip route"   # solo redes conectadas
```

## 2. Rutas estáticas en r1 (guiado)

```
docker exec -it clab-s04-r1 vtysh
configure terminal
ip route 192.168.2.0/24 10.0.12.2
ip route 192.168.3.0/24 10.0.13.2
end
show ip route static
```

## 3. Completa r2 y r3 (tú)

Cada router necesita una ruta hacia cada LAN que no tiene conectada. Cuando termines, todos los hosts deben hacer ping entre sí. Usa `traceroute` para comprobar el camino.

## 4. Ruta flotante

El camino principal entre la LAN de r1 y la de r3 es el enlace directo `10.0.13.0/30`. Agrega en r1 una ruta de respaldo por r2 con **distancia administrativa 200**:

```
ip route 192.168.3.0/24 10.0.12.2 200
```

Haz lo mismo en r3 hacia `192.168.1.0/24` por r2 (`10.0.23.1`). Luego, con dos terminales:

```bash
docker exec -it clab-s04-h1 ping 192.168.3.10                  # terminal 1: déjalo corriendo
docker exec clab-s04-r1 ip link set eth2 down                  # terminal 2: cae el enlace principal
docker exec -it clab-s04-r1 vtysh -c "show ip route 192.168.3.0/24"
docker exec -it clab-s04-h1 traceroute -n 192.168.3.10
```

**¿El ping se detuvo y el traceroute no pasa del salto 1?** Revisa la salida de `show ip route`: la ruta de distancia 1 sigue como `best`, marcada `(recursive)` y resuelta por `172.20.20.1, via eth0`. Al caer eth2, FRR busca otra forma de llegar al next-hop y la encuentra en la ruta por defecto de la red de gestión, así que la ruta principal "sobrevive" y la flotante nunca entra. Haz lo mismo en r3.

**Solución: ruta estática completamente especificada** (next-hop + interfaz de salida). Si la interfaz cae, la ruta desaparece:

```
no ip route 192.168.3.0/24 10.0.13.2
ip route 192.168.3.0/24 10.0.13.2 eth2
```

En r3: `no ip route 192.168.1.0/24 10.0.13.1` y `ip route 192.168.1.0/24 10.0.13.1 eth2`. Repite la prueba: el traceroute debe mostrar 4 saltos por r2 y el TTL debe bajar de 62 a 61. Vuelve a levantar el enlace con `ip link set eth2 up`.

Responde: ¿por qué la ruta flotante no se instala en el kernel (`ip route`) mientras el enlace principal está arriba? ¿Detectaría r1 la falla si se cayera un cable del lado de r3 detrás de un switch?

## 5. Guardar

En cada router: `write memory`. Tus configuraciones quedan en `rX/frr.conf` (verifícalo con `sudo cat r1/frr.conf`). FRR reescribe el archivo con su propio usuario; antes de `git add`, devuélvelo al tuyo:

```bash
sudo chown -R $(whoami) labs/s04-estaticas
```
