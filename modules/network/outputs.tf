output "appgw_subnet_id"      { value = azurerm_subnet.appgw.id }
output "appsvc_subnet_id"     { value = azurerm_subnet.appsvc.id }
output "aks_subnet_id"        { value = azurerm_subnet.aks.id }
output "db_subnet_id"         { value = azurerm_subnet.postgres.id }
output "postgres_dns_zone_id" { value = azurerm_private_dns_zone.postgres.id }
