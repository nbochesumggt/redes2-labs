# Sesión 5 — OSPF en un área

**Objetivo:** que los cuatro routers aprendan todas las redes con OSPF (área 0), entender la elección de DR/BDR y controlar el camino con el costo.

```
 h1 ── r1 ──┐
            │  10.0.0.0/24 (segmento compartido, sw1)
       r2 ──┴── r3
         \        \
 10.0.24.0/30   10.0.34.0/30
           \      /
              r4 ── h4
```

| Router | Router-ID (lo) | Interfaces |
| --- | --- | --- |
| r1 | 1.1.1.1 | eth1 10.0.0.1/24 · eth2 192.168.1.1/24 (LAN) |
| r2 | 2.2.2.2 | eth1 10.0.0.2/24 · eth2 10.0.24.1/30 |
| r3 | 3.3.3.3 | eth1 10.0.0.3/24 · eth2 10.0.34.1/30 |
| r4 | 4.4.4.4 | eth1 10.0.34.2/30 · eth2 10.0.24.2/30 · eth3 192.168.4.1/24 (LAN) |

```bash
cd labs/s05-ospf
sudo containerlab deploy
```

## 1. OSPF en r1 (guiado)

```
docker exec -it clab-s05-r1 vtysh
configure terminal
router ospf
 ospf router-id 1.1.1.1
 network 10.0.0.0/24 area 0
 network 192.168.1.0/24 area 0
 network 1.1.1.1/32 area 0
exit
interface eth2
 ip ospf passive
end
```

`ip ospf passive` en `eth2`: anuncia la LAN pero no envía Hello hacia los hosts (en Cisco: `passive-interface g0/1` dentro de `router ospf`).

## 2. Configura r2, r3 y r4 (tú)

Mismo patrón. Recuerda las interfaces pasivas en las LAN.

## 3. Verificar

```
show ip ospf neighbor          # estado Full = vecindad completa
show ip ospf interface eth1    # quién es DR y BDR en el segmento compartido
show ip ospf database          # LSA tipo 1 (router) y tipo 2 (network)
show ip route ospf             # rutas con "O"
```

```bash
docker exec -it clab-s05-h1 ping -c 3 192.168.4.10
docker exec -it clab-s05-h1 traceroute 192.168.4.10
```

> En un segmento compartido OSPF espera unos 40 segundos (el *Wait timer*) antes de elegir DR y BDR. Si al principio ves `2-Way` o `ExStart`, espera.

Anota: ¿quién quedó como DR? ¿Por qué? (pista: prioridad y router-id).

## 4. Cambiar el camino con el costo

Revisa por dónde va `h1 → h4` con `traceroute`. Ahora sube el costo del enlace que usa para forzar el otro camino, por ejemplo en r3:

```
interface eth2
 ip ospf cost 100
```

Repite el `traceroute` y revisa `show ip route 192.168.4.0/24`.

## 5. Capturar los Hello

```bash
../../scripts/capturar.sh clab-s05-r1 eth1 "ip proto 89"
```

En Wireshark ubica: Hello Interval, Dead Interval, Router Priority, Designated Router y la lista de vecinos.

## 6. Guardar y destruir

`write memory` en cada router, luego `sudo containerlab destroy`.

## Tarea

Con capturas, explica cómo se eligió el DR del segmento `10.0.0.0/24`. Después cambia `ip ospf priority` en otro router para que sea DR y muestra qué hay que hacer para que el cambio surta efecto.
