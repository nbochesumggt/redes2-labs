# Sesión 11 — ACLs, filtrado y segmentación

**Objetivo:** implementar una política de seguridad entre zonas y comprobar cada regla.

```
 u1  USUARIOS   10.1.10.10 ─eth1─┐
                                 r1 ─eth2── srv  SERVIDORES 10.1.20.10  (web :80, BD :3306)
 adm ADMIN      10.1.30.10 ─eth3─┘ firewall
```

## Matriz de flujos (lo que debe cumplirse)

| Origen ↓ / Destino → | Usuarios | Servidores | Admin |
| --- | --- | --- | --- |
| **Usuarios** | — | Solo TCP 80 a 10.1.20.10 | Denegado |
| **Servidores** | Solo respuestas | — | Solo respuestas |
| **Admin** | Permitido | Permitido | — |

```bash
cd labs/s11-firewall
sudo containerlab deploy
```

## 1. Antes del firewall: todo pasa

Llena esta tabla con ✓ o ✗ **antes** de aplicar reglas:

```bash
docker exec clab-s11-u1  curl -s -m 2 http://10.1.20.10         # u1 -> web
docker exec clab-s11-u1  nc -z -w 2 10.1.20.10 3306 && echo OK  # u1 -> BD
docker exec clab-s11-u1  ping -c 1 -W 1 10.1.30.10              # u1 -> admin
docker exec clab-s11-adm nc -z -w 2 10.1.20.10 3306 && echo OK  # admin -> BD
docker exec clab-s11-srv ping -c 1 -W 1 10.1.10.10              # servidor -> usuario
```

## 2. Aplicar la política

Lee `firewall.nft` línea por línea. Después:

```bash
docker exec clab-s11-r1 nft -f /lab/firewall.nft
docker exec clab-s11-r1 nft list ruleset
```

## 3. Probar cada regla

Repite las cinco pruebas del paso 1 y compara con la matriz. Luego revisa qué regla atrapó cada paquete:

```bash
docker exec clab-s11-r1 nft list chain inet filtro forward
```

Los `counter` muestran cuántos paquetes y bytes coincidieron con cada regla.

## 4. El orden importa

Mueve la regla `iifname "eth3" ... accept` al final, después del `counter comment "descartados"`. ¿Cambia algo? Ahora intenta lo mismo con una regla `drop` explícita antes de la de usuarios. Explica la diferencia entre la `policy drop` de la cadena y el *deny implícito* de una ACL de Cisco.

## 5. Reto

Los usuarios necesitan hacer `ping` al gateway `10.1.10.1` para diagnóstico, pero no a los servidores. ¿En qué cadena va esa regla y por qué no en `forward`? (pista: el tráfico hacia el propio router pasa por la cadena `input`).

## Tarea

Traduce la política a ACLs extendidas de Cisco IOS: indica en qué interfaz y en qué dirección (`in`/`out`) aplicarías cada una, y por qué una ACL estándar no basta.
