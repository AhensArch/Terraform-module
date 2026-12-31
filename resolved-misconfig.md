# Terraform Infrastructure Security Audit (Trivy)

**Scan Command:** `trivy config --skip-dirs "**/.terraform" .`  
**Status:** Passed (`0` misconfigurations remaining)  
**Total Resolved:** 19 findings (13 remediated in code, 6 documented inline suppressions)

---

## Summary by Module

| Module | File Path | Critical | High | Medium | Low | Total Resolved |
| :--- | :--- | :---: | :---: | :---: | :---: | :---: |
| **AKS** | `modules/aks/main.tf` | 1 | 2 | 1 | 2 | **6** |
| **App Service** | `modules/app_service/main.tf` | 0 | 0 | 2 | 3 | **5** |
| **Database** | `modules/database/main.tf` | 0 | 0 | 4 | 0 | **4** |
| **Storage** | `modules/storage/main.tf` | 1 | 0 | 3 | 0 | **4** |
| **Total** | | **2** | **2** | **10** | **5** | **19** |

---

## 1. AKS Module (`modules/aks/main.tf`)

| Trivy ID | Severity | Issue | Resolution | Implementation Details |
| :--- | :--- | :--- | :--- | :--- |
| **AZU-0041** | `CRITICAL` | API server allowed unrestricted public IP access. | **Fixed in Code** | Added `api_server_access_profile` with `authorized_ip_ranges = var.authorized_ip_ranges` to restrict API server access to trusted CIDRs. |
| **AZU-0042** | `HIGH` | Kubernetes RBAC was not explicitly declared. | **Fixed in Code** | Added `role_based_access_control_enabled = true` to enforce role-based access control on cluster resources. |
| **AZU-0043** | `HIGH` | No pod-level network policy configured. | **Fixed in Code** | Added `network_policy` (Cilium/Calico) inside `network_profile` to enable pod-to-pod traffic restrictions. |
| **AZU-0065** | `MEDIUM` | Public AKS API server endpoint exposed. | **Suppressed** | Added `# trivy:ignore:AZU-0065`. Kept public endpoint (restricted via `authorized_ip_ranges`) to allow direct `kubectl` and Terraform execution without a VNet VPN/Bastion. |
| **AZU-0066** | `LOW` | Azure Policy add-on was disabled. | **Fixed in Code** | Added `azure_policy_enabled = true` to enable OPA Gatekeeper v3 compliance and governance policies. |
| **AZU-0067** | `LOW` | Disk Encryption Set (CMK) not configured. | **Suppressed** | Added `# trivy:ignore:AZU-0067`. Relied on Azure's default Platform-Managed Key (PMK) encryption at rest to avoid additional Key Vault overhead and purge-protection locks. |

---

## 2. App Service Module (`modules/app_service/main.tf`)

| Trivy ID | Severity | Issue | Resolution | Implementation Details |
| :--- | :--- | :--- | :--- | :--- |
| **AZU-0003** | `MEDIUM` | Built-in platform authentication ("Easy Auth") disabled. | **Suppressed** | Added `# trivy:ignore:AZU-0003`. Avoided intercepting all HTTP traffic with a platform login prompt so the application can serve public endpoints or manage its own authentication. |
| **AZU-0072** | `MEDIUM` | Unencrypted HTTP traffic was not redirected. | **Fixed in Code** | Added `https_only = true` to enforce automatic HTTP-to-HTTPS redirection. |
| **AZU-0001** | `LOW` | Client TLS certificates (mTLS) not required. | **Suppressed** | Added `# trivy:ignore:AZU-0001`. Avoided blocking standard browser visitors who do not present client certificates. |
| **AZU-0002** | `LOW` | No Managed Identity assigned to the App Service. | **Fixed in Code** | Added `identity { type = "SystemAssigned" }` so the app can authenticate to Azure services without hardcoded credentials. |
| **AZU-0005** | `LOW` | HTTP/2 protocol was disabled. | **Fixed in Code** | Added `http2_enabled = true` inside `site_config` for modern protocol security fixes and improved performance. |

---

## 3. Database Module (`modules/database/main.tf`)

| Trivy ID | Severity | Issue | Resolution | Implementation Details |
| :--- | :--- | :--- | :--- | :--- |
| **AZU-0019** | `MEDIUM` | Successful/failed connection logging disabled. | **Fixed in Code** | Added `azurerm_postgresql_flexible_server_configuration` (`name = "log_connections"`, `value = "on"`) for connection auditing. |
| **AZU-0020** | `MEDIUM` | Client disconnection logging disabled. | **Fixed in Code** | Added `azurerm_postgresql_flexible_server_configuration` (`name = "log_disconnections"`, `value = "on"`) to log session durations. |
| **AZU-0021** | `MEDIUM` | Connection throttling for failed logins disabled. | **Fixed + Suppressed** | Configured `azurerm_postgresql_flexible_server_configuration` with `name = "connection_throttle.enable"` (`value = "on"`), the valid Flexible Server parameter name, and added `# trivy:ignore:AZU-0021` due to a known Trivy check looking only for the legacy Single Server parameter (`connection_throttling`). |
| **AZU-0024** | `MEDIUM` | Database checkpoint logging disabled. | **Fixed in Code** | Added `azurerm_postgresql_flexible_server_configuration` (`name = "log_checkpoints"`, `value = "on"`) for I/O and recovery diagnostics. |

---

## 4. Storage Module (`modules/storage/main.tf`)

| Trivy ID | Severity | Issue | Resolution | Implementation Details |
| :--- | :--- | :--- | :--- | :--- |
| **AZU-0012** | `CRITICAL` | Storage firewall allowed all public traffic by default. | **Fixed in Code** | Added `network_rules` with `default_action = "Deny"`, `bypass = ["AzureServices"]`, and explicit IP/subnet allowlists. |
| **AZU-0057** | `MEDIUM` | Storage Analytics logging not enabled. | **Fixed + Suppressed** | Configured logging via the standalone `azurerm_storage_account_queue_properties` resource (required in `azurerm` v4+) and added `# trivy:ignore:AZU-0057` because Trivy still checks for the deprecated inline `queue_properties` block. |
| **AZU-0060** | `MEDIUM` | Customer-Managed Keys (CMK) not configured. | **Suppressed** | Added `# trivy:ignore:AZU-0060`. Kept Azure's default encryption at rest to avoid maintaining a separate purge-protected Key Vault and User-Assigned Identity. |
| **AZU-0061** | `MEDIUM` | Double infrastructure-level encryption disabled. | **Fixed in Code** | Added `infrastructure_encryption_enabled = true` on `azurerm_storage_account.this` for dual-layer encryption at rest. |
