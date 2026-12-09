# Redes de Computadoras II — Laboratorios

Universidad Mariano Gálvez de Guatemala · Centro Universitario de Jalapa

Laboratorios del curso con **Containerlab** (topologías como código), routers **FRRouting**, **Terraform/OpenTofu** para la nube (Azure for Students) y **Ansible** para automatizar. Todo corre en **GitHub Codespaces**: no tienes que instalar nada.

## Empezar (una sola vez)

1. Crea tu cuenta en GitHub (usa tu correo institucional) y haz *fork* de este repositorio.
2. En tu fork: **Code → Codespaces → ⋯ → New with options** → *Machine type*: **2-core**.
3. Espera a que termine la preparación (la primera vez tarda unos minutos: construye las imágenes del curso).
4. Configura el ahorro de horas en <https://github.com/settings/codespaces>:
   - **Default idle timeout:** 15 minutos.
   - **Default retention period:** 7 días o menos.

Prueba que todo funciona:

```bash
cd labs/s01-intro
sudo containerlab deploy
docker exec -it clab-s01-h1 ping -c 3 192.168.20.10
sudo containerlab destroy
```

## Alternativa: tu propia computadora con Windows (WSL2)

Containerlab solo corre en Linux. En Windows 10/11 se usa a través de **WSL2**, sin gastar horas de Codespaces:

1. Instala la distribución de WSL con Containerlab preinstalado siguiendo <https://containerlab.dev/install/> (sección *Windows / WSL*). Se recomiendan 8 GB de RAM o más.
2. Dentro de WSL, clona tu fork y prepara las imágenes del curso:

   ```bash
   git clone https://github.com/<tu-usuario>/redes2-labs.git
   cd redes2-labs
   bash scripts/post-create.sh
   ```

3. Para las sesiones 13–15 instala además Terraform (u OpenTofu) y Azure CLI dentro de WSL.

Los laboratorios y comandos son exactamente los mismos.

## Reglas para no gastar horas ni crédito

- Tienes **120 core-horas** gratis al mes = **60 horas** en un Codespace de 2 núcleos.
- Al terminar la clase: `sudo containerlab destroy --all` y **detén el Codespace** (Codespaces → ⋯ → *Stop codespace*).
- En Azure: todo se crea con Terraform y se borra con `terraform destroy` al terminar cada práctica.

## Laboratorios

| Sesión | Carpeta | Tema | Herramientas |
| --- | --- | --- | --- |
| 1 | [`labs/s01-intro`](labs/s01-intro) | Laboratorio como código, repaso | Containerlab, FRR, tcpdump, Wireshark |
| 2 | [`labs/s02-vlans`](labs/s02-vlans) | VLANs y trunking 802.1Q | Linux bridge |
| 3 | [`labs/s03-intervlan-stp`](labs/s03-intervlan-stp) | Router-on-a-stick y STP | FRR, Linux bridge |
| 4 | [`labs/s04-estaticas`](labs/s04-estaticas) | Rutas estáticas y flotantes | FRR |
| 5 | [`labs/s05-ospf`](labs/s05-ospf) | OSPF en un área | FRR `ospfd` |
| 6 | [`labs/s06-ospf-multiarea`](labs/s06-ospf-multiarea) | OSPF multiárea y diagnóstico | FRR |
| 7 | [`labs/s07-bgp`](labs/s07-bgp) | BGP básico | FRR `bgpd` |
| 8 | [`labs/s08-parcial`](labs/s08-parcial) | Parcial 1 (práctica) | — |
| 9 | [`labs/s09-dhcp-dns`](labs/s09-dhcp-dns) | DHCP con relay y DNS | dnsmasq |
| 10 | [`labs/s10-nat`](labs/s10-nat) | NAT y PAT | nftables, conntrack |
| 11 | [`labs/s11-firewall`](labs/s11-firewall) | Filtrado entre zonas | nftables |
| 12 | [`labs/s12-ipv6`](labs/s12-ipv6) | IPv6, SLAAC y OSPFv3 | FRR `ospf6d` |
| 13 | [`labs/s13-nube-consola`](labs/s13-nube-consola) | Redes en Azure desde el portal | Azure for Students |
| 14 | [`labs/s14-terraform`](labs/s14-terraform) | La red en la nube como código | Terraform/OpenTofu, Azure CLI |
| 15 | [`labs/s15-ansible-hibrido`](labs/s15-ansible-hibrido) | Ansible + VPN híbrida | Ansible, WireGuard |
| 16 | [`proyecto-final`](proyecto-final) | Proyecto final | Todo lo anterior |

## Comandos que usarás siempre

| Qué | Comando |
| --- | --- |
| Desplegar el lab de la carpeta actual | `sudo containerlab deploy` |
| Desplegar un archivo específico | `sudo containerlab deploy -t archivo.clab.yml` |
| Ver los nodos | `sudo containerlab inspect` |
| Consola de un router | `docker exec -it clab-<lab>-r1 vtysh` |
| Terminal de un host | `docker exec -it clab-<lab>-h1 bash` |
| Capturar tráfico | `./scripts/capturar.sh clab-<lab>-r1 eth1 [filtro]` |
| Destruir el lab | `sudo containerlab destroy` |
| Destruir todos los labs | `sudo containerlab destroy --all` |

Las capturas quedan en `capturas/`. Para abrirlas en Wireshark: clic derecho sobre el `.pcap` → *Download*.

## Cómo está organizado

```
.devcontainer/      configuración del Codespace (Containerlab, Terraform, Azure CLI)
images/linux/       imagen de hosts, switches y servidores (Alpine + herramientas de red)
images/frr/         imagen de los routers (FRRouting + nftables, dnsmasq, WireGuard)
labs/common/        archivos compartidos (daemons de FRR, switch simple)
labs/sNN-*/         un laboratorio por sesión: topología, configuraciones y guía README.md
scripts/            preparación del Codespace, capturas, nuevo router
proyecto-final/     enunciado y rúbrica
```

Cada router tiene su carpeta (`r1/`, `r2/`…) que se monta en `/etc/frr`. Cuando haces `write memory` dentro del router, tu configuración se guarda **en el repositorio**: puedes ver tus cambios con `git diff` y entregarlos con un commit.

## Cisco IOS ↔ FRR

| Cisco IOS | FRR (`vtysh`) |
| --- | --- |
| `interface g0/0` · `ip address 10.0.0.1 255.255.255.0` | `interface eth1` · `ip address 10.0.0.1/24` |
| `ip route 0.0.0.0 0.0.0.0 10.0.0.2` | `ip route 0.0.0.0/0 10.0.0.2` |
| `router ospf 1` · `network 10.0.0.0 0.0.0.255 area 0` | `router ospf` · `network 10.0.0.0/24 area 0` |
| `router bgp 65001` · `neighbor 172.16.1.1 remote-as 65000` | igual |
| `show ip interface brief` | `show interface brief` |
| `copy running-config startup-config` | `write memory` |

## Agregar un router a un lab

```bash
./scripts/nuevo-router.sh labs/s01-intro r2
```
