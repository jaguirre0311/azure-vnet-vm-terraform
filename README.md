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
```

### Verify Connectivity
```bash
ssh -i ~/.ssh/azure_lab_key azureadmin@<VM_PUBLIC_IP>
hostname && uname -m && ip -4 -br addr
```

### Teardown
```bash
terraform destroy -var="my_ip=${MY_IP}/32" -auto-approve
az group exists --name rg-azure-vnet-vm-lab
```

## Real-World Troubleshooting & Engineering Decisions

During deployment in `eastus`, Azure returned regional capacity restrictions (`SkuNotAvailable`) for `Standard_B1s` and `Standard_D2s_v3`, alongside 0-core family quota limits (`OperationNotAllowed`) on `standardBasv2Family` and `standardDADSv5Family`.

Rather than manually guessing SKUs or opening support tickets for a lab environment, I wrote a Python script leveraging `az vm list-usage` and `az vm list-skus` to programmatically intersect live regional core quotas against unrestricted 1–2 vCPU SKUs. This identified **`Standard_D1pds_v7`** (ARM64) as immediately available in `eastus`, and I aligned the Terraform `source_image_reference` to Canonical's `22_04-lts-arm64` image for a clean deployment.

## Proof of Deployment

### 1. Deployed Azure Resource Group
![Azure Resource Group](screenshots/resource-group.png)

### 2. Locked-Down NSG Inbound Rule (`/32` SSH Restriction)
![NSG Inbound Rules](screenshots/nsg-rule.png)

### 3. SSH & Private Subnet Verification (`aarch64` / `10.0.1.4`)
![SSH Verification](screenshots/ssh-verification.png)
