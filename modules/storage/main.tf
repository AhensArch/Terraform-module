resource "azurerm_storage_account" "this" {
  name                     = "st${replace(var.prefix, "-", "")}${var.unique_suffix}"
  resource_group_name      = var.resource_group_name
  location                 = var.location
  account_tier             = "Standard"
  account_replication_type = var.replication_type
}

resource "azurerm_storage_container" "files" {
  name                  = "app-files"
  storage_account_id    = azurerm_storage_account.this.id
  container_access_type = "private"
}
