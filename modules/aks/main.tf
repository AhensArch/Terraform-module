# trivy:ignore:AZU-0065
# trivy:ignore:AZU-0067
resource "azurerm_kubernetes_cluster" "this" {
  name                              = "aks-${var.prefix}"
  location                          = var.location
  resource_group_name               = var.resource_group_name
  dns_prefix                        = "${var.prefix}-aks"
  role_based_access_control_enabled = true
  #private_cluster_enabled           = true   ---- # trivy:ignore:AZU-0065
  azure_policy_enabled = true
  #disk_encryption_set_id = azurerm_disk_encryption_set.aks.id  --- # trivy:ignore:AZU-0067

  api_server_access_profile {
    authorized_ip_ranges = var.authorized_ip_ranges
  }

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
    network_policy      = "calico"
  }

  oms_agent {
    log_analytics_workspace_id = "/subscriptions/00000000-0000-0000-0000-000000000000/resourceGroups/dummy-rg/providers/Microsoft.OperationalInsights/workspaces/dummy-ws"
  }
}
