# Sesión 13 — Redes en la nube desde la consola

**Objetivo:** crear a mano, en el portal de Azure, una red virtual con dos subredes y una VM, para entender cada pieza antes de automatizarla en la sesión 14.

> **Costo:** todo lo de esta guía cabe en el crédito de Azure for Students y en las 750 h gratis de VM B1s. Lo único que cobra mientras exista es la IP pública. **Al final se borra todo** (paso 7).

## 0. Activar Azure for Students (una sola vez)

1. Entra a <https://azure.microsoft.com/free/students> con tu **correo institucional**.
2. Verifica tu cuenta de estudiante. No se pide tarjeta.
3. En el portal (<https://portal.azure.com>) busca **Subscriptions** y confirma que aparece *Azure for Students*.

## Lo que vas a construir

| Recurso | Nombre | Valor |
| --- | --- | --- |
| Grupo de recursos | `rg-redes2-<carné>` | región indicada por el docente |
| Red virtual (VNet) | `vnet-redes2` | 10.10.0.0/16 |
| Subred | `subnet-web` | 10.10.1.0/24 |
| Subred | `subnet-app` | 10.10.2.0/24 |
| Grupo de seguridad (NSG) | `nsg-web` | entrada TCP 22 solo desde tu IP |
| Máquina virtual | `vm-web` | Ubuntu 24.04, tamaño **B1s**, en `subnet-web`, con IP pública |

## 1. Grupo de recursos

Portal → *Resource groups* → *Create*. Todo lo de hoy vivirá aquí; borrarlo borra todo.

## 2. VNet y subredes

*Virtual networks* → *Create* → espacio de direcciones `10.10.0.0/16` → agrega las dos subredes.

Pregunta: Azure reserva **5** direcciones por subred. ¿Cuántas IP utilizables tiene `subnet-web`? ¿Cuáles son las reservadas?

## 3. NSG

*Network security groups* → *Create* `nsg-web` → *Inbound security rules* → agrega: puerto 22, protocolo TCP, origen **tu IP pública** (búscala en <https://ifconfig.me>), prioridad 100. Asócialo a `subnet-web`.

Revisa las reglas por defecto (65000, 65001, 65500): compáralas con el *deny implícito* de una ACL.

## 4. Máquina virtual

*Virtual machines* → *Create*: Ubuntu Server 24.04 LTS, tamaño **Standard_B1s**, autenticación por clave SSH, red `vnet-redes2` / `subnet-web`, IP pública nueva, **NIC network security group: None** (ya lo pusimos en la subred).

## 5. Explorar la red desde dentro

```bash
ssh -i <tu-clave>.pem azureuser@<IP-pública>
ip addr show eth0          # la IP privada 10.10.1.x
ip route                   # el gateway es la primera IP de la subred (.1)
curl -s ifconfig.me        # la IP pública con la que sales a Internet (NAT de Azure)
```

En el portal, en la NIC de la VM, abre **Effective routes** y **Effective security rules**. Identifica la ruta del sistema hacia `10.10.0.0/16` y la ruta por defecto hacia Internet.

## 6. Relación con lo visto en clase

Llena la tabla:

| Concepto en el lab local | Equivalente en Azure |
| --- | --- |
| Red / subred IPv4 | |
| Router por defecto de la subred | |
| ACL / nftables | |
| NAT de salida (PAT) | |
| Tabla de rutas del router | |

## 7. Borrar todo

Portal → *Resource groups* → `rg-redes2-<carné>` → *Delete resource group*. Confirma que ya no aparece la VM.

## Tarea

Diagrama de la red que creaste con todas sus direcciones (VNet, subredes, IP privada, IP pública, NSG) y la tabla del paso 6 completa.
