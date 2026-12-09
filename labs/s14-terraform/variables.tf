variable "subscription_id" {
  description = "ID de la suscripcion Azure for Students (az account show --query id -o tsv)"
  type        = string
}

variable "prefijo" {
  description = "Prefijo para nombrar los recursos, por ejemplo tu carne: 0901-22-1234"
  type        = string
}

variable "region" {
  description = "Region de Azure permitida para tu suscripcion (la indica el docente)"
  type        = string
  default     = "eastus2"
}

variable "mi_ip" {
  description = "Tu IP publica en formato CIDR para permitir SSH, por ejemplo 190.56.10.20/32"
  type        = string
}

variable "ssh_public_key" {
  description = "Contenido de tu clave publica SSH (cat ~/.ssh/id_ed25519.pub)"
  type        = string
}

# ---------- Direccionamiento (aqui aplicas tu subnetting) ----------

variable "vnet_cidr" {
  description = "Espacio de direcciones de la VNet"
  type        = string
  default     = "10.10.0.0/16"
}

variable "subnet_web_cidr" {
  description = "Subred publica donde vive la VM con WireGuard"
  type        = string
  default     = "10.10.1.0/24"
}

variable "subnet_app_cidr" {
  description = "Subred privada de aplicaciones"
  type        = string
  default     = "10.10.2.0/24"
}

variable "ip_privada_vpn" {
  description = "IP privada fija de la VM VPN dentro de subnet-web"
  type        = string
  default     = "10.10.1.10"
}

variable "redes_lab" {
  description = "Redes del laboratorio local (Containerlab) que llegaran por la VPN"
  type        = list(string)
  default     = ["192.168.0.0/16"]
}

variable "crear_vm_app" {
  description = "Crear una VM de prueba sin IP publica en subnet-app"
  type        = bool
  default     = true
}

variable "tamano_vm" {
  description = "Tamano de VM. B1s entra en las horas gratis de Azure for Students"
  type        = string
  default     = "Standard_B1s"
}
