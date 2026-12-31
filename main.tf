terraform {
  required_version = ">= 1.9.0"

  required_providers {
    azurerm = {
      source  = "hashicorp/azurerm"
      version = "~> 4.0"
    }
  }

  backend "azurerm" {}
}

provider "azurerm" {
  features {}
  #resource_provider_registrations = "none"
}


# Reference the pre-created Pluralsight Sandbox Resource Group
data "azurerm_resource_group" "sandbox" {
  name = var.sandbox_resource_group_name
}

module "network" {
  source              = "./modules/network"
  resource_group_name = data.azurerm_resource_group.sandbox.name
  location            = var.location
  prefix              = var.prefix
  vnet_cidr           = var.vnet_cidr
  appgw_subnet_cidr   = var.appgw_subnet_cidr
  appsvc_subnet_cidr  = var.appsvc_subnet_cidr
  aks_subnet_cidr     = var.aks_subnet_cidr
  db_subnet_cidr      = var.db_subnet_cidr
}

module "database" {
  source              = "./modules/database"
  resource_group_name = data.azurerm_resource_group.sandbox.name
  location            = var.location
  prefix              = var.prefix
  unique_suffix       = var.unique_suffix
  delegated_subnet_id = module.network.db_subnet_id
  private_dns_zone_id = module.network.postgres_dns_zone_id
  sku_name            = var.db_sku_name
  admin_password      = var.db_admin_password

  depends_on = [module.network]
}

module "storage" {
  source              = "./modules/storage"
  resource_group_name = data.azurerm_resource_group.sandbox.name
  location            = var.location
  prefix              = var.prefix
  unique_suffix       = var.unique_suffix
  replication_type    = var.storage_replication_type
  allowed_ip_ranges   = [] # Replace with your CIDR blocks, or use []
  allowed_subnet_ids  = [] # Replace with subnet IDs, or use []

}

module "app_service" {
  source               = "./modules/app_service"
  resource_group_name  = data.azurerm_resource_group.sandbox.name
  location             = var.location
  prefix               = var.prefix
  unique_suffix        = var.unique_suffix
  sku_name             = var.appsvc_sku_name
  subnet_id            = module.network.appsvc_subnet_id
  db_fqdn              = module.database.fqdn
  storage_account_name = module.storage.storage_account_name
}

module "app_gateway" {
  source              = "./modules/app_gateway"
  resource_group_name = data.azurerm_resource_group.sandbox.name
  location            = var.location
  prefix              = var.prefix
  subnet_id           = module.network.appgw_subnet_id
  frontend_fqdn       = module.app_service.default_hostname
  capacity            = var.appgw_capacity
}

module "aks" {
  source               = "./modules/aks"
  resource_group_name  = data.azurerm_resource_group.sandbox.name
  location             = var.location
  prefix               = var.prefix
  subnet_id            = module.network.aks_subnet_id
  node_count           = var.aks_node_count
  vm_size              = var.aks_vm_size
  authorized_ip_ranges = [] # Replace with your CIDR blocks, or use []

}
