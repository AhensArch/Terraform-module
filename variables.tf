variable "sandbox_resource_group_name" { type = string }
variable "prefix" { type = string }
variable "location" { type = string }
variable "unique_suffix" { type = string }
variable "vnet_cidr" { type = string }
variable "appgw_subnet_cidr" { type = string }
variable "appsvc_subnet_cidr" { type = string }
variable "aks_subnet_cidr" { type = string }
variable "db_subnet_cidr" { type = string }
variable "appsvc_sku_name" { type = string }
variable "appgw_capacity" { type = number }
variable "aks_node_count" { type = number }
variable "aks_vm_size" { type = string }
variable "db_sku_name" { type = string }
variable "storage_replication_type" { type = string }
variable "db_admin_password" {
  type      = string
  sensitive = true
}
variable "allowed_ip_ranges" {
  type        = list(string)
  default     = []
  description = "List of allowed public IP ranges"
}

variable "allowed_subnet_ids" {
  type        = list(string)
  default     = []
  description = "List of allowed subnet IDs"
}
variable "authorized_ip_ranges" {
  type        = list(string)
  default     = []
  description = "List of authorized public IP ranges"
}
