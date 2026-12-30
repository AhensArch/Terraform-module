azure-sandbox-terraform/
├── .github/
│   └── workflows/
│       └── terraform.yml          # Branch-aware CI/CD using ARM_ACCESS_TOKEN
├── modules/
│   ├── network/                   # VNet, 4 segmented subnets, Private DNS Zone
│   ├── app_gateway/               # Public IP + Application Gateway v2
│   ├── app_service/               # App Service Plan (B1/S1) + Linux Web App
│   ├── aks/                       # AKS Cluster (max 3 nodes)
│   ├── database/                  # Private PostgreSQL Flexible Server
│   └── storage/                   # Storage Account + Files Blob Container
├── environments/
│   ├── dev.tfvars                 # Sandbox-compliant dev settings
│   └── prod.tfvars                # Sandbox-compliant prod settings
├── main.tf                        # Uses existing sandbox Resource Group
├── variables.tf
└── outputs.tf

---

az login
gh auth login

---

source first-setup.sh 2>&1 | tee first-setup.log

---

gh secret list --repo "https://github.com/AhensArch/Terraform-module"

---

