# Azure Sandbox Terraform

Terraform configuration for deploying sandbox infrastructure to Azure.

## Project structure

```text
azure-sandbox-terraform/
├── .github/
│   └── workflows/
│       └── terraform.yml       # Branch-aware CI/CD using ARM_ACCESS_TOKEN
├── modules/
│   ├── network/                # VNet, four segmented subnets, Private DNS Zone
│   ├── app_gateway/            # Public IP and Application Gateway v2
│   ├── app_service/            # App Service Plan (B1/S1) and Linux Web App
│   ├── aks/                    # AKS cluster (maximum three nodes)
│   ├── database/               # Private PostgreSQL Flexible Server
│   └── storage/                # Storage Account, Blob container, and Files share
├── environments/
│   ├── dev.tfvars              # Sandbox-compliant development settings
│   └── prod.tfvars             # Sandbox-compliant production settings
├── main.tf                     # Uses the existing sandbox Resource Group
├── variables.tf
└── outputs.tf
```

## Prerequisites

- Azure CLI
- GitHub CLI
- Terraform

Sign in to Azure and GitHub:

```sh
az login
gh auth login
```

## First-time setup

Run through CLI 

```sh
gh secret set ARM_CLIENT_SECRET --body "<secret>" --repo "$GITHUB_REPO"
```

Run the setup script and save its output to a log:

```sh
source first-setup.sh 2>&1 | tee first-setup.log
```

## GitHub secrets

List the repository's configured GitHub secrets:

```sh
gh secret list --repo $GITHUB_REPO
```

## terraform fmt issue

```sh
terraform fmt -recursive
terraform fmt -check -recursive
```

## trivy scan - for Infrastructure-as-Code (IaC) security misconfigurations 
scans misconfiguration only
```sh
trivy config --skip-dirs "**/.terraform" .
```

## Clear Trivy's Local Cache - (If Output Looks Stale)
```sh
trivy clean --all
```

## Clear Trivy's Local Cache - (If Output Looks Stale)
Scans vuln, secrets and misconfiguration
```sh
trivy fs --scanners vuln,secret,misconfig --skip-dirs "**/.terraform" --skip-files "**/*.log" .
```

---
---

## To check from terminal

# 1. Initialize modules and connect to remote state
```sh
terraform init -reconfigure -backend-config=backend.hcl
```
# 2. Validate syntax and resource IDs
```sh
terraform validate
```
# 3. Preview infrastructure changes against remote state
```sh
terraform plan -var-file="environments/dev.tfvars" -out=tfplan
```