# Sesión 9 — DHCP con relay y DNS

**Objetivo:** que hosts de dos subredes distintas obtengan su configuración de **un solo** servidor DHCP ubicado en otra red, y que resuelvan nombres del dominio interno.

```
 h1 (LAN A 10.0.10.0/24) ─eth1─┐
                               r1 ─eth3── srv 10.0.99.10  (dnsmasq: DHCP + DNS)
 h2 (LAN B 10.0.20.0/24) ─eth2─┘  relay
```

```bash
cd labs/s09-dhcp-dns
sudo containerlab deploy
```

Revisa los dos archivos de configuración: `srv-dnsmasq.conf` (servidor) y `relay.conf` (relay en r1).

## 1. El problema: el broadcast no cruza el router

Deja una captura corriendo en el lado del servidor y pide una IP desde h1:

```bash
../../scripts/capturar.sh clab-s09-srv eth1 "port 67 or port 68"     # terminal 1
docker exec -it clab-s09-h1 udhcpc -i eth1 -n -q -t 3                # terminal 2: falla
```

El DISCOVER sale de h1 hacia 255.255.255.255, pero no llega al servidor. ¿Por qué?

## 2. Activar el relay en r1

```bash
docker exec clab-s09-r1 dnsmasq --conf-file=/lab/relay.conf
```

## 3. Probar de nuevo

```bash
docker exec -it clab-s09-h1 udhcpc -i eth1 -q
docker exec -it clab-s09-h1 ip addr show eth1
docker exec -it clab-s09-h1 ip route
docker exec -it clab-s09-h1 cat /etc/resolv.conf
```

Haz lo mismo con h2 y compara: cada uno recibió una IP de su propio ámbito y su propio gateway.

## 4. Analizar el DORA

Captura al mismo tiempo en `clab-s09-r1 eth1` (lado del host) y en `clab-s09-srv eth1` (lado del servidor) y renueva la IP de h1. Compara los dos lados:

- Del lado del host: origen 0.0.0.0, destino broadcast.
- Del lado del servidor: unicast desde 10.0.10.1, con el campo **Relay agent IP address (giaddr)** lleno.

Explica cómo usa el servidor ese campo para elegir el ámbito.

## 5. DNS

```bash
docker exec -it clab-s09-h1 nslookup srv.redes2.local
docker exec -it clab-s09-h2 ping -c 2 web.redes2.local
docker exec -it clab-s09-srv cat /tmp/dnsmasq.log | tail -20
```

## Tarea

1. Crea una reserva para h1 (siempre `10.0.10.50`) con `dhcp-host` en `srv-dnsmasq.conf`. Para obtener la MAC usa `ip link show eth1` en h1. Reinicia dnsmasq en srv (`pkill dnsmasq; dnsmasq --conf-file=/lab/dnsmasq.conf`) y renueva.
2. Agrega el registro `impresora.redes2.local`.
3. Escribe la configuración equivalente en Cisco IOS (`ip dhcp pool`, `ip helper-address`).
