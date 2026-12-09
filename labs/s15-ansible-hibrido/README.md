# Sesión 15 — Ansible y conexión híbrida con Azure

**Objetivo:** configurar OSPF en todo el lab desde un playbook y conectar el lab con la VNet de Azure de la sesión 14 por un túnel WireGuard.

```
                 r2 ── h2 192.168.2.0/24
                /  \
 h1 ── r1 ──────── r3 ── h3 192.168.3.0/24
       │
      wg0 10.200.0.2 ════ túnel WireGuard ════ vm-vpn 10.200.0.1 (Azure)
                                                 │  VNet 10.10.0.0/16
                                                 └─ vm-app (subnet-app)
```

**Requisito:** la infraestructura de la sesión 14 debe estar creada (`terraform apply`).

---

## Parte A — Ansible

```bash
cd labs/s15-ansible-hibrido
sudo containerlab deploy
cd ansible
```

1. Lee los tres archivos y explica qué hace cada uno:
   - `inventory.yml`: los datos de cada router (router-id, redes, interfaces pasivas).
   - `templates/ospf.conf.j2`: la plantilla Jinja2 que convierte esos datos en configuración.
   - `ospf.yml`: el playbook con las tareas.

2. Ejecuta el playbook:

   ```bash
   ansible-playbook ospf.yml
   cat build/r1-ospf.conf          # la configuración que generó la plantilla
   ```

3. Verifica:

   ```bash
   docker exec -it clab-s15-h2 ping -c 3 192.168.3.10
   docker exec clab-s15-r2 vtysh -c "show ip route ospf"
   ```

4. **Idempotencia:** ejecuta el playbook otra vez. ¿Cambia algo en los routers? Ahora agrega una red al inventario (por ejemplo, otra LAN en r3) y vuelve a ejecutarlo: un solo comando actualiza la red.

> En r1 la plantilla agregó `ip route 10.10.0.0/16 wg0` y `redistribute static`. La ruta queda **inactiva** hasta que exista la interfaz `wg0` (Parte B).

---

## Parte B — Túnel WireGuard hacia Azure

### 1. Claves de r1

```bash
docker exec clab-s15-r1 sh -c "umask 077; wg genkey | tee /etc/wireguard/r1.key | wg pubkey > /etc/wireguard/r1.pub"
docker exec clab-s15-r1 cat /etc/wireguard/r1.pub        # clave PÚBLICA de r1: cópiala
```

### 2. Agregar r1 como peer en Azure

```bash
cd ../../s14-terraform
VPN=$(terraform output -raw ip_publica_vpn)
ssh azureuser@$VPN sudo cat /etc/wireguard/server.pub     # clave PÚBLICA del servidor: cópiala
ssh azureuser@$VPN
```

Dentro de la VM:

```bash
sudo wg set wg0 peer <CLAVE_PUBLICA_R1> allowed-ips 10.200.0.2/32,192.168.0.0/16
sudo ip route add 192.168.0.0/16 dev wg0
sudo wg show
exit
```

`allowed-ips` cumple dos funciones: qué orígenes acepta del peer y hacia dónde envía por el túnel.

### 3. Configurar wg0 en r1

```bash
cd ../s15-ansible-hibrido
cp wireguard/wg0.conf.ejemplo wireguard/wg0.conf
# edita wireguard/wg0.conf y reemplaza los tres valores <...>
docker exec clab-s15-r1 wg-quick up wg0
docker exec clab-s15-r1 wg show                 # debe mostrar "latest handshake"
```

### 4. Probar de extremo a extremo

```bash
cd ../s14-terraform && APP=$(terraform output -raw ip_privada_app) && cd -
docker exec clab-s15-r1 ping -c 3 10.200.0.1                   # extremo del túnel
docker exec clab-s15-r1 vtysh -c "show ip route 10.10.0.0/16"  # la estática ahora está activa
docker exec clab-s15-r2 vtysh -c "show ip route 10.10.0.0/16"  # r2 la aprendió por OSPF como ruta externa
docker exec -it clab-s15-h2 ping -c 3 $APP                     # desde una LAN del lab hasta Azure
docker exec -it clab-s15-h2 traceroute $APP
```

Explica el camino completo del paquete de ida y de vuelta. Pista para la vuelta: revisa la tabla `rt-app` creada por Terraform.

### 5. Captura

```bash
../../scripts/capturar.sh clab-s15-r1 eth0 "udp port 51820"     # fuera del túnel: cifrado
../../scripts/capturar.sh clab-s15-r1 wg0 icmp                  # dentro del túnel: en claro
```

### 6. Cerrar la práctica

```bash
docker exec clab-s15-r1 wg-quick down wg0
sudo containerlab destroy
cd ../s14-terraform && terraform destroy
```

## Si el túnel no levanta

| Síntoma | Revisa |
| --- | --- |
| `wg show` sin *latest handshake* | IP y puerto del `Endpoint`, regla UDP 51820 del NSG, claves invertidas |
| Handshake OK, no hay ping a 10.200.0.1 | `Address` de cada lado y `allowed-ips` |
| Ping a 10.200.0.1 OK, no a vm-app | `ip_forward` en vm-vpn, NSG `nsg-app`, ruta `rt-app` |
| `wg-quick up` dice que falta el módulo | Avisa al docente: hay que usar la implementación en espacio de usuario (`wireguard-go`) |

## Tarea

Avance del proyecto final: el repositorio de tu grupo con el lab local desplegando, el código de Terraform y el playbook de Ansible funcionando.
