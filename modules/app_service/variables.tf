variable "resource_group_name"  { 
    type = string 
    description = "The name of the resource group in which to create the resources."
}
variable "location"             { 
    type = string 
    description = "The location of the resource group."
}
variable "prefix"               { 
    type = string 
    description = "The prefix for the names of the resources."
}
variable "unique_suffix"        { 
    type = string 
    description = "A unique suffix for the names of the resources."
}
variable "sku_name"             { 
    type = string 
    description = "The SKU name for the App Service plan."
}
variable "subnet_id"            { 
    type = string 
    description = "The ID of the subnet to which the App Service will be attached."
}
variable "db_fqdn"              { 
    type = string 
    description = "The fully qualified domain name of the database."
}
variable "storage_account_name" { 
    type = string 
    description = "The name of the storage account to be used by the App Service."
}
