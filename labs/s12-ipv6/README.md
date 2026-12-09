# Sesión 12 — IPv6 y doble pila

**Objetivo:** llevar la red a doble pila IPv4/IPv6, con hosts autoconfigurados por SLAAC y rutas IPv6 aprendidas por OSPFv3.

```
                 r2
 2001:db8:12::/64  \  2001:db8:23::/64
               /    \
 h1 ── r1 ──────────── r3 ── h3
 2001:db8:1::/64  2001:db8:13::/64  2001:db8:3::/64
```

| Router | Loopback | eth1 | eth2 | eth3 (LAN) |
| --- | --- | --- | --- | --- |
| r1 | 2001:db8:ffff::1 | 2001:db8:12::1 | 2001:db8:13::1 | 2001:db8:1::1 |
| r2 | 2001:db8:ffff::2 | 2001:db8:12::2 | 2001:db8:23::1 | — |
| r3 | 2001:db8:ffff::3 | 2001:db8:23::2 | 2001:db8:13::2 | 2001:db8:3::1 |

IPv4 y OSPFv2 ya funcionan (son los mismos de la sesión 4). **r1** ya tiene OSPFv3 y el Router Advertisement; tú completas **r2** y **r3**.

```bash
cd labs/s12-ipv6
sudo containerlab deploy
```

## 1. Direcciones link-local y SLAAC

```bash
docker exec clab-s12-h1 ip -6 addr show eth1
```

Debes ver **dos** direcciones: una `fe80::…` (link-local, siempre existe) y una `2001:db8:1::…` obtenida por SLAAC a partir del RA de r1. Identifica cómo se formó la parte de interfaz (¿EUI-64 a partir de la MAC o aleatoria?).

```bash
docker exec clab-s12-h1 ip -6 route        # la ruta por defecto apunta a una fe80:: de r1
docker exec clab-s12-h1 ip -6 neigh        # NDP: el reemplazo de ARP
```

## 2. Capturar NDP y RA

```bash
../../scripts/capturar.sh clab-s12-r1 eth3 icmp6
```

Ubica: Router Advertisement (tipo 134) con el prefijo, Neighbor Solicitation (135) y Neighbor Advertisement (136). ¿A qué dirección multicast se envía el RA?

## 3. Completa r2 y r3

En r2, por ejemplo:

```
configure terminal
router ospf6
 ospf6 router-id 2.2.2.2
exit
interface lo
 ipv6 ospf6 area 0
interface eth1
 ipv6 ospf6 area 0
interface eth2
 ipv6 ospf6 area 0
end
write memory
```

En r3 haz lo mismo y agrega el RA en `eth3` (copia el bloque de r1 cambiando el prefijo).

## 4. Verificar

```
show ipv6 ospf6 neighbor
show ipv6 route ospf6
```

```bash
H3=$(docker exec clab-s12-h3 ip -6 addr show eth1 scope global | awk '/inet6/{print $2}' | cut -d/ -f1)
docker exec -it clab-s12-h1 ping -6 -c 3 $H3
docker exec -it clab-s12-h1 mtr -6 -r -c 3 $H3          # traza de saltos en IPv6
docker exec -it clab-s12-h1 ping -c 3 192.168.3.10        # IPv4 sigue funcionando: doble pila
```

## Tarea

Te asignan `2001:db8:cafe::/48` para la empresa del proyecto final. Diseña el plan: un /64 por cada VLAN y enlace, un bloque para loopbacks y la justificación de cómo agrupaste los /64 (por sede, por tipo).
