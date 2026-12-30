resource "azurerm_service_plan" "this" {
  name                = "asp-${var.prefix}"
  resource_group_name = var.resource_group_name
  location            = var.location
  os_type             = "Linux"
  sku_name            = var.sku_name # Must be F1, B1, B2, B3, S1, or Y1 in sandbox
}

resource "azurerm_linux_web_app" "this" {
  name                      = "app-${var.prefix}-${var.unique_suffix}"
  resource_group_name       = var.resource_group_name
  location                  = var.location
  service_plan_id           = azurerm_service_plan.this.id
  virtual_network_subnet_id = var.subnet_id

  site_config {
    always_on = var.sku_name == "S1" ? true : false
    application_stack {
      node_version = "20-lts"
    }
  }

  app_settings = {
    "DB_HOST"              = var.db_fqdn
    "STORAGE_ACCOUNT_NAME" = var.storage_account_name
  }
}
