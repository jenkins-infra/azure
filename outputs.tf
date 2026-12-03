resource "local_file" "jenkins_infra_data_report" {
  content = jsonencode({
    "cert.ci.jenkins.io" = {
      "agents_azure_vms_jenkins_sponsored" = {
        "resource_group_name"         = module.cert_ci_jenkins_io_azurevm_agents_jenkins_sponsored.ephemeral_agents_resource_group_name,
        "network_resource_group_name" = module.cert_ci_jenkins_io_azurevm_agents_jenkins_sponsored.ephemeral_agents_network_rg_name,
        "virtual_network_name"        = module.cert_ci_jenkins_io_azurevm_agents_jenkins_sponsored.ephemeral_agents_network_name,
        "sub_network_name"            = module.cert_ci_jenkins_io_azurevm_agents_jenkins_sponsored.ephemeral_agents_subnet_name,
        "storage_account_name"        = module.cert_ci_jenkins_io_azurevm_agents_jenkins_sponsored.ephemeral_agents_storage_account_name,
        "user_assigned_identity"      = azurerm_user_assigned_identity.cert_ci_jenkins_io_azurevm_agents_jenkins_sponsored.id,
      },
    },
    "infra.ci.jenkins.io" = {
      "controller_namespace"       = kubernetes_namespace_v1.privatek8s_sponsored["infra-ci-jenkins-io"].metadata[0].name,
      "controller_service_account" = kubernetes_service_account_v1.privatek8s_sponsored_infra_ci_jenkins_io_controller.metadata[0].name,
      "controller_pvc"             = kubernetes_persistent_volume_claim_v1.privatek8s_sponsored_infra_ci_jenkins_io_data.metadata[0].name,
      "agents_azure_vms_sponsored" = {
        "resource_group_name"         = module.infra_ci_jenkins_io_azurevm_agents_jenkins_sponsored.ephemeral_agents_resource_group_name,
        "network_resource_group_name" = module.infra_ci_jenkins_io_azurevm_agents_jenkins_sponsored.ephemeral_agents_network_rg_name,
        "virtual_network_name"        = module.infra_ci_jenkins_io_azurevm_agents_jenkins_sponsored.ephemeral_agents_network_name,
        "sub_network_name"            = module.infra_ci_jenkins_io_azurevm_agents_jenkins_sponsored.ephemeral_agents_subnet_name,
        "storage_account_name"        = module.infra_ci_jenkins_io_azurevm_agents_jenkins_sponsored.ephemeral_agents_storage_account_name,
        "user_assigned_identity"      = azurerm_user_assigned_identity.infra_ci_jenkins_io_agents_jenkins_sponsored.id,
      },
      "agents_kubernetes_clusters" = {
        "infracijenkinsio_agents_1" = {
          "hostname"           = local.aks_clusters_outputs.infracijenkinsio_agents_1.cluster_hostname
          "kubernetes_version" = local.aks_clusters["infracijenkinsio_agents_1"].kubernetes_version
          "agents_namespaces" = {
            "${kubernetes_namespace_v1.infracijenkinsio_agents_1_infra_ci_jenkins_io_agents.metadata[0].name}" = {
              pods_quota = 150,
            },
          },
          "agents_service_account" = kubernetes_service_account_v1.infracijenkinsio_agents_1_infra_ci_jenkins_io_agents.metadata[0].name,
        },
      },
    },
    "release.ci.jenkins.io" = {
      "controller_namespace"       = kubernetes_namespace_v1.privatek8s_sponsored["release-ci-jenkins-io"].metadata[0].name,
      "controller_service_account" = kubernetes_service_account_v1.privatek8s_sponsored_release_ci_jenkins_io_controller.metadata[0].name,
      "controller_pvc"             = kubernetes_persistent_volume_claim_v1.privatek8s_sponsored_release_ci_jenkins_io_data.metadata[0].name,
      "agents_azure_vms_sponsored" = {
        "resource_group_name"         = module.release_ci_jenkins_io_azurevm_agents_jenkins_sponsored.ephemeral_agents_resource_group_name,
        "network_resource_group_name" = module.release_ci_jenkins_io_azurevm_agents_jenkins_sponsored.ephemeral_agents_network_rg_name,
        "virtual_network_name"        = module.release_ci_jenkins_io_azurevm_agents_jenkins_sponsored.ephemeral_agents_network_name,
        "sub_network_name"            = module.release_ci_jenkins_io_azurevm_agents_jenkins_sponsored.ephemeral_agents_subnet_name,
        "storage_account_name"        = module.release_ci_jenkins_io_azurevm_agents_jenkins_sponsored.ephemeral_agents_storage_account_name,
        "user_assigned_identity"      = azurerm_user_assigned_identity.release_ci_jenkins_io_agents_sponsored.id,
      },
      "agents_kubernetes_clusters" = {
        "privatek8s-sponsored" = {
          "agents_service_account" = kubernetes_service_account_v1.privatek8s_sponsored_release_ci_jenkins_io_agents.metadata[0].name,
        }
        "persistentVolumeClaims" = {
          "data-storage-jenkins-io" = {
            "share_uri" = "/",
            "pvc_name"  = kubernetes_persistent_volume_claim_v1.privatek8s_sponsored_release_ci_jenkins_io_agents_data_storage.metadata[0].name,
          }
        }
      }
    },
    "trusted.ci.jenkins.io" = {
      "agents_azure_vms_jenkins_sponsored" = {
        "resource_group_name"         = module.trusted_ci_jenkins_io_azurevm_agents_jenkins_sponsored.ephemeral_agents_resource_group_name,
        "network_resource_group_name" = module.trusted_ci_jenkins_io_azurevm_agents_jenkins_sponsored.ephemeral_agents_network_rg_name,
        "virtual_network_name"        = module.trusted_ci_jenkins_io_azurevm_agents_jenkins_sponsored.ephemeral_agents_network_name,
        "sub_network_name"            = module.trusted_ci_jenkins_io_azurevm_agents_jenkins_sponsored.ephemeral_agents_subnet_name,
        "storage_account_name"        = module.trusted_ci_jenkins_io_azurevm_agents_jenkins_sponsored.ephemeral_agents_storage_account_name,
        "user_assigned_identity"      = azurerm_user_assigned_identity.trusted_ci_jenkins_io_azurevm_agents_jenkins_sponsored.id,
      },
    },
    "get.jenkins.io" = {
      "mirrorbits" = {
        "share_uri" = "/get.jenkins.io/mirrorbits/",
        "pvc_name"  = kubernetes_persistent_volume_claim_v1.publick8s_sponsored_azurefiles["get-jenkins-io"].metadata[0].name,
      },
      "httpd" = {
        "share_uri" = "/get.jenkins.io/mirrorbits/",
        "pvc_name"  = kubernetes_persistent_volume_claim_v1.publick8s_sponsored_azurefiles["get-jenkins-io"].metadata[0].name,
      },
      "geoipdata" = {
        "pvc_name" = kubernetes_persistent_volume_claim_v1.publick8s_sponsored_azurefiles["geoipdb-get-jenkins-io"].metadata[0].name,
      }
    },
    "updates.jenkins.io" = {
      "content" = {
        "share_uri" = "/updates.jenkins.io/content/",
        "pvc_name"  = kubernetes_persistent_volume_claim_v1.publick8s_sponsored_azurefiles["updates-jenkins-io"].metadata[0].name,
      },
      "redirections" = {
        "share_uri" = "/updates.jenkins.io/redirections/",
        "pvc_name"  = kubernetes_persistent_volume_claim_v1.publick8s_sponsored_azurefiles["updates-jenkins-io"].metadata[0].name,
      },
      "geoipdata" = {
        "pvc_name" = kubernetes_persistent_volume_claim_v1.publick8s_sponsored_azurefiles["geoipdb-updates-jenkins-io"].metadata[0].name,
      }
    },
    "ldap.jenkins.io" = {
      "data" = {
        "pvc_name" = kubernetes_persistent_volume_claim_v1.publick8s_sponsored_datadisks["ldap-jenkins-io"].metadata[0].name,
      },
      "backup" = {
        "pvc_name" = kubernetes_persistent_volume_claim_v1.publick8s_sponsored_azurefiles["ldap-jenkins-io-backup"].metadata[0].name,
      },
    },
    "puppet.jenkins.io" = {
      "ipv4" = azurerm_public_ip.puppet_jenkins_io.ip_address,
      # DMZ: same in and out public IP
      "outbound_ips" = azurerm_public_ip.puppet_jenkins_io.ip_address,
    },
    "javadoc.jenkins.io" = {
      "data" = {
        "share_uri" = "/javadoc.jenkins.io/",
        "pvc_name"  = kubernetes_persistent_volume_claim_v1.publick8s_sponsored_azurefiles["javadoc-jenkins-io"].metadata[0].name,
      },
      "namespace" = kubernetes_namespace_v1.publick8s_sponsored_namespaces["javadoc-jenkins-io"].metadata[0].name,
    },
    "www.jenkins.io" = {
      "data" = {
        "share_uri" = "/www.jenkins.io/en/",
        "pvc_name"  = kubernetes_persistent_volume_claim_v1.publick8s_sponsored_azurefiles["www-jenkins-io"].metadata[0].name,
      },
      "namespace" = kubernetes_namespace_v1.publick8s_sponsored_namespaces["www-jenkins-io"].metadata[0].name,
    },
    "reports.jenkins.io" = {
      "data" = {
        "pvc_name" = kubernetes_persistent_volume_claim_v1.publick8s_sponsored_azurefiles["reports-jenkins-io"].metadata[0].name,
      },
      "namespace" = kubernetes_namespace_v1.publick8s_sponsored_namespaces["reports-jenkins-io"].metadata[0].name,
    },
    "publick8s-sponsored" = {
      hostname           = azurerm_kubernetes_cluster.publick8s_sponsored.fqdn,
      kubernetes_version = local.aks_clusters.publick8s_sponsored.kubernetes_version
      pod_cidrs          = concat(flatten(azurerm_kubernetes_cluster.publick8s_sponsored.network_profile[*].pod_cidrs)),
      lb_outbound_ips = {
        "ipv4" = [for id, pip in data.azurerm_public_ip.publick8s_sponsored_lb_outbound : pip.ip_address if can(cidrnetmask("${pip.ip_address}/32"))],
        "ipv6" = [for id, pip in data.azurerm_public_ip.publick8s_sponsored_lb_outbound : pip.ip_address if !can(cidrnetmask("${pip.ip_address}/32"))],
      },
    },
    "privatek8s-sponsored" = {
      hostname           = local.aks_clusters_outputs["privatek8s-sponsored"].cluster_hostname,
      kubernetes_version = local.aks_clusters["privatek8s-sponsored"].kubernetes_version,
      # Outbound IPs are in azure-net (NAT gateway outbound IPs
      public_inbound_lb = {
        "public_ip_name"    = azurerm_public_ip.privatek8s_sponsored_public.name,
        "public_ip_rg_name" = azurerm_public_ip.privatek8s_sponsored_public.resource_group_name,
        "subnet"            = data.azurerm_subnet.privatek8s_sponsored_commons.name,
      }
      private_inbound_ips = {
        "ipv4" = azurerm_dns_a_record.privatek8s_sponsored_private.records,
      }
    },
    "dockerhubmirror.azurecr.io" = {
      "private_ip_addresses" = module.certcijenkinsiosponsored_acr_pe.private_endpoint_nic_ip_addresses,
    },
    "admin_public_ips" = local.admin_public_ips,
  })
  filename = "${path.module}/jenkins-infra-data-reports/azure.json"
}
output "jenkins_infra_data_report" {
  value = local_file.jenkins_infra_data_report.content
}

# infra.ci Azure storage credentials
output "infraci_pluginsjenkinsio_fileshare_serviceprincipal_writer_application_client_id" {
  value = module.infraci_pluginsjenkinsio_fileshare_serviceprincipal_writer.fileshare_serviceprincipal_writer_application_client_id
}
output "infraci_pluginsjenkinsio_fileshare_serviceprincipal_writer_application_client_password" {
  sensitive = true
  value     = module.infraci_pluginsjenkinsio_fileshare_serviceprincipal_writer.fileshare_serviceprincipal_writer_application_client_password
}
output "infraci_contributorsjenkinsio_fileshare_serviceprincipal_writer_application_client_id" {
  value = module.infraci_contributorsjenkinsio_fileshare_serviceprincipal_writer.fileshare_serviceprincipal_writer_application_client_id
}
output "infraci_contributorsjenkinsio_fileshare_serviceprincipal_writer_application_client_password" {
  sensitive = true
  value     = module.infraci_contributorsjenkinsio_fileshare_serviceprincipal_writer.fileshare_serviceprincipal_writer_application_client_password
}
output "infraci_docsjenkinsio_fileshare_serviceprincipal_writer_application_client_id" {
  value = module.infraci_docsjenkinsio_fileshare_serviceprincipal_writer.fileshare_serviceprincipal_writer_application_client_id
}
output "infraci_docsjenkinsio_fileshare_serviceprincipal_writer_application_client_password" {
  sensitive = true
  value     = module.infraci_docsjenkinsio_fileshare_serviceprincipal_writer.fileshare_serviceprincipal_writer_application_client_password
}
output "infraci_statsjenkinsio_fileshare_serviceprincipal_writer_application_client_id" {
  value = module.infraci_statsjenkinsio_fileshare_serviceprincipal_writer.fileshare_serviceprincipal_writer_application_client_id
}
output "infraci_statsjenkinsio_fileshare_serviceprincipal_writer_application_client_password" {
  sensitive = true
  value     = module.infraci_statsjenkinsio_fileshare_serviceprincipal_writer.fileshare_serviceprincipal_writer_application_client_password
}
output "infraci_reportsjenkinsio_fileshare_serviceprincipal_writer_application_client_id" {
  value = module.infraci_reportsjenkinsio_fileshare_serviceprincipal_writer.fileshare_serviceprincipal_writer_application_client_id
}
output "infraci_reportsjenkinsio_fileshare_serviceprincipal_writer_application_client_password" {
  sensitive = true
  value     = module.infraci_reportsjenkinsio_fileshare_serviceprincipal_writer.fileshare_serviceprincipal_writer_application_client_password
}
output "infraci_cronjobs_geoipdb_fileshare_serviceprincipal_writer_application_client_id" {
  value = module.infraci_cronjobs_geoipdb_fileshare_serviceprincipal_writer.fileshare_serviceprincipal_writer_application_client_id
}
output "infraci_cronjobs_geoipdb_fileshare_serviceprincipal_writer_application_client_password" {
  sensitive = true
  value     = module.infraci_cronjobs_geoipdb_fileshare_serviceprincipal_writer.fileshare_serviceprincipal_writer_application_client_password
}
output "cert_ci_jenkins_io_acr_docker_username" {
  value = azuread_service_principal.cert_ci_jenkins_io_acr_dockerhub_mirror.client_id
}
# Credential to set up in cert.ci.jenkins.io
output "cert_ci_jenkins_io_acr_docker_password" {
  sensitive = true
  value     = azuread_application_password.cert_ci_jenkins_io_acr_dockerhub_mirror.value
}
# Caches
output "cache_east_us_2_fileshare_serviceprincipal_writer_application_client_id" {
  value = module.cache_east_us_2_fileshare_serviceprincipal_writer.fileshare_serviceprincipal_writer_application_client_id
}
output "cache_east_us_2_fileshare_serviceprincipal_writer_application_client_password" {
  sensitive = true
  value     = module.cache_east_us_2_fileshare_serviceprincipal_writer.fileshare_serviceprincipal_writer_application_client_password
}
output "cache_sweden_central_fileshare_serviceprincipal_writer_application_client_id" {
  value = module.cache_sweden_central_fileshare_serviceprincipal_writer.fileshare_serviceprincipal_writer_application_client_id
}
output "cache_sweden_central_fileshare_serviceprincipal_writer_application_client_password" {
  sensitive = true
  value     = module.cache_sweden_central_fileshare_serviceprincipal_writer.fileshare_serviceprincipal_writer_application_client_password
}
