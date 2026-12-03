variable "location" {
  description = "Azure region for all resources"
  type        = string
  default     = "eastus"
}

variable "my_ip" {
  description = "Your public IP address for SSH access (format: x.x.x.x/32)"
  type        = string
}

variable "ssh_public_key_path" {
  description = "Path to your SSH public key"
  type        = string
  default     = "~/.ssh/azure_lab_key.pub"
}
