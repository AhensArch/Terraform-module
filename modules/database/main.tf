resource "azurerm_postgresql_flexible_server" "this" {
  name                          = "psql-${var.prefix}-${var.unique_suffix}"
  resource_group_name           = var.resource_group_name
  location                      = var.location
  version                       = "16"
  delegated_subnet_id           = var.delegated_subnet_id
  private_dns_zone_id           = var.private_dns_zone_id
  public_network_access_enabled = false
  administrator_login           = "pgadmin"
  administrator_password        = var.admin_password
  sku_name                      = var.sku_name
  storage_mb                    = 32768
  zone                          = "1"
}

resource "azurerm_postgresql_flexible_server_database" "appdb" {
  name      = "appdb"
  server_id = azurerm_postgresql_flexible_server.this.id
  charset   = "UTF8"
  collation = "en_US.utf8"
}
