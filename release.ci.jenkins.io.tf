###################################################################################
# Ressources for release.ci.jenkins.io in the CDF subscription
###################################################################################
## Core Releases KeyVault
resource "azurerm_resource_group" "prodreleasecore" {
  name     = "prodreleasecore"
  location = var.location
  tags     = local.default_tags
}
resource "azurerm_key_vault" "prodreleasecore" {
  tenant_id           = data.azurerm_client_config.current.tenant_id
  name                = "prodreleasecore"
  location            = var.location
  resource_group_name = azurerm_resource_group.prodreleasecore.name
  sku_name            = "standard"

  enabled_for_disk_encryption     = false
  soft_delete_retention_days      = 90
  purge_protection_enabled        = false
  rbac_authorization_enabled      = false
  enabled_for_deployment          = false
  enabled_for_template_deployment = false
  # Adding a network rule with `public_network_access_enabled` set to `true` (default) selects the option "Enabled from selected virtual networks and IP addresses"
  public_network_access_enabled = true
  # Adding a network rule with `public_network_access_enabled` set to `true` (default) selects the option "Enabled from selected virtual networks and IP addresses"
  network_acls {
    bypass                     = "AzureServices"
    default_action             = "Deny"
    virtual_network_subnet_ids = local.app_subnets["release.ci.jenkins.io"].agents
  }

  # Agents UAID (credential-less)
  access_policy {
    tenant_id = data.azurerm_client_config.current.tenant_id
    object_id = azurerm_user_assigned_identity.release_ci_jenkins_io_agents_sponsored.principal_id

    certificate_permissions = [
      "Get",
      "List",
      "GetIssuers",
      "ListIssuers",
    ]

    key_permissions = [
      "Get",
      "List",
      "Decrypt",
      "Verify",
      "Encrypt",
    ]
    secret_permissions = [
      "Get",
      "List",
    ]
  }
}
###################################################################################
# Ressources for release.ci.jenkins.io sponsored subscription
###################################################################################
resource "azurerm_resource_group" "release_ci_jenkins_io_controller_sponsored" {
  provider = azurerm.jenkins-sponsored

  name     = "release-ci-jenkins-io-controller-sponsored"
  location = var.location
  tags     = local.default_tags
}
resource "azurerm_user_assigned_identity" "release_ci_jenkins_io_controller_sponsored" {
  provider = azurerm.jenkins-sponsored

  location            = azurerm_resource_group.release_ci_jenkins_io_controller_sponsored.location
  name                = "releasecijenkinsiocontrollersponsored"
  resource_group_name = azurerm_resource_group.release_ci_jenkins_io_controller_sponsored.name
}
resource "azurerm_managed_disk" "release_ci_jenkins_io_data_sponsored" {
  provider = azurerm.jenkins-sponsored

  name                 = "release-ci-jenkins-io-data-sponsored"
  location             = azurerm_resource_group.release_ci_jenkins_io_controller_sponsored.location
  resource_group_name  = azurerm_resource_group.release_ci_jenkins_io_controller_sponsored.name
  storage_account_type = "StandardSSD_ZRS"
  create_option        = "Empty"
  disk_size_gb         = 64
  tags                 = local.default_tags
}
# Required to allow AKS CSI driver to access the Azure disk
resource "azurerm_role_definition" "release_ci_jenkins_io_controller_disk_reader_sponsored" {
  provider = azurerm.jenkins-sponsored

  name  = "ReadReleaseCIDiskSponsored"
  scope = azurerm_resource_group.release_ci_jenkins_io_controller_sponsored.id

  permissions {
    actions = [
      "Microsoft.Compute/disks/read",
      "Microsoft.Compute/disks/write",
    ]
  }
}
resource "azurerm_role_assignment" "release_ci_jenkins_io_controller_disk_reader_sponsored" {
  provider = azurerm.jenkins-sponsored

  scope              = azurerm_resource_group.release_ci_jenkins_io_controller_sponsored.id
  role_definition_id = azurerm_role_definition.release_ci_jenkins_io_controller_disk_reader_sponsored.role_definition_resource_id
  principal_id       = azurerm_kubernetes_cluster.privatek8s_sponsored.identity[0].principal_id
}
resource "azurerm_user_assigned_identity" "release_ci_jenkins_io_agents_sponsored" {
  provider = azurerm.jenkins-sponsored

  location            = var.location
  name                = "release-ci-jenkins-io-agents-sponsored"
  resource_group_name = azurerm_kubernetes_cluster.privatek8s_sponsored.resource_group_name
}
resource "azurerm_role_assignment" "release_ci_jenkins_io_azurevm_agents_write_buildsreports_share_sponsored" {
  provider = azurerm.jenkins-sponsored

  scope = azurerm_storage_account.builds_reports_jenkins_io.id
  # Allow writing
  role_definition_name = "Storage File Data Privileged Contributor"
  principal_id         = azurerm_user_assigned_identity.release_ci_jenkins_io_agents_sponsored.principal_id
}

# Allow to read from US East 2 cache fileshare
resource "azurerm_role_assignment" "release_ci_jenkins_io_agents_sponsored_cache_east_us_2_fileshare_reader" {
  provider = azurerm.jenkins-sponsored

  scope                = azurerm_storage_account.cache_east_us_2.id
  role_definition_name = "Storage File Data Privileged Reader"
  principal_id         = azurerm_user_assigned_identity.release_ci_jenkins_io_agents_sponsored.principal_id
}

resource "azurerm_role_assignment" "release_ci_jenkins_io_agents_read_prodreleasecore_vault" {
  provider = azurerm.jenkins-sponsored

  scope = azurerm_key_vault.prodreleasecore.id
  # Allow reading (not sufficient: check access policies on the Vault)
  role_definition_name = "Reader"
  principal_id         = azurerm_user_assigned_identity.release_ci_jenkins_io_agents_sponsored.principal_id
}

####################################################################################
## Common resources (endpoint, DNS, etc.) in the sponsored subscription
####################################################################################
resource "azurerm_resource_group" "release_ci_jenkins_io_sponsored_commons" {
  provider = azurerm.jenkins-sponsored
  name     = "release-ci-jenkins-io-sponsored-commons"
  location = var.location
  tags     = local.default_tags
}
# Managed in jenkins-infra/azure-net with vnet and subnets
data "azurerm_network_security_group" "release_ci_jenkins_io_sponsored_vnet" {
  provider = azurerm.jenkins-sponsored

  name                = "release-ci-jenkins-io-sponsored-vnet"
  resource_group_name = data.azurerm_subnet.release_ci_jenkins_io_sponsored_ephemeral_agents.resource_group_name
}

# Allow access to the private Azure Container Registry through an Azure Private Endpoint NIC
module "releasecijenkinsiosponsored_acr_pe" {
  source = "./modules/azure-container-registry-private-links"

  providers = {
    azurerm     = azurerm.jenkins-sponsored
    azurerm.acr = azurerm
  }

  name = "releasecijenkinsiosponsored"

  acr_name     = azurerm_container_registry.dockerhub_mirror.name
  acr_location = azurerm_container_registry.dockerhub_mirror.location
  acr_rg_name  = azurerm_container_registry.dockerhub_mirror.resource_group_name

  subnet_name  = data.azurerm_subnet.release_ci_jenkins_io_sponsored_commons.name
  vnet_name    = data.azurerm_virtual_network.release_ci_jenkins_io_sponsored.name
  vnet_rg_name = data.azurerm_virtual_network.release_ci_jenkins_io_sponsored.resource_group_name

  default_tags = local.default_tags
}
## Allow access to/from Private Endpoint
resource "azurerm_network_security_rule" "allow_out_https_from_release_sponsored_vnet_to_acr" {
  provider = azurerm.jenkins-sponsored

  name                         = "allow-out-https-from-sponsored-vnet-to-acr"
  priority                     = 4052
  direction                    = "Outbound"
  access                       = "Allow"
  protocol                     = "Tcp"
  source_port_range            = "*"
  destination_port_range       = "443"
  source_address_prefixes      = data.azurerm_virtual_network.release_ci_jenkins_io_sponsored.address_space
  destination_address_prefixes = split(",", module.releasecijenkinsiosponsored_acr_pe.private_endpoint_nic_ip_addresses)
  resource_group_name          = data.azurerm_network_security_group.release_ci_jenkins_io_sponsored_vnet.resource_group_name
  network_security_group_name  = data.azurerm_network_security_group.release_ci_jenkins_io_sponsored_vnet.name
}
resource "azurerm_network_security_rule" "allow_in_https_from_release_sponsored_vnet_to_acr" {
  provider = azurerm.jenkins-sponsored

  name                         = "allow-in-https-from-sponsored-vnet-to-acr"
  priority                     = 4052
  direction                    = "Inbound"
  access                       = "Allow"
  protocol                     = "Tcp"
  source_port_range            = "*"
  destination_port_range       = "443"
  source_address_prefixes      = data.azurerm_virtual_network.release_ci_jenkins_io_sponsored.address_space
  destination_address_prefixes = split(",", module.releasecijenkinsiosponsored_acr_pe.private_endpoint_nic_ip_addresses)
  resource_group_name          = data.azurerm_network_security_group.release_ci_jenkins_io_sponsored_vnet.resource_group_name
  network_security_group_name  = data.azurerm_network_security_group.release_ci_jenkins_io_sponsored_vnet.name
}

# Resource for the agent "UAID" (User Assigned IDentity) allowing credential-less access to other Azure resources from agent VMs
resource "azurerm_user_assigned_identity" "release_ci_jenkins_io_azurevm_agents_jenkins_sponsored" {
  provider = azurerm.jenkins-sponsored

  name                = "release-ci-jenkins-io-azurevm-agents-sponsored"
  location            = azurerm_resource_group.release_ci_jenkins_io_sponsored_commons.location
  resource_group_name = azurerm_resource_group.release_ci_jenkins_io_sponsored_commons.name
}
# The controller UAID need permissions to assign the agent UAID (distinct from controller's) to VM agents - https://plugins.jenkins.io/azure-vm-agents/#plugin-content-roles-required-by-feature
resource "azurerm_role_assignment" "release_ci_jenkins_io_operate_agent_identity_jenkins_sponsored" {
  provider = azurerm.jenkins-sponsored

  scope                = azurerm_user_assigned_identity.release_ci_jenkins_io_azurevm_agents_jenkins_sponsored.id
  role_definition_name = "Managed Identity Operator"
  principal_id         = azurerm_user_assigned_identity.release_ci_jenkins_io_controller_sponsored.principal_id
}
####################################################################################
## Agents resources in the sponsored subscription
####################################################################################
module "release_ci_jenkins_io_azurevm_agents_jenkins_sponsored" {
  providers = {
    azurerm = azurerm.jenkins-sponsored
  }
  source = "./modules/azure-jenkinsinfra-azurevm-agents"

  service_fqdn                     = local.release_ci_jenkins_io_fqdn
  service_short_stripped_name      = local.release_ci_jenkins_io_service_short_stripped_name
  ephemeral_agents_network_rg_name = data.azurerm_subnet.release_ci_jenkins_io_sponsored_ephemeral_agents.resource_group_name
  ephemeral_agents_network_name    = data.azurerm_subnet.release_ci_jenkins_io_sponsored_ephemeral_agents.virtual_network_name
  ephemeral_agents_subnet_name     = data.azurerm_subnet.release_ci_jenkins_io_sponsored_ephemeral_agents.name
  use_vnet_common_nsg              = true
  controller_ips = concat(
    data.azurerm_subnet.privatek8s_sponsored_release_ci_jenkins_io_controller.address_prefixes, # Controller pod requests are using SNAT (changing internal outbound IPs) to reach the other subnet
  )
  controller_service_principal_ids = [azurerm_user_assigned_identity.release_ci_jenkins_io_controller_sponsored.principal_id]
  default_tags                     = local.default_tags
  storage_account_name             = "releaseciagentssponso" # Max 24 chars

  jenkins_infra_ips = {
    privatevpn_subnet = data.azurerm_subnet.private_vnet_data_tier.address_prefixes
  }
}
resource "azurerm_role_assignment" "release_ci_jenkins_io_azurevm_agents_jenkins_sponsored_write_buildsreports_share" {
  provider = azurerm.jenkins-sponsored
  scope    = azurerm_storage_account.builds_reports_jenkins_io.id
  # Allow writing
  role_definition_name = "Storage File Data Privileged Contributor"
  principal_id         = azurerm_user_assigned_identity.release_ci_jenkins_io_azurevm_agents_jenkins_sponsored.principal_id
}
# Allow to read from US East 2 cache fileshare
resource "azurerm_role_assignment" "release_ci_jenkins_io_azurevm_agents_jenkins_sponsored_cache_east_us_2_fileshare_reader" {
  provider = azurerm.jenkins-sponsored

  scope                = azurerm_storage_account.cache_east_us_2.id
  role_definition_name = "Storage File Data Privileged Reader"
  principal_id         = azurerm_user_assigned_identity.release_ci_jenkins_io_azurevm_agents_jenkins_sponsored.principal_id
}

resource "azurerm_role_definition" "release_ci_jenkins_io_controller_vnet_sponsored_reader" {
  provider = azurerm.jenkins-sponsored
  name     = "Read-release-ci-jenkins-io-sponsored-VNET"
  scope    = data.azurerm_virtual_network.release_ci_jenkins_io_sponsored.id

  permissions {
    actions = ["Microsoft.Network/virtualNetworks/read"]
  }
}
resource "azurerm_role_assignment" "release_controller_vnet_jenkins_sponsored_reader" {
  provider           = azurerm.jenkins-sponsored
  scope              = data.azurerm_virtual_network.release_ci_jenkins_io_sponsored.id
  role_definition_id = azurerm_role_definition.release_ci_jenkins_io_controller_vnet_sponsored_reader.role_definition_resource_id
  principal_id       = azurerm_user_assigned_identity.release_ci_jenkins_io_controller_sponsored.principal_id
}
