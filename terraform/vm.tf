# ==========================================
# Virtual Machine Computations (Ubuntu 22.04)
# ==========================================

# ------------------------------------------
# Public IP (Allocated exclusively to the Load Balancer)
# ------------------------------------------
resource "azurerm_public_ip" "lb_pip" {
  name                = "${var.project_name}-${var.environment}-lb-pip"
  location            = azurerm_resource_group.rg.location
  resource_group_name = azurerm_resource_group.rg.name
  allocation_method   = "Static"
  sku                 = "Standard"

  tags = {
    Environment = var.environment
  }
}

# ------------------------------------------
# Network Interfaces (NICs)
# ------------------------------------------

# Load Balancer NIC
resource "azurerm_network_interface" "nic_lb" {
  name                = "${var.project_name}-${var.environment}-nic-lb"
  location            = azurerm_resource_group.rg.location
  resource_group_name = azurerm_resource_group.rg.name

  ip_configuration {
    name                          = "ipcfg-lb"
    subnet_id                     = azurerm_subnet.subnet_lb.id
    private_ip_address_allocation = "Static"
    private_ip_address            = "10.0.1.4"
    public_ip_address_id          = azurerm_public_ip.lb_pip.id
  }
}

# Frontend 01 NIC
resource "azurerm_network_interface" "nic_fe_01" {
  name                = "${var.project_name}-${var.environment}-nic-fe-01"
  location            = azurerm_resource_group.rg.location
  resource_group_name = azurerm_resource_group.rg.name

  ip_configuration {
    name                          = "ipcfg-fe-01"
    subnet_id                     = azurerm_subnet.subnet_frontend.id
    private_ip_address_allocation = "Static"
    private_ip_address            = "10.0.2.4"
  }
}

# # Frontend 02 NIC
# resource "azurerm_network_interface" "nic_fe_02" {
#   name                = "${var.project_name}-${var.environment}-nic-fe-02"
#   location            = azurerm_resource_group.rg.location
#   resource_group_name = azurerm_resource_group.rg.name
# 
#   ip_configuration {
#     name                          = "ipcfg-fe-02"
#     subnet_id                     = azurerm_subnet.subnet_frontend.id
#     private_ip_address_allocation = "Static"
#     private_ip_address            = "10.0.2.5"
#   }
# }

# Backend 01 NIC
resource "azurerm_network_interface" "nic_be_01" {
  name                = "${var.project_name}-${var.environment}-nic-be-01"
  location            = azurerm_resource_group.rg.location
  resource_group_name = azurerm_resource_group.rg.name

  ip_configuration {
    name                          = "ipcfg-be-01"
    subnet_id                     = azurerm_subnet.subnet_backend.id
    private_ip_address_allocation = "Static"
    private_ip_address            = "10.0.3.4"
  }
}

# # Backend 02 NIC
# resource "azurerm_network_interface" "nic_be_02" {
#   name                = "${var.project_name}-${var.environment}-nic-be-02"
#   location            = azurerm_resource_group.rg.location
#   resource_group_name = azurerm_resource_group.rg.name
# 
#   ip_configuration {
#     name                          = "ipcfg-be-02"
#     subnet_id                     = azurerm_subnet.subnet_backend.id
#     private_ip_address_allocation = "Static"
#     private_ip_address            = "10.0.3.5"
#   }
# }

# ------------------------------------------
# Virtual Machines Configuration Details
# ------------------------------------------

# Reusable Linux VM Source Block Structure
locals {
  os_disk_type         = "Standard_LRS"
  image_publisher      = "Canonical"
  image_offer          = "0001-com-ubuntu-server-jammy"
  image_sku            = "22_04-lts-gen2"
  image_sku_worker     = "22_04-lts"
  image_version        = "latest"
}

# 1. Load Balancer Server Instance
resource "azurerm_linux_virtual_machine" "vm_lb" {
  name                = "${var.project_name}-${var.environment}-vm-lb"
  resource_group_name = azurerm_resource_group.rg.name
  location            = azurerm_resource_group.rg.location
  size                = var.vm_size_lb
  admin_username      = var.admin_username
  network_interface_ids = [
    azurerm_network_interface.nic_lb.id,
  ]

  admin_ssh_key {
    username   = var.admin_username
    public_key = var.ssh_public_key
  }

  os_disk {
    caching              = "ReadWrite"
    storage_account_type = local.os_disk_type
  }

  source_image_reference {
    publisher = local.image_publisher
    offer     = local.image_offer
    sku       = local.image_sku
    version   = local.image_version
  }

  tags = {
    Role        = "loadbalancer"
    Environment = var.environment
  }
}

# 2. Frontend VM 01
resource "azurerm_linux_virtual_machine" "vm_fe_01" {
  name                = "${var.project_name}-${var.environment}-vm-fe-01"
  resource_group_name = azurerm_resource_group.rg.name
  location            = azurerm_resource_group.rg.location
  size                = var.vm_size_worker
  admin_username      = var.admin_username
  network_interface_ids = [
    azurerm_network_interface.nic_fe_01.id,
  ]

  admin_ssh_key {
    username   = var.admin_username
    public_key = var.ssh_public_key
  }

  os_disk {
    caching              = "ReadWrite"
    storage_account_type = local.os_disk_type
  }

  source_image_reference {
    publisher = local.image_publisher
    offer     = local.image_offer
    sku       = local.image_sku_worker
    version   = local.image_version
  }

  tags = {
    Role        = "frontend"
    Environment = var.environment
  }
}

# # 3. Frontend VM 02
# resource "azurerm_linux_virtual_machine" "vm_fe_02" {
#   name                = "${var.project_name}-${var.environment}-vm-fe-02"
#   resource_group_name = azurerm_resource_group.rg.name
#   location            = azurerm_resource_group.rg.location
#   size                = var.vm_size_worker
#   admin_username      = var.admin_username
#   network_interface_ids = [
#     azurerm_network_interface.nic_fe_02.id,
#   ]
# 
#   admin_ssh_key {
#     username   = var.admin_username
#     public_key = var.ssh_public_key
#   }
# 
#   os_disk {
#     caching              = "ReadWrite"
#     storage_account_type = local.os_disk_type
#   }
# 
#   source_image_reference {
#     publisher = local.image_publisher
#     offer     = local.image_offer
#     sku       = local.image_sku_worker
#     version   = local.image_version
#   }
# 
#   tags = {
#     Role        = "frontend"
#     Environment = var.environment
#   }
# }

# 4. Backend VM 01
resource "azurerm_linux_virtual_machine" "vm_be_01" {
  name                = "${var.project_name}-${var.environment}-vm-be-01"
  resource_group_name = azurerm_resource_group.rg.name
  location            = azurerm_resource_group.rg.location
  size                = var.vm_size_worker
  admin_username      = var.admin_username
  network_interface_ids = [
    azurerm_network_interface.nic_be_01.id,
  ]

  admin_ssh_key {
    username   = var.admin_username
    public_key = var.ssh_public_key
  }

  os_disk {
    caching              = "ReadWrite"
    storage_account_type = local.os_disk_type
  }

  source_image_reference {
    publisher = local.image_publisher
    offer     = local.image_offer
    sku       = local.image_sku_worker
    version   = local.image_version
  }

  tags = {
    Role        = "backend"
    Environment = var.environment
  }
}

# # 5. Backend VM 02
# resource "azurerm_linux_virtual_machine" "vm_be_02" {
#   name                = "${var.project_name}-${var.environment}-vm-be-02"
#   resource_group_name = azurerm_resource_group.rg.name
#   location            = azurerm_resource_group.rg.location
#   size                = var.vm_size_worker
#   admin_username      = var.admin_username
#   network_interface_ids = [
#     azurerm_network_interface.nic_be_02.id,
#   ]
# 
#   admin_ssh_key {
#     username   = var.admin_username
#     public_key = var.ssh_public_key
#   }
# 
#   os_disk {
#     caching              = "ReadWrite"
#     storage_account_type = local.os_disk_type
#   }
# 
#   source_image_reference {
#     publisher = local.image_publisher
#     offer     = local.image_offer
#     sku       = local.image_sku_worker
#     version   = local.image_version
#   }
# 
#   tags = {
#     Role        = "backend"
#     Environment = var.environment
#   }
# }
