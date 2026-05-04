# =============================================================================
# OUTPUTS.TF - Outputs del Ejemplo
# =============================================================================
# PC-IAC-007: Outputs granulares
# =============================================================================

# -----------------------------------------------------------------------------
# Outputs de Configuraciones MSK
# -----------------------------------------------------------------------------

output "configuration_arns" {
  description = "ARNs de las configuraciones MSK creadas."
  value       = module.msk.configuration_arns
}

output "configurations_summary" {
  description = "Resumen de las configuraciones MSK creadas."
  value       = module.msk.configurations_summary
}

# -----------------------------------------------------------------------------
# Outputs de Clusters Provisioned
# -----------------------------------------------------------------------------

output "cluster_arns" {
  description = "ARNs de los clusters MSK provisioned creados."
  value       = module.msk.cluster_arns
}

output "cluster_names" {
  description = "Nombres de los clusters MSK provisioned creados."
  value       = module.msk.cluster_names
}

output "cluster_uuids" {
  description = "UUIDs de los clusters MSK provisioned (para políticas IAM)."
  value       = module.msk.cluster_uuids
}

output "bootstrap_brokers_tls" {
  description = "Cadenas de conexión bootstrap brokers (TLS) - Provisioned."
  value       = module.msk.bootstrap_brokers_tls
}

output "bootstrap_brokers_sasl_iam" {
  description = "Cadenas de conexión bootstrap brokers (SASL/IAM) - Provisioned."
  value       = module.msk.bootstrap_brokers_sasl_iam
}

output "zookeeper_connect_string" {
  description = "Cadenas de conexión ZooKeeper - Provisioned."
  value       = module.msk.zookeeper_connect_string
}

output "zookeeper_connect_string_tls" {
  description = "Cadenas de conexión ZooKeeper (TLS) - Provisioned."
  value       = module.msk.zookeeper_connect_string_tls
}

output "clusters_summary" {
  description = "Resumen de todos los clusters MSK provisioned creados."
  value       = module.msk.clusters_summary
}

# -----------------------------------------------------------------------------
# Outputs de Clusters Serverless
# -----------------------------------------------------------------------------

output "serverless_cluster_arns" {
  description = "ARNs de los clusters MSK serverless creados."
  value       = module.msk.serverless_cluster_arns
}

output "serverless_cluster_names" {
  description = "Nombres de los clusters MSK serverless creados."
  value       = module.msk.serverless_cluster_names
}

output "serverless_bootstrap_brokers_sasl_iam" {
  description = "Cadenas de conexión bootstrap brokers (SASL/IAM) - Serverless."
  value       = module.msk.serverless_bootstrap_brokers_sasl_iam
}

output "serverless_clusters_summary" {
  description = "Resumen de todos los clusters MSK serverless creados."
  value       = module.msk.serverless_clusters_summary
}

# -----------------------------------------------------------------------------
# Output Combinado
# -----------------------------------------------------------------------------

output "all_clusters_summary" {
  description = "Resumen combinado de todos los clusters MSK."
  value       = module.msk.all_clusters_summary
}

# -----------------------------------------------------------------------------
# Información del Ejemplo
# -----------------------------------------------------------------------------

output "example_info" {
  description = "Información del ejemplo ejecutado."
  value = {
    governance_prefix = local.governance_prefix
    vpc_id            = data.aws_vpc.selected.id
    subnet_ids        = data.aws_subnets.private.ids
    security_group_id = data.aws_security_group.msk.id
    kms_key_arn       = data.aws_kms_key.msk.arn
    region            = data.aws_region.current.id
    account_id        = data.aws_caller_identity.current.account_id
  }
}
