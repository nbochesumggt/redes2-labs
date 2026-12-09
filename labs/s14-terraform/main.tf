# Red en Azure para Redes II:
#
#   VNet 10.10.0.0/16
#   +-- subnet-web 10.10.1.0/24  [NSG: SSH desde mi_ip, UDP 51820 WireGuard]
#   |     vm-vpn 10.10.1.10 + IP publica  (WireGuard, reenvio de IP activado)
#   +-- subnet-app 10.10.2.0/24  [NSG: solo VNet y redes del lab]
#         vm-app (sin IP publica)       [UDR: redes del lab -> 10.10.1.10]

locals {
  nombre = "redes2-${var.prefijo}"
  tags = {
    curso = "redes-ii"
    owner = var.prefijo
  }
}

resource "azurerm_resource_group" "rg" {
  name     = "rg-${local.nombre}"
  location = var.region
  tags     = local.tags
}

# ------------------------------------------------------------------ Red

resource "azurerm_virtual_network" "vnet" {
  name                = "vnet-${local.nombre}"
  address_space       = [var.vnet_cidr]
  location            = azurerm_resource_group.rg.location
  resource_group_name = azurerm_resource_group.rg.name
  tags                = local.tags
}

resource "azurerm_subnet" "web" {
  name                 = "subnet-web"
  resource_group_name  = azurerm_resource_group.rg.name
  virtual_network_name = azurerm_virtual_network.vnet.name
  address_prefixes     = [var.subnet_web_cidr]
}

resource "azurerm_subnet" "app" {
  name                 = "subnet-app"
  resource_group_name  = azurerm_resource_group.rg.name
  virtual_network_name = azurerm_virtual_network.vnet.name
  address_prefixes     = [var.subnet_app_cidr]
}

# ------------------------------------------------------------------ Seguridad

resource "azurerm_network_security_group" "web" {
  name                = "nsg-web"
  location            = azurerm_resource_group.rg.location
  resource_group_name = azurerm_resource_group.rg.name
  tags                = local.tags

  security_rule {
    name                       = "ssh-desde-mi-ip"
    priority                   = 100
    direction                  = "Inbound"
    access                     = "Allow"
    protocol                   = "Tcp"
    source_port_range          = "*"
    destination_port_range     = "22"
    source_address_prefix      = var.mi_ip
    destination_address_prefix = "*"
  }

  # La IP publica del Codespace cambia, por eso WireGuard se abre a Internet.
  # WireGuard no responde a paquetes sin una clave valida.
  security_rule {
    name                       = "wireguard"
    priority                   = 110
    direction                  = "Inbound"
    access                     = "Allow"
    protocol                   = "Udp"
    source_port_range          = "*"
    destination_port_range     = "51820"
    source_address_prefix      = "Internet"
    destination_address_prefix = "*"
  }
}

resource "azurerm_network_security_group" "app" {
  name                = "nsg-app"
  location            = azurerm_resource_group.rg.location
  resource_group_name = azurerm_resource_group.rg.name
  tags                = local.tags

  # El trafico del lab llega por la VPN con IP de origen 192.168.x.x, que no
  # entra en la etiqueta "VirtualNetwork": hay que permitirlo explicitamente.
  security_rule {
    name                       = "desde-redes-del-lab"
    priority                   = 100
    direction                  = "Inbound"
    access                     = "Allow"
    protocol                   = "*"
    source_port_range          = "*"
    destination_port_range     = "*"
    source_address_prefixes    = var.redes_lab
    destination_address_prefix = "*"
  }
}

resource "azurerm_subnet_network_security_group_association" "web" {
  subnet_id                 = azurerm_subnet.web.id
  network_security_group_id = azurerm_network_security_group.web.id
}

resource "azurerm_subnet_network_security_group_association" "app" {
  subnet_id                 = azurerm_subnet.app.id
  network_security_group_id = azurerm_network_security_group.app.id
}

# ------------------------------------------------------------------ Rutas (UDR)

# Para que subnet-app sepa volver al lab, se le indica que las redes del lab
# se alcanzan a traves de la VM VPN (un "virtual appliance").
resource "azurerm_route_table" "app" {
  name                = "rt-app"
  location            = azurerm_resource_group.rg.location
  resource_group_name = azurerm_resource_group.rg.name
  tags                = local.tags

  dynamic "route" {
    for_each = var.redes_lab
    content {
      name                   = "lab-${replace(replace(route.value, ".", "-"), "/", "_")}"
      address_prefix         = route.value
      next_hop_type          = "VirtualAppliance"
      next_hop_in_ip_address = var.ip_privada_vpn
    }
  }
}

resource "azurerm_subnet_route_table_association" "app" {
  subnet_id      = azurerm_subnet.app.id
  route_table_id = azurerm_route_table.app.id
}

# ------------------------------------------------------------------ VM VPN

resource "azurerm_public_ip" "vpn" {
  name                = "pip-vpn"
  location            = azurerm_resource_group.rg.location
  resource_group_name = azurerm_resource_group.rg.name
  allocation_method   = "Static"
  sku                 = "Standard"
  tags                = local.tags
}

resource "azurerm_network_interface" "vpn" {
  name                = "nic-vpn"
  location            = azurerm_resource_group.rg.location
  resource_group_name = azurerm_resource_group.rg.name
  tags                = local.tags

  # Sin esto Azure descarta los paquetes que la VM reenvia (no son para ella)
  ip_forwarding_enabled = true

  ip_configuration {
    name                          = "ipconfig1"
    subnet_id                     = azurerm_subnet.web.id
    private_ip_address_allocation = "Static"
    private_ip_address            = var.ip_privada_vpn
    public_ip_address_id          = azurerm_public_ip.vpn.id
  }
}

resource "azurerm_linux_virtual_machine" "vpn" {
  name                  = "vm-vpn"
  location              = azurerm_resource_group.rg.location
  resource_group_name   = azurerm_resource_group.rg.name
  size                  = var.tamano_vm
  admin_username        = "azureuser"
  network_interface_ids = [azurerm_network_interface.vpn.id]
  custom_data           = base64encode(file("${path.module}/cloud-init-vpn.yaml"))
  tags                  = local.tags

  admin_ssh_key {
    username   = "azureuser"
    public_key = var.ssh_public_key
  }

  os_disk {
    caching              = "ReadWrite"
    storage_account_type = "Standard_LRS"
  }

  source_image_reference {
    publisher = "Canonical"
    offer     = "ubuntu-24_04-lts"
    sku       = "server"
    version   = "latest"
  }
}

# ------------------------------------------------------------------ VM de prueba en subnet-app

resource "azurerm_network_interface" "app" {
  count               = var.crear_vm_app ? 1 : 0
  name                = "nic-app"
  location            = azurerm_resource_group.rg.location
  resource_group_name = azurerm_resource_group.rg.name
  tags                = local.tags

  ip_configuration {
    name                          = "ipconfig1"
    subnet_id                     = azurerm_subnet.app.id
    private_ip_address_allocation = "Dynamic"
  }
}

resource "azurerm_linux_virtual_machine" "app" {
  count                 = var.crear_vm_app ? 1 : 0
  name                  = "vm-app"
  location              = azurerm_resource_group.rg.location
  resource_group_name   = azurerm_resource_group.rg.name
  size                  = var.tamano_vm
  admin_username        = "azureuser"
  network_interface_ids = [azurerm_network_interface.app[0].id]
  tags                  = local.tags

  admin_ssh_key {
    username   = "azureuser"
    public_key = var.ssh_public_key
  }

  os_disk {
    caching              = "ReadWrite"
    storage_account_type = "Standard_LRS"
  }

  source_image_reference {
    publisher = "Canonical"
    offer     = "ubuntu-24_04-lts"
    sku       = "server"
    version   = "latest"
  }
}
