# Sesión 10 — NAT y PAT

**Objetivo:** dar salida a Internet a una red privada con PAT y publicar un servidor interno con NAT de destino.

```
 h1   192.168.1.10 ─┐
                    sw ── r1 ──────────── isp ──── inet 203.0.113.10
 web1 192.168.1.20 ─┘    borde  198.51.100.0/30      ("Internet")
```

El ISP **no** tiene ruta hacia `192.168.1.0/24`: las direcciones privadas no se enrutan en Internet.

```bash
cd labs/s10-nat
sudo containerlab deploy
```

## 1. Sin NAT

Captura en el servidor de Internet y haz una petición desde h1:

```bash
../../scripts/capturar.sh clab-s10-inet eth1 "tcp port 80 or icmp"   # terminal 1
docker exec -it clab-s10-h1 ping -c 2 203.0.113.10                   # terminal 2
```

Abre la captura: el Echo Request **sí llega** a inet con origen 192.168.1.10, pero la respuesta nunca vuelve. ¿Por qué?

## 2. Activar NAT

Lee `nat.nft` y aplícalo en r1:

```bash
docker exec clab-s10-r1 nft -f /lab/nat.nft
docker exec clab-s10-r1 nft list ruleset
```

## 3. Probar PAT

```bash
docker exec -it clab-s10-h1 ping -c 2 203.0.113.10
docker exec -it clab-s10-h1 curl -s http://203.0.113.10
docker exec -it clab-s10-web1 curl -s http://203.0.113.10
```

Captura de nuevo en `inet`. ¿Con qué IP de origen llegan ahora los paquetes de h1 y de web1?

Mira la tabla de traducciones (equivalente a `show ip nat translations`):

```bash
docker exec -it clab-s10-h1 sh -c "curl -s http://203.0.113.10 >/dev/null; curl -s http://203.0.113.10 >/dev/null"
docker exec clab-s10-r1 conntrack -L -p tcp
```

Ubica el puerto de origen original y el traducido de cada conexión: eso es la "P" de PAT.

## 4. Publicar el servidor interno

Desde Internet, el servidor web1 se alcanza por la IP pública de r1:

```bash
docker exec -it clab-s10-inet curl -s http://198.51.100.2
```

Debe responder `web1 - servidor INTERNO publicado por NAT`. Captura en `clab-s10-r1 eth2` y en `clab-s10-r1 eth1` al mismo tiempo y compara la IP de destino.

## Tarea

1. Publica también el puerto 8080 de la IP pública hacia el puerto 80 de h1 (corre `busybox-extras httpd -p 80 -h /www` en h1).
2. Escribe la configuración equivalente en Cisco IOS: `ip nat inside`/`outside`, una ACL, el `overload` y el NAT estático de puerto.
3. Investiga qué es CGNAT y por qué muchos ISP de la región lo usan.
