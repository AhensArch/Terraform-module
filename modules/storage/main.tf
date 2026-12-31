# trivy:ignore:AZU-0060
# trivy:ignore:AZU-0057
resource "azurerm_storage_account" "this" {
  name                              = "st${replace(var.prefix, "-", "")}${var.unique_suffix}"
  resource_group_name               = var.resource_group_name
  location                          = var.location
  account_tier                      = "Standard"
  account_replication_type          = var.replication_type
  infrastructure_encryption_enabled = true

  network_rules {
    default_action             = "Deny"
    bypass                     = ["AzureServices"]
    ip_rules                   = var.allowed_ip_ranges
    virtual_network_subnet_ids = var.allowed_subnet_ids
  }
}

resource "azurerm_storage_account_queue_properties" "this" {
  storage_account_id = azurerm_storage_account.this.id

  logging {
    delete                = true
    read                  = true
    write                 = true
    version               = "1.0"
    retention_policy_days = 10
  }
}

resource "azurerm_storage_container" "files" {
  name                  = "app-files"
  storage_account_id    = azurerm_storage_account.this.id
  container_access_type = "private"
}
