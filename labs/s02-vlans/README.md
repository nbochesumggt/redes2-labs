# Sesión 2 — VLANs y trunking 802.1Q

**Objetivo:** segmentar una LAN en dos VLANs y transportarlas entre dos switches por un enlace troncal.

```
 h1 192.168.10.11 (V10) ─eth1─┐            ┌─eth1─ h3 192.168.10.13 (V10)
                              sw1 ═eth3═══eth3═ sw2
 h2 192.168.20.12 (V20) ─eth2─┘   trunk    └─eth2─ h4 192.168.20.14 (V20)
```

Los switches son contenedores Linux con un *bridge* que entiende VLANs. Su configuración está en `switch.sh`: léelo antes de empezar.

## 1. Desplegar

```bash
cd labs/s02-vlans
sudo containerlab deploy
```

## 2. Revisar la configuración de VLANs

```bash
docker exec -it clab-s02-sw1 bridge vlan show
```

Debes ver `eth1` con VLAN 10 `PVID Egress Untagged` (acceso), `eth2` con VLAN 20 y `eth3` con 10 y 20 sin `Untagged` (troncal).

## 3. Probar la segmentación

```bash
docker exec -it clab-s02-h1 ping -c 3 192.168.10.13   # h1 -> h3, misma VLAN: responde
docker exec -it clab-s02-h1 ping -c 3 192.168.20.14   # h1 -> h4: falla (otra red y otra VLAN)
```

Prueba más difícil: cambia temporalmente la IP de h2 a la red de la VLAN 10 y haz ping a h1. ¿Responde? ¿Por qué no, si están en la misma red IP?

```bash
docker exec -it clab-s02-h2 ip addr add 192.168.10.99/24 dev eth1
docker exec -it clab-s02-h2 ping -c 3 192.168.10.11
```

## 4. Ver la etiqueta 802.1Q

```bash
../../scripts/capturar.sh clab-s02-sw1 eth3
```

Mientras captura, haz ping de h1 a h3 y de h2 a h4. En Wireshark abre un paquete y ubica la cabecera **802.1Q Virtual LAN**: anota el campo ID (VID) y el tamaño de la etiqueta.

Compara con una captura en `clab-s02-sw1 eth1`: ahí la trama **no** lleva etiqueta.

## 5. Tabla de direcciones MAC

```bash
docker exec -it clab-s02-sw1 bridge fdb show br br0 | grep -v permanent
```

Es el equivalente a `show mac address-table`.

## 6. Destruir

```bash
sudo containerlab destroy
```

## Tarea

1. Agrega la VLAN 30 (`192.168.30.0/24`) con un host nuevo en cada switch (`eth4`). Debes modificar `switch.sh` y el `.clab.yml`.
2. Escribe los comandos equivalentes en Cisco IOS para sw1 completo.

## Equivalencias con Cisco IOS

| Cisco IOS | Linux bridge |
| --- | --- |
| `vlan 10` | (la VLAN existe al asignarla a un puerto) |
| `switchport mode access` + `switchport access vlan 10` | `bridge vlan add dev eth1 vid 10 pvid untagged` |
| `switchport mode trunk` + `switchport trunk allowed vlan 10,20` | `bridge vlan add dev eth3 vid 10` y `vid 20` |
| `show vlan brief` | `bridge vlan show` |
| `show mac address-table` | `bridge fdb show` |
