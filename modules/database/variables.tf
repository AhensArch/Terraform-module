variable "resource_group_name" { type = string }
variable "location"            { type = string }
variable "prefix"              { type = string }
variable "unique_suffix"       { type = string }
variable "delegated_subnet_id" { type = string }
variable "private_dns_zone_id" { type = string }
variable "sku_name"            { type = string }
variable "admin_password" {
  type      = string
  sensitive = true
}
