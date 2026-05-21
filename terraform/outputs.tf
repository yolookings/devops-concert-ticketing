# ==========================================
# Terraform Output Variables
# ==========================================

output "loadbalancer_public_ip" {
  description = "The public IP address allocated to the HAProxy Load Balancer."
  value       = azurerm_public_ip.lb_pip.ip_address
}

output "loadbalancer_internal_ip" {
  description = "The internal network IP of the load balancer."
  value       = azurerm_network_interface.nic_lb.private_ip_address
}

output "frontend_nodes_internal_ips" {
  description = "The private network IPs of the Frontend cluster workers."
  value = {
    frontend_01 = azurerm_network_interface.nic_fe_01.private_ip_address
    # frontend_02 = azurerm_network_interface.nic_fe_02.private_ip_address
  }
}

output "backend_nodes_internal_ips" {
  description = "The private network IPs of the Backend API cluster workers."
  value = {
    backend_01 = azurerm_network_interface.nic_be_01.private_ip_address
    # backend_02 = azurerm_network_interface.nic_be_02.private_ip_address
  }
}

output "ssh_commands" {
  description = "Connection strings to SSH into VM cluster for administrative review."
  value = {
    loadbalancer = "ssh ${var.admin_username}@${azurerm_public_ip.lb_pip.ip_address}"
    frontend_01  = "ssh -J ${var.admin_username}@${azurerm_public_ip.lb_pip.ip_address} ${var.admin_username}@${azurerm_network_interface.nic_fe_01.private_ip_address}"
    # frontend_02  = "ssh -J ${var.admin_username}@${azurerm_public_ip.lb_pip.ip_address} ${var.admin_username}@${azurerm_network_interface.nic_fe_02.private_ip_address}"
    backend_01   = "ssh -J ${var.admin_username}@${azurerm_public_ip.lb_pip.ip_address} ${var.admin_username}@${azurerm_network_interface.nic_be_01.private_ip_address}"
    # backend_02   = "ssh -J ${var.admin_username}@${azurerm_public_ip.lb_pip.ip_address} ${var.admin_username}@${azurerm_network_interface.nic_be_02.private_ip_address}"
  }
}
