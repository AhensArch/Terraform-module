variable "resource_group_name" {
  type        = string
  description = "The name of the resource group in which to create the resources."
}
variable "location" {
  type        = string
  description = "The location of the resource group."
}
variable "prefix" {
  type        = string
  description = "The prefix for the names of the resources."
}
variable "vnet_cidr" {
  type        = string
  description = "The CIDR block for the virtual network."
}
variable "appgw_subnet_cidr" {
  type        = string
  description = "The CIDR block for the Application Gateway subnet."
}
variable "appsvc_subnet_cidr" {
  type        = string
  description = "The CIDR block for the App Service subnet."
}
variable "aks_subnet_cidr" {
  type        = string
  description = "The CIDR block for the AKS subnet."
}
variable "db_subnet_cidr" {
  type        = string
  description = "The CIDR block for the database subnet."
}
