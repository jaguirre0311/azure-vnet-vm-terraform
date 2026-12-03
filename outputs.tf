output "vm_public_ip" {
  description = "Public IP address of the Ubuntu VM"
  value       = azurerm_public_ip.vm_pip.ip_address
}

output "ssh_command" {
  description = "Command to SSH into the VM"
  value       = "ssh -i ~/.ssh/azure_lab_key azureadmin@${azurerm_public_ip.vm_pip.ip_address}"
}
