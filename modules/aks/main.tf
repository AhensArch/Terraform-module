resource "azurerm_kubernetes_cluster" "this" {
  name                = "aks-${var.prefix}"
  location            = var.location
  resource_group_name = var.resource_group_name
  dns_prefix          = "${var.prefix}-aks"

  default_node_pool {
    name           = "system"
    node_count     = var.node_count # Sandbox limit: max 3 nodes
    vm_size        = var.vm_size    # Allowed: Standard_B2s, Standard_D2s_v5
    vnet_subnet_id = var.subnet_id
  }

  node_provisioning_profile {
    mode = "Manual"
  }

  identity {
    type = "SystemAssigned"
  }

  network_profile {
    network_plugin      = "azure"
    network_plugin_mode = "overlay"
  }
}
