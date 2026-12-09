# Sesión 7 — BGP básico: cómo funciona Internet

**Objetivo:** conectar dos empresas (dos sistemas autónomos) a un ISP con eBGP y leer cómo se propagan los prefijos.

```
 h1 ── e1 (AS 65001) ──── isp (AS 65000) ──── e2 (AS 65002) ── h2
 10.1.0.0/24     172.16.1.0/30         172.16.2.0/30     10.2.0.0/24
                         lo 203.0.113.1 ("Internet")
```

- `isp` ya está configurado.
- `e1` ya está configurado: úsalo como ejemplo.
- `e2` solo tiene direcciones: **tú configuras BGP**.

```bash
cd labs/s07-bgp
sudo containerlab deploy
```

## 1. Analiza e1

```bash
docker exec -it clab-s07-e1 vtysh -c "show running-config"
docker exec -it clab-s07-e1 vtysh -c "show bgp summary"
docker exec -it clab-s07-e1 vtysh -c "show bgp ipv4 unicast"
```

Ubica: el AS propio, el vecino y su AS, el prefijo anunciado con `network`. En `show bgp ipv4 unicast` identifica la columna **Path**.

> `no bgp ebgp-requires-policy`: desde la versión 7.4, FRR exige una política (route-map) para aceptar y anunciar rutas eBGP, siguiendo el RFC 8212. En el lab la desactivamos para simplificar; en una red real se escribe la política.

## 2. Configura e2

Con el mismo patrón de e1: AS 65002, vecino `172.16.2.1` en el AS 65000 y anuncio de `10.2.0.0/24`.

## 3. Verifica

```
show bgp summary                 # el vecino debe mostrar prefijos recibidos (PfxRcd), no "Active" ni "Connect"
show bgp ipv4 unicast            # 10.1.0.0/24 con Path "65000 65001"
show ip route bgp
```

```bash
docker exec -it clab-s07-h2 ping -c 3 10.1.0.10
docker exec -it clab-s07-h2 ping -c 3 203.0.113.1
```

## 4. Observa el AS_PATH

En `isp`: `show bgp ipv4 unicast 10.1.0.0/24`. Compara con lo que ve e2 del mismo prefijo. ¿Qué agregó el ISP al AS_PATH al reenviarlo? ¿Para qué sirve eso (pista: bucles)?

## 5. Captura

```bash
../../scripts/capturar.sh clab-s07-isp eth2 "tcp port 179"
```

Reinicia la sesión con `clear bgp *` en e2 y ubica en Wireshark los mensajes OPEN, KEEPALIVE y UPDATE.

## Tarea

Agrega un enlace directo entre e1 y e2 (`172.16.12.0/30`) con su sesión eBGP. Explica qué camino prefiere cada empresa para llegar a la otra y por qué (atributo AS_PATH).
