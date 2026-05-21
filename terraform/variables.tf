# ==========================================
# Terraform Variables Definitions
# ==========================================

variable "project_name" {
  type        = string
  description = "A naming prefix used to ensure resource naming consistency."
  default     = "ticket-war"
}

variable "environment" {
  type        = string
  description = "The deployment stage identifier."
  default     = "production"
}

variable "location" {
  type        = string
  description = "The Azure region where resources will be allocated."
  default     = "eastus"
}

variable "vm_size_lb" {
  type        = string
  description = "Compute size specifically for the public-facing Load Balancer VM."
  default     = "Standard_B2s_v2"
}

variable "vm_size_worker" {
  type        = string
  description = "Compute size for Frontend and Backend worker nodes to optimize cores."
  default     = "Standard_B2s_v2"
}

variable "admin_username" {
  type        = string
  description = "The master SSH administrative user for all virtual machines."
  default     = "azureuser"
}

variable "ssh_public_key" {
  type        = string
  description = "Literal SSH public key string used to inject administrative authorization."
  default     = "ssh-rsa AAAAB3NzaC1yc2EAAAADAQABAAAAQQD2... placeholder ...devops-portfolio-key"
}
