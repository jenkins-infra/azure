# The resources groups and virtual networks below are defined here:
# https://github.com/jenkins-infra/azure-net/blob/main/vnets.tf

################################################################################
## Resource Groups
################################################################################
# Defined in https://github.com/jenkins-infra/azure-net/blob/main/vnets.tf
data "azurerm_resource_group" "public" {
  name = "public"
}
data "azurerm_resource_group" "public_sponsored" {
  provider = azurerm.jenkins-sponsored
  name     = "public-sponsored"
}
data "azurerm_resource_group" "private" {
  name = "private"
}
data "azurerm_resource_group" "infra_ci_jenkins_io_sponsored" {
  provider = azurerm.jenkins-sponsored
  name     = "infra-ci-jenkins-io-sponsored"
}
data "azurerm_resource_group" "cert_ci_jenkins_io_sponsored" {
  provider = azurerm.jenkins-sponsored
  name     = "cert-ci-jenkins-io-sponsored"
}
data "azurerm_resource_group" "release_ci_jenkins_io_sponsored" {
  provider = azurerm.jenkins-sponsored
  name     = "release-ci-jenkins-io-sponsored"
}
data "azurerm_resource_group" "trusted_ci_jenkins_io_sponsored" {
  provider = azurerm.jenkins-sponsored
  name     = "trusted-ci-jenkins-io-sponsored"
}
data "azurerm_resource_group" "privatek8s_sponsored" {
  provider = azurerm.jenkins-sponsored
  name     = "privatek8s-sponsored"
}

################################################################################
## Virtual Networks
################################################################################
data "azurerm_virtual_network" "public_sponsored" {
  provider            = azurerm.jenkins-sponsored
  name                = "${data.azurerm_resource_group.public_sponsored.name}-vnet"
  resource_group_name = data.azurerm_resource_group.public_sponsored.name
}
data "azurerm_virtual_network" "private" {
  name                = "${data.azurerm_resource_group.private.name}-vnet"
  resource_group_name = data.azurerm_resource_group.private.name
}
# Reference to the PostgreSQL/MySql dedicated network external resources
data "azurerm_virtual_network" "public_db" {
  name                = "${data.azurerm_resource_group.public.name}-db-vnet"
  resource_group_name = data.azurerm_resource_group.public.name
}
data "azurerm_virtual_network" "infra_ci_jenkins_io_sponsored" {
  provider            = azurerm.jenkins-sponsored
  name                = "${data.azurerm_resource_group.infra_ci_jenkins_io_sponsored.name}-vnet"
  resource_group_name = data.azurerm_resource_group.infra_ci_jenkins_io_sponsored.name
}
data "azurerm_virtual_network" "cert_ci_jenkins_io_sponsored" {
  provider            = azurerm.jenkins-sponsored
  name                = "${data.azurerm_resource_group.cert_ci_jenkins_io_sponsored.name}-vnet"
  resource_group_name = data.azurerm_resource_group.cert_ci_jenkins_io_sponsored.name
}
data "azurerm_virtual_network" "release_ci_jenkins_io_sponsored" {
  provider            = azurerm.jenkins-sponsored
  name                = "${data.azurerm_resource_group.release_ci_jenkins_io_sponsored.name}-vnet"
  resource_group_name = data.azurerm_resource_group.release_ci_jenkins_io_sponsored.name
}
data "azurerm_virtual_network" "trusted_ci_jenkins_io_sponsored" {
  provider            = azurerm.jenkins-sponsored
  name                = "${data.azurerm_resource_group.trusted_ci_jenkins_io_sponsored.name}-vnet"
  resource_group_name = data.azurerm_resource_group.trusted_ci_jenkins_io_sponsored.name
}
data "azurerm_virtual_network" "privatek8s_sponsored" {
  provider            = azurerm.jenkins-sponsored
  name                = "${data.azurerm_resource_group.privatek8s_sponsored.name}-vnet"
  resource_group_name = data.azurerm_resource_group.privatek8s_sponsored.name
}

################################################################################
## SUB NETWORKS
################################################################################
# Defined in https://github.com/jenkins-infra/azure-net/blob/main/vpn.tf
data "azurerm_subnet" "private_vnet_data_tier" {
  name                 = "${data.azurerm_virtual_network.private.name}-data-tier"
  virtual_network_name = data.azurerm_virtual_network.private.name
  resource_group_name  = data.azurerm_resource_group.private.name
}
data "azurerm_subnet" "publick8s_sponsored" {
  provider             = azurerm.jenkins-sponsored
  name                 = "publick8s-sponsored"
  resource_group_name  = data.azurerm_resource_group.public_sponsored.name
  virtual_network_name = data.azurerm_virtual_network.public_sponsored.name
}
data "azurerm_subnet" "infra_ci_jenkins_io_sponsored_ephemeral_agents" {
  provider             = azurerm.jenkins-sponsored
  name                 = "${data.azurerm_virtual_network.infra_ci_jenkins_io_sponsored.name}-ephemeral-agents"
  virtual_network_name = data.azurerm_virtual_network.infra_ci_jenkins_io_sponsored.name
  resource_group_name  = data.azurerm_virtual_network.infra_ci_jenkins_io_sponsored.resource_group_name
}
data "azurerm_subnet" "infra_ci_jenkins_io_sponsored_packer_builds" {
  provider             = azurerm.jenkins-sponsored
  name                 = "${data.azurerm_virtual_network.infra_ci_jenkins_io_sponsored.name}-packer-builds"
  virtual_network_name = data.azurerm_virtual_network.infra_ci_jenkins_io_sponsored.name
  resource_group_name  = data.azurerm_virtual_network.infra_ci_jenkins_io_sponsored.resource_group_name
}
data "azurerm_subnet" "infra_ci_jenkins_io_sponsored_kubernetes_agents" {
  provider             = azurerm.jenkins-sponsored
  name                 = "${data.azurerm_virtual_network.infra_ci_jenkins_io_sponsored.name}-kubernetes-agents"
  virtual_network_name = data.azurerm_virtual_network.infra_ci_jenkins_io_sponsored.name
  resource_group_name  = data.azurerm_virtual_network.infra_ci_jenkins_io_sponsored.resource_group_name
}
data "azurerm_subnet" "infra_ci_jenkins_io_sponsored_commons" {
  provider             = azurerm.jenkins-sponsored
  name                 = "${data.azurerm_virtual_network.infra_ci_jenkins_io_sponsored.name}-commons"
  virtual_network_name = data.azurerm_virtual_network.infra_ci_jenkins_io_sponsored.name
  resource_group_name  = data.azurerm_virtual_network.infra_ci_jenkins_io_sponsored.resource_group_name
}
data "azurerm_subnet" "cert_ci_jenkins_io_sponsored_ephemeral_agents" {
  provider             = azurerm.jenkins-sponsored
  name                 = "${data.azurerm_virtual_network.cert_ci_jenkins_io_sponsored.name}-ephemeral-agents"
  virtual_network_name = data.azurerm_virtual_network.cert_ci_jenkins_io_sponsored.name
  resource_group_name  = data.azurerm_virtual_network.cert_ci_jenkins_io_sponsored.resource_group_name
}
data "azurerm_subnet" "cert_ci_jenkins_io_sponsored_commons" {
  provider             = azurerm.jenkins-sponsored
  name                 = "${data.azurerm_virtual_network.cert_ci_jenkins_io_sponsored.name}-commons"
  virtual_network_name = data.azurerm_virtual_network.cert_ci_jenkins_io_sponsored.name
  resource_group_name  = data.azurerm_virtual_network.cert_ci_jenkins_io_sponsored.resource_group_name
}
data "azurerm_subnet" "cert_ci_jenkins_io_sponsored_controller" {
  provider             = azurerm.jenkins-sponsored
  name                 = "${data.azurerm_virtual_network.cert_ci_jenkins_io_sponsored.name}-controller"
  virtual_network_name = data.azurerm_virtual_network.cert_ci_jenkins_io_sponsored.name
  resource_group_name  = data.azurerm_virtual_network.cert_ci_jenkins_io_sponsored.resource_group_name
}
data "azurerm_subnet" "trusted_ci_jenkins_io_sponsored_ephemeral_agents" {
  provider             = azurerm.jenkins-sponsored
  name                 = "${data.azurerm_virtual_network.trusted_ci_jenkins_io_sponsored.name}-ephemeral-agents"
  virtual_network_name = data.azurerm_virtual_network.trusted_ci_jenkins_io_sponsored.name
  resource_group_name  = data.azurerm_virtual_network.trusted_ci_jenkins_io_sponsored.resource_group_name
}
data "azurerm_subnet" "trusted_ci_jenkins_io_sponsored_permanent_agents" {
  provider             = azurerm.jenkins-sponsored
  name                 = "${data.azurerm_virtual_network.trusted_ci_jenkins_io_sponsored.name}-permanent-agents"
  virtual_network_name = data.azurerm_virtual_network.trusted_ci_jenkins_io_sponsored.name
  resource_group_name  = data.azurerm_virtual_network.trusted_ci_jenkins_io_sponsored.resource_group_name
}
data "azurerm_subnet" "trusted_ci_jenkins_io_sponsored_commons" {
  provider             = azurerm.jenkins-sponsored
  name                 = "${data.azurerm_virtual_network.trusted_ci_jenkins_io_sponsored.name}-commons"
  virtual_network_name = data.azurerm_virtual_network.trusted_ci_jenkins_io_sponsored.name
  resource_group_name  = data.azurerm_virtual_network.trusted_ci_jenkins_io_sponsored.resource_group_name
}
data "azurerm_subnet" "trusted_ci_jenkins_io_sponsored_controller" {
  provider             = azurerm.jenkins-sponsored
  name                 = "${data.azurerm_virtual_network.trusted_ci_jenkins_io_sponsored.name}-controller"
  virtual_network_name = data.azurerm_virtual_network.trusted_ci_jenkins_io_sponsored.name
  resource_group_name  = data.azurerm_virtual_network.trusted_ci_jenkins_io_sponsored.resource_group_name
}
data "azurerm_subnet" "release_ci_jenkins_io_sponsored_ephemeral_agents" {
  provider             = azurerm.jenkins-sponsored
  name                 = "${data.azurerm_virtual_network.release_ci_jenkins_io_sponsored.name}-ephemeral-agents"
  virtual_network_name = data.azurerm_virtual_network.release_ci_jenkins_io_sponsored.name
  resource_group_name  = data.azurerm_virtual_network.release_ci_jenkins_io_sponsored.resource_group_name
}
data "azurerm_subnet" "release_ci_jenkins_io_sponsored_commons" {
  provider             = azurerm.jenkins-sponsored
  name                 = "${data.azurerm_virtual_network.release_ci_jenkins_io_sponsored.name}-commons"
  virtual_network_name = data.azurerm_virtual_network.release_ci_jenkins_io_sponsored.name
  resource_group_name  = data.azurerm_virtual_network.release_ci_jenkins_io_sponsored.resource_group_name
}
data "azurerm_subnet" "privatek8s_sponsored_commons" {
  provider             = azurerm.jenkins-sponsored
  name                 = "privatek8s-sponsored-commons"
  resource_group_name  = data.azurerm_virtual_network.privatek8s_sponsored.resource_group_name
  virtual_network_name = data.azurerm_virtual_network.privatek8s_sponsored.name
}
data "azurerm_subnet" "privatek8s_sponsored_app" {
  provider             = azurerm.jenkins-sponsored
  name                 = "privatek8s-sponsored-app"
  resource_group_name  = data.azurerm_virtual_network.privatek8s_sponsored.resource_group_name
  virtual_network_name = data.azurerm_virtual_network.privatek8s_sponsored.name
}
data "azurerm_subnet" "privatek8s_sponsored_release_ci_jenkins_io_controller" {
  provider             = azurerm.jenkins-sponsored
  name                 = "privatek8s-sponsored-release-ci-jenkins-io-controller"
  resource_group_name  = data.azurerm_virtual_network.privatek8s_sponsored.resource_group_name
  virtual_network_name = data.azurerm_virtual_network.privatek8s_sponsored.name
}
data "azurerm_subnet" "privatek8s_sponsored_release_ci_jenkins_io_agents" {
  provider             = azurerm.jenkins-sponsored
  name                 = "privatek8s-sponsored-release-ci-jenkins-io-agents"
  resource_group_name  = data.azurerm_virtual_network.privatek8s_sponsored.resource_group_name
  virtual_network_name = data.azurerm_virtual_network.privatek8s_sponsored.name
}
data "azurerm_subnet" "privatek8s_sponsored_infra_ci_jenkins_io_controller" {
  provider             = azurerm.jenkins-sponsored
  name                 = "privatek8s-sponsored-infra-ci-jenkins-io-controller"
  resource_group_name  = data.azurerm_virtual_network.privatek8s_sponsored.resource_group_name
  virtual_network_name = data.azurerm_virtual_network.privatek8s_sponsored.name
}
