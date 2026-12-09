# Sesión 8 — Parcial 1: práctica evaluada (60 minutos)

```
 h1 (V10) ─┐                                               ┌─ h3
           sw1 ══trunk══ r1 ── r2 ── r3 ── r4 ── sw2 ──────┤
 h2 (V20) ─┘                   │                           └─ h4
                              isp (203.0.113.1 = "Internet")
```

Los switches, los hosts y el ISP ya están listos. Los routers r1 a r4 solo tienen su `hostname`. En r1 ya existen las subinterfaces `eth1.10` y `eth1.20` en Linux.

```bash
cd labs/s08-parcial
sudo containerlab deploy
```

## Plan de direccionamiento

| Red | Prefijo | Área OSPF |
| --- | --- | --- |
| VLAN 10 (h1) | 192.168.10.0/24 — gateway .1 en r1 eth1.10 | 0 |
| VLAN 20 (h2) | 192.168.20.0/24 — gateway .1 en r1 eth1.20 | 0 |
| r1 eth2 – r2 eth1 | 10.0.12.0/30 (r1 .1, r2 .2) | 0 |
| r2 eth2 – r3 eth1 | 10.0.23.0/30 (r2 .1, r3 .2) | 0 |
| r3 eth2 – r4 eth1 | 10.1.34.0/30 (r3 .1, r4 .2) | 1 |
| LAN de r4 (eth2) | 192.168.40.0/24 — gateway .1 | 1 |
| r2 eth3 – isp eth1 | 198.51.100.0/30 (r2 .2, isp .1) | no se anuncia |

## Requerimientos (100 puntos)

| # | Requerimiento | Puntos |
| --- | --- | --- |
| 1 | Direcciones IP de todas las interfaces de r1 a r4 según el plan | 15 |
| 2 | h1 y h2 se comunican entre sí (inter-VLAN en r1) | 15 |
| 3 | OSPF con router-id 1.1.1.1 a 4.4.4.4, áreas según el plan y LAN pasivas | 25 |
| 4 | r3 funciona como ABR; en r1, `show ip ospf route` muestra las redes del área 1 como inter-área (`IA`) | 10 |
| 5 | Ruta por defecto en r2 hacia el ISP, propagada por OSPF al resto (`default-information originate`) | 20 |
| 6 | Todos los hosts llegan a 203.0.113.1 | 10 |
| 7 | Configuración guardada (`write memory`) en los cuatro routers | 5 |

## Evidencia a entregar

Ejecuta y entrega la salida completa:

```bash
for r in r1 r2 r3 r4; do
  docker exec clab-s08-$r vtysh -c "show ip ospf neighbor" -c "show ip route"
done > evidencia-parcial.txt
for h in h1 h2 h3 h4; do
  docker exec clab-s08-$h ping -c 2 203.0.113.1
done >> evidencia-parcial.txt
```

Además de `evidencia-parcial.txt`, entrega los archivos `r1/frr.conf` a `r4/frr.conf`.
