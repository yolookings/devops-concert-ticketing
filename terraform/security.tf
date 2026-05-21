# ==========================================
# Network Security Groups (Firewalls)
# ==========================================

# ------------------------------------------
# 1. Load Balancer Security Policies
# ------------------------------------------
resource "azurerm_network_security_group" "nsg_lb" {
  name                = "${var.project_name}-${var.environment}-nsg-lb"
  location            = azurerm_resource_group.rg.location
  resource_group_name = azurerm_resource_group.rg.name

  # Allow public HTTP traffic
  security_rule {
    name                       = "Allow-HTTP-Public"
    priority                   = 100
    direction                  = "Inbound"
    access                     = "Allow"
    protocol                   = "Tcp"
    source_port_range          = "*"
    destination_port_range     = "80"
    source_address_prefix      = "*"
    destination_address_prefix = "*"
  }

  # Allow public HTTPS traffic
  security_rule {
    name                       = "Allow-HTTPS-Public"
    priority                   = 110
    direction                  = "Inbound"
    access                     = "Allow"
    protocol                   = "Tcp"
    source_port_range          = "*"
    destination_port_range     = "443"
    source_address_prefix      = "*"
    destination_address_prefix = "*"
  }

  # Allow SSH for admin configurations
  security_rule {
    name                       = "Allow-SSH-Public"
    priority                   = 120
    direction                  = "Inbound"
    access                     = "Allow"
    protocol                   = "Tcp"
    source_port_range          = "*"
    destination_port_range     = "22"
    source_address_prefix      = "*" # Portfolio recommendation: Restrict to admin's WAN IP
    destination_address_prefix = "*"
  }
}

# Associate NSG with Load Balancer Subnet
resource "azurerm_subnet_network_security_group_association" "lb_assoc" {
  subnet_id                 = azurerm_subnet.subnet_lb.id
  network_security_group_id = azurerm_network_security_group.nsg_lb.id
}

# ------------------------------------------
# 2. Frontend Security Policies (DMZ-ish)
# ------------------------------------------
resource "azurerm_network_security_group" "nsg_frontend" {
  name                = "${var.project_name}-${var.environment}-nsg-frontend"
  location            = azurerm_resource_group.rg.location
  resource_group_name = azurerm_resource_group.rg.name

  # Allow HTTP ONLY from the Load Balancer IP block
  security_rule {
    name                       = "Allow-HTTP-From-LB-Subnet"
    priority                   = 100
    direction                  = "Inbound"
    access                     = "Allow"
    protocol                   = "Tcp"
    source_port_range          = "*"
    destination_port_range     = "80"
    source_address_prefix      = "10.0.1.0/24" # LB Subnet
    destination_address_prefix = "*"
  }

  # Allow internal SSH inside the Virtual Network
  security_rule {
    name                       = "Allow-SSH-Internal"
    priority                   = 110
    direction                  = "Inbound"
    access                     = "Allow"
    protocol                   = "Tcp"
    source_port_range          = "*"
    destination_port_range     = "22"
    source_address_prefix      = "VirtualNetwork"
    destination_address_prefix = "*"
  }

  # Deny all direct public inbound traffic
  security_rule {
    name                       = "Deny-Direct-Public"
    priority                   = 200
    direction                  = "Inbound"
    access                     = "Deny"
    protocol                   = "*"
    source_port_range          = "*"
    destination_port_range     = "*"
    source_address_prefix      = "Internet"
    destination_address_prefix = "*"
  }
}

# Associate NSG with Frontend Subnet
resource "azurerm_subnet_network_security_group_association" "fe_assoc" {
  subnet_id                 = azurerm_subnet.subnet_frontend.id
  network_security_group_id = azurerm_network_security_group.nsg_frontend.id
}

# ------------------------------------------
# 3. Backend Security Policies (High Isolation)
# ------------------------------------------
resource "azurerm_network_security_group" "nsg_backend" {
  name                = "${var.project_name}-${var.environment}-nsg-backend"
  location            = azurerm_resource_group.rg.location
  resource_group_name = azurerm_resource_group.rg.name

  # Allow API access (port 3000) ONLY from the Frontend IP block
  security_rule {
    name                       = "Allow-API-From-Frontend-Subnet"
    priority                   = 100
    direction                  = "Inbound"
    access                     = "Allow"
    protocol                   = "Tcp"
    source_port_range          = "*"
    destination_port_range     = "3000"
    source_address_prefix      = "10.0.2.0/24" # Frontend Subnet
    destination_address_prefix = "*"
  }

  # Allow internal SSH
  security_rule {
    name                       = "Allow-SSH-Internal"
    priority                   = 110
    direction                  = "Inbound"
    access                     = "Allow"
    protocol                   = "Tcp"
    source_port_range          = "*"
    destination_port_range     = "22"
    source_address_prefix      = "VirtualNetwork"
    destination_address_prefix = "*"
  }

  # Deny all direct public inbound traffic
  security_rule {
    name                       = "Deny-Direct-Public"
    priority                   = 200
    direction                  = "Inbound"
    access                     = "Deny"
    protocol                   = "*"
    source_port_range          = "*"
    destination_port_range     = "*"
    source_address_prefix      = "Internet"
    destination_address_prefix = "*"
  }
}

# Associate NSG with Backend Subnet
resource "azurerm_subnet_network_security_group_association" "be_assoc" {
  subnet_id                 = azurerm_subnet.subnet_backend.id
  network_security_group_id = azurerm_network_security_group.nsg_backend.id
}
