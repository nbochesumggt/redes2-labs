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

Haz lo mismo en r3 hacia `192.168.1.0/24` por r2 (y en r2 deja las rutas necesarias para el tránsito). Luego:

```bash
docker exec -it clab-s04-h1 ping 192.168.3.10                 # déjalo corriendo
docker exec clab-s04-r1 ip link set eth2 down                 # cae el enlace principal
docker exec -it clab-s04-r1 vtysh -c "show ip route 192.168.3.0/24"
docker exec -it clab-s04-h1 traceroute 192.168.3.10           # ahora pasa por r2
docker exec clab-s04-r1 ip link set eth2 up                   # vuelve el principal
```

Responde: ¿por qué la ruta flotante no aparece en la tabla mientras el enlace principal está arriba?

## 5. Guardar

En cada router: `write memory`. Tus configuraciones quedan en `rX/frr.conf`.

## Tarea

Resume las tres LAN `192.168.1.0/24`, `192.168.2.0/24` y `192.168.3.0/24` en **una sola** ruta para un router externo. Indica el prefijo más pequeño que las contiene y qué direcciones de más incluye.
