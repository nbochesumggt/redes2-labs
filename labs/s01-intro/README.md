# Sesión 1 — Repaso de Redes I y laboratorio como código

**Objetivo:** tener tu Codespace funcionando, desplegar tu primera topología y capturar tráfico.

```
 h1 192.168.10.10/24 ──eth1── r1 ──eth2── h2 192.168.20.10/24
                     .1                .1
```

## 1. Desplegar el laboratorio

```bash
cd labs/s01-intro
sudo containerlab deploy
sudo containerlab inspect        # muestra los nodos y su estado
```

Containerlab lee `topology.clab.yml` y crea un contenedor por nodo. Abre el archivo y ubica: los nodos, la imagen de cada uno y los enlaces (`links`).

## 2. Entrar al router

```bash
docker exec -it clab-s01-r1 vtysh
```

Dentro de `vtysh` los comandos son casi iguales a Cisco IOS:

```
show running-config
show interface brief
show ip route
```

Responde: ¿qué significa la `C` en `show ip route`? ¿Por qué el router ya conoce las dos redes sin que configures rutas?

## 3. Probar conectividad

```bash
docker exec -it clab-s01-h1 ping -c 4 192.168.20.10
docker exec -it clab-s01-h1 traceroute 192.168.20.10
docker exec -it clab-s01-h1 ip neigh        # tabla ARP de h1
```

## 4. Capturar tráfico

En una terminal:

```bash
../../scripts/capturar.sh clab-s01-r1 eth1
```

En otra terminal, repite el ping. Detén la captura con `Ctrl+C`. El archivo queda en `capturas/`. Descárgalo (clic derecho > Download) y ábrelo con Wireshark.

Identifica en la captura: la solicitud y respuesta ARP, y los paquetes ICMP Echo Request/Reply. Anota las direcciones MAC de origen y destino de cada uno.

## 5. Configurar desde vtysh

Agrega una descripción y una interfaz de loopback:

```
docker exec -it clab-s01-r1 vtysh
configure terminal
interface lo
 ip address 1.1.1.1/32
exit
write memory
```

`write memory` guarda en `r1/frr.conf`, dentro del repositorio. Revisa el archivo con `git diff`.

## 6. Destruir el laboratorio

```bash
sudo containerlab destroy
```

## Tarea

1. Agrega un tercer host `h3` en la red `192.168.30.0/26` conectado a `r1:eth3`. Debes editar el `.clab.yml` y el `frr.conf`.
2. Entrega la captura del ping de `h1` a `h3` y el `git diff` de tus cambios.

## Equivalencias con Cisco IOS

| Cisco IOS | FRR (vtysh) |
| --- | --- |
| `enable` / `configure terminal` | `configure terminal` (ya entras en modo privilegiado) |
| `interface g0/0` | `interface eth1` |
| `ip address 192.168.10.1 255.255.255.0` | `ip address 192.168.10.1/24` |
| `no shutdown` | no hace falta (Containerlab levanta las interfaces) |
| `show ip interface brief` | `show interface brief` |
| `copy running-config startup-config` | `write memory` |
