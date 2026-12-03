# Azure VNet & Locked-Down Linux VM with Terraform

Provisioning a segmented Microsoft Azure Virtual Network (VNet), locked-down Network Security Group (NSG), and an ARM64 Ubuntu Linux Virtual Machine using Infrastructure as Code (Terraform).

## Architecture Overview

This project deploys 9 modular Azure resources into `eastus` using reproducible Terraform configurations:

| Resource | Name | Purpose |
| :--- | :--- | :--- |
| **Resource Group** | `rg-azure-vnet-vm-lab` | Logical container for lifecycle management and clean teardown |
| **Virtual Network** | `vnet-cloud-lab` (`10.0.0.0/16`) | Isolated private cloud network |
| **Public Subnet** | `snet-public` (`10.0.1.0/24`) | Hosts internet-facing compute (`10.0.1.4/24`) |
| **Private Subnet** | `snet-private` (`10.0.2.0/24`) | Reserved tier for isolated backend workloads |
| **Network Security Group** | `nsg-public-subnet` | Restricts inbound SSH (TCP/22) to a single `/32` operator IP (`Priority 100`) |
| **Public IP & NIC** | `pip-lab-vm` / `nic-lab-vm` | External entry point and private subnet interface binding |
| **Linux Virtual Machine** | `vm-ubuntu-lab` | Ubuntu 22.04 LTS ARM64 (`Standard_D1pds_v7`) with SSH key-only authentication |

## Security & Operational Guardrails

* **Zero Wildcard Exposure:** Inbound SSH is dynamically parameterized via `-var="my_ip=<IP>/32"` rather than hardcoded or opened to `0.0.0.0/0`. Azure's default `DenyAllInBound` (`Priority 65500`) blocks all other external traffic.
* **Key-Based Authentication:** Password authentication is disabled; access requires an SSH key pair (`azureadmin`).
* **State Hygiene:** Local Terraform state (`*.tfstate`), provider binaries (`.terraform/`), and variable overrides (`*.tfvars`) are excluded via `.gitignore`.
* **Cost Control:** Full environment lifecycle validated from `terraform apply` through `terraform destroy` (`9 destroyed`, verified via `az group exists`).

## Deployment Workflow

### Prerequisites
* Azure CLI (`az login`) or Azure Cloud Shell
* Terraform `>= 1.5`
* Local SSH key pair (`~/.ssh/azure_lab_key.pub`)

### Provision Infrastructure
```bash
export ARM_SUBSCRIPTION_ID=$(az account show --query id -o tsv)
MY_IP=$(curl -s ifconfig.me)

terraform init
terraform validate
terraform plan -var="my_ip=${MY_IP}/32"
terraform apply -var="my_ip=${MY_IP}/32"
