# Sesión 14 — Terraform / OpenTofu: la red en la nube como código

**Objetivo:** recrear con código la red de la sesión 13, agregar la VM que servirá de VPN y una tabla de rutas, y borrarlo todo con un comando.

```
 VNet 10.10.0.0/16
 ├─ subnet-web 10.10.1.0/24   NSG: SSH desde tu IP · UDP 51820 (WireGuard)
 │    vm-vpn 10.10.1.10 + IP pública   (WireGuard, reenvío de IP)
 └─ subnet-app 10.10.2.0/24   NSG: solo redes del lab · UDR: 192.168.0.0/16 → 10.10.1.10
      vm-app (sin IP pública)
```

## Archivos

| Archivo | Contenido |
| --- | --- |
| `providers.tf` | Proveedor `azurerm` y versión |
| `variables.tf` | Entradas: suscripción, prefijo, IP, direccionamiento |
| `main.tf` | Recursos: grupo, VNet, subredes, NSG, rutas, IP pública, NIC, VM |
| `outputs.tf` | Salidas: IP pública, comandos útiles |
| `cloud-init-vpn.yaml` | Script de arranque de la VM: instala y prepara WireGuard |
| `terraform.tfvars.example` | Plantilla de tus valores |

> Todo funciona igual con **OpenTofu**: cambia `terraform` por `tofu` en cada comando.

## 1. Iniciar sesión en Azure desde el Codespace

```bash
az login --use-device-code          # abre el enlace, pega el código, entra con tu correo institucional
az account show --query "{nombre:name, id:id}" -o table
```

## 2. Ejercicio de subnetting antes de escribir

La empresa necesita en la nube: 200 hosts para `web` y 60 para `app`, dentro de `10.10.0.0/16`. Calcula los prefijos más pequeños que sirven (recuerda que Azure reserva 5 IP por subred). Si tu respuesta difiere de los valores por defecto, escríbela en `terraform.tfvars`.

## 3. Preparar tus variables

```bash
cd labs/s14-terraform
cp terraform.tfvars.example terraform.tfvars
[ -f ~/.ssh/id_ed25519 ] || ssh-keygen -t ed25519 -N "" -f ~/.ssh/id_ed25519
cat ~/.ssh/id_ed25519.pub                                     # va en ssh_public_key
az account show --query id -o tsv                             # va en subscription_id
curl -s ifconfig.me; echo                                     # tu IP; agrega /32 en mi_ip
```

> La IP del Codespace **no** es la de tu casa. Para SSH desde el Codespace, `mi_ip` es la que devuelve `curl ifconfig.me` **dentro** del Codespace.

## 4. Ciclo de Terraform

```bash
terraform init          # descarga el proveedor azurerm
terraform fmt           # da formato al código
terraform validate      # revisa la sintaxis
terraform plan          # muestra QUÉ va a crear, sin crear nada
terraform apply         # crea los recursos (escribe "yes")
terraform output
```

Lee el `plan` antes de aplicarlo: ¿cuántos recursos va a crear? Ubica la subred, el NSG y la ruta.

## 5. Verificar

```bash
ssh azureuser@$(terraform output -raw ip_publica_vpn)
  sudo wg show                     # interfaz wg0 lista, sin peers todavía
  sysctl net.ipv4.ip_forward       # = 1
  exit
```

En el portal abre `rt-app` y la NIC de `vm-app` → *Effective routes*: debe aparecer `192.168.0.0/16` con *next hop* `10.10.1.10` (tipo *User*).

## 6. El estado

```bash
terraform state list
terraform state show azurerm_subnet.web
```

`terraform.tfstate` es la memoria de Terraform: relaciona tu código con lo que existe en Azure. Por eso está en `.gitignore` y **no** se borra a mano.

## 7. Destruir

Si vas a hacer la sesión 15 el mismo día, **no** destruyas. Si no:

```bash
terraform destroy
```

## Tarea

Agrega una tercera subred `subnet-db` (`10.10.3.0/24`) con su propio NSG que solo permita TCP 5432 desde `subnet-app`. Entrega el `terraform plan` y explica cada recurso nuevo.
