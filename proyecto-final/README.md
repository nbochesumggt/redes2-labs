# Proyecto final — Red empresarial híbrida como código

**Grupos de 3 o 4.** Se asigna en la sesión 9 y se defiende en la sesión 16.

Tu grupo entrega un repositorio que, con tres comandos, levanta la red completa de una empresa con **sede central**, **sucursal** y una **red en Azure** conectadas por VPN:

```bash
sudo containerlab deploy          # red local: sede + sucursal + ISP
ansible-playbook site.yml         # configuración de los routers
terraform apply                   # red en Azure
```

## Requisitos mínimos

- [ ] Sede central con al menos 3 VLANs (usuarios, servidores, administración) e inter-VLAN.
- [ ] Al menos 4 routers con OSPF en dos áreas; sucursal conectada a la sede.
- [ ] DHCP con relay para las VLANs de usuarios y DNS interno con al menos 3 registros.
- [ ] PAT hacia un ISP simulado y al menos un servicio publicado con NAT de destino.
- [ ] Política de filtrado entre zonas documentada en una matriz de flujos.
- [ ] Doble pila IPv4/IPv6 en la sede central (SLAAC + OSPFv3).
- [ ] Red en Azure (VNet con 2 subredes, NSG, VM) creada **solo** con Terraform/OpenTofu.
- [ ] Túnel WireGuard entre el lab y Azure con ping de extremo a extremo.
- [ ] Configuración de los routers aplicada con Ansible (inventario + plantillas).
- [ ] `README.md` con diagrama, plan de direccionamiento IPv4/IPv6 y pasos de despliegue.

## Estructura sugerida del repositorio

```
proyecto-<grupo>/
├── README.md              diagrama, direccionamiento, cómo desplegar
├── lab/
│   ├── empresa.clab.yml
│   ├── r1/ r2/ ...        frr.conf de cada router
│   └── config/            switches, dnsmasq, nftables
├── ansible/
│   ├── inventory.yml
│   ├── site.yml
│   └── templates/
├── terraform/
│   ├── main.tf  variables.tf  outputs.tf  providers.tf
│   └── cloud-init-vpn.yaml
└── docs/
    ├── matriz-de-flujos.md
    └── evidencias/        capturas .pcap, salidas de show
```

Puedes partir de los laboratorios de las sesiones 2, 3, 6, 9, 10, 11, 12, 14 y 15.

## Rúbrica (100 puntos)

| Criterio | Puntos | Excelente | Insuficiente |
| --- | --- | --- | --- |
| Diseño y direccionamiento | 15 | Plan IPv4/IPv6 sin solapes, justificado y diagramado | Solapes o sin plan |
| Conmutación y enrutamiento | 20 | VLANs, inter-VLAN y OSPF multiárea convergen sin errores | Rutas faltantes o vecindades caídas |
| Servicios y seguridad | 15 | DHCP/DNS, PAT y filtrado funcionan y coinciden con la matriz | Servicios incompletos o reglas sin documentar |
| Nube con Terraform | 15 | `apply` y `destroy` limpios, variables y salidas claras | Recursos creados a mano |
| Conexión híbrida | 10 | Ping lab ↔ Azure por el túnel, rutas en ambos lados | Sin túnel |
| Automatización con Ansible | 10 | Playbook con plantillas, reutilizable | Comandos sueltos |
| Repositorio y documentación | 5 | README completo, commits de todos los integrantes | Sin README o un solo autor |
| Defensa | 10 | Demo en vivo y respuestas correctas de cada integrante | No logra desplegar en vivo |

## Calendario

| Momento | Entrega |
| --- | --- |
| Sesión 9 | Asignación y formación de grupos |
| Semana de la sesión 11 | Diseño: diagrama, direccionamiento y matriz de flujos |
| Sesión 13 | Lab local funcionando |
| Sesión 15 | Nube con Terraform y túnel |
| Sesión 16 | Defensa: 15 minutos por grupo (deploy, apply, pruebas, destroy y preguntas) |

## Reglas

- Cada integrante debe tener commits propios en el repositorio.
- Nada de claves privadas, `terraform.tfvars` ni `*.tfstate` en el repositorio.
- Al terminar la defensa: `terraform destroy`.
