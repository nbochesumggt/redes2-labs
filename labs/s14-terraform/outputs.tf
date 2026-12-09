output "ip_publica_vpn" {
  description = "IP publica de la VM VPN (Endpoint de WireGuard)"
  value       = azurerm_public_ip.vpn.ip_address
}

output "ssh_vpn" {
  description = "Comando para entrar a la VM VPN"
  value       = "ssh azureuser@${azurerm_public_ip.vpn.ip_address}"
}

output "ip_privada_vpn" {
  value = azurerm_network_interface.vpn.private_ip_address
}

output "ip_privada_app" {
  description = "IP de la VM de prueba en subnet-app (destino del ping desde el lab)"
  value       = var.crear_vm_app ? azurerm_network_interface.app[0].private_ip_address : null
}

output "clave_publica_wireguard" {
  description = "Como obtener la clave publica WireGuard del servidor"
  value       = "ssh azureuser@${azurerm_public_ip.vpn.ip_address} sudo cat /etc/wireguard/server.pub"
}
