output "app_gateway_public_ip" { value = module.app_gateway.public_ip_address }
output "frontend_url"          { value = "https://${module.app_service.default_hostname}" }
output "aks_cluster_name"      { value = module.aks.cluster_name }
output "postgres_fqdn"         { value = module.database.fqdn }
output "storage_account_name"  { value = module.storage.storage_account_name }
