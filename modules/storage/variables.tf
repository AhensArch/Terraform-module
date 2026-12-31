variable "resource_group_name" { type = string }
variable "location" { type = string }
variable "prefix" { type = string }
variable "unique_suffix" { type = string }
variable "replication_type" { type = string }
variable "allowed_ip_ranges" { type = list(string) }
variable "allowed_subnet_ids" { type = list(string) }