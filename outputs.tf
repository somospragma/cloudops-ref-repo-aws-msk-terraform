# =============================================================================
# OUTPUTS.TF - Salidas del Módulo
# =============================================================================
# PC-IAC-007: Outputs granulares (ARNs/IDs)
# PC-IAC-014: Splat Expressions para extracción limpia
# =============================================================================

# -----------------------------------------------------------------------------
# Outputs de MSK Configurations
# -----------------------------------------------------------------------------

output "configuration_arns" {
  description = "Mapa de ARNs de las configuraciones MSK creadas."
  value       = { for k, v in aws_msk_configuration.this : k => v.arn }
}

output "configuration_latest_revisions" {
  description = "Mapa de últimas revisiones de las configuraciones MSK."
  value       = { for k, v in aws_msk_configuration.this : k => v.latest_revision }
}

output "configurations_summary" {
  description = "Resumen de todas las configuraciones MSK creadas."
  value = {
    for k, v in aws_msk_configuration.this : k => {
      arn             = v.arn
      name            = v.name
      latest_revision = v.latest_revision
    }
  }
}

# -----------------------------------------------------------------------------
# Outputs de Identificación del Cluster Provisioned
# -----------------------------------------------------------------------------

output "cluster_arns" {
  description = "Mapa de ARNs de los clusters MSK provisioned creados."
  value       = { for k, v in aws_msk_cluster.this : k => v.arn }
}

output "cluster_names" {
  description = "Mapa de nombres de los clusters MSK provisioned creados."
  value       = { for k, v in aws_msk_cluster.this : k => v.cluster_name }
}

output "cluster_uuids" {
  description = "Mapa de UUIDs de los clusters MSK provisioned (para políticas IAM)."
  value       = { for k, v in aws_msk_cluster.this : k => v.cluster_uuid }
}

output "current_versions" {
  description = "Mapa de versiones actuales de los clusters MSK provisioned (para actualizaciones)."
  value       = { for k, v in aws_msk_cluster.this : k => v.current_version }
}

# -----------------------------------------------------------------------------
# Outputs de Conectividad - Bootstrap Brokers (Provisioned)
# -----------------------------------------------------------------------------

output "bootstrap_brokers" {
  description = "Mapa de cadenas de conexión bootstrap brokers (PLAINTEXT) - Provisioned."
  value       = { for k, v in aws_msk_cluster.this : k => v.bootstrap_brokers }
}

output "bootstrap_brokers_tls" {
  description = "Mapa de cadenas de conexión bootstrap brokers (TLS) - Provisioned."
  value       = { for k, v in aws_msk_cluster.this : k => v.bootstrap_brokers_tls }
}

output "bootstrap_brokers_sasl_iam" {
  description = "Mapa de cadenas de conexión bootstrap brokers (SASL/IAM) - Provisioned."
  value       = { for k, v in aws_msk_cluster.this : k => v.bootstrap_brokers_sasl_iam }
}

output "bootstrap_brokers_sasl_scram" {
  description = "Mapa de cadenas de conexión bootstrap brokers (SASL/SCRAM) - Provisioned."
  value       = { for k, v in aws_msk_cluster.this : k => v.bootstrap_brokers_sasl_scram }
}

# -----------------------------------------------------------------------------
# Outputs de Conectividad - ZooKeeper (Provisioned)
# -----------------------------------------------------------------------------

output "zookeeper_connect_string" {
  description = "Mapa de cadenas de conexión ZooKeeper - Provisioned."
  value       = { for k, v in aws_msk_cluster.this : k => v.zookeeper_connect_string }
}

output "zookeeper_connect_string_tls" {
  description = "Mapa de cadenas de conexión ZooKeeper (TLS) - Provisioned."
  value       = { for k, v in aws_msk_cluster.this : k => v.zookeeper_connect_string_tls }
}

# -----------------------------------------------------------------------------
# Outputs de Cifrado (Provisioned)
# -----------------------------------------------------------------------------

output "encryption_at_rest_kms_key_arns" {
  description = "Mapa de ARNs de llaves KMS usadas para cifrado en reposo - Provisioned."
  value = {
    for k, v in aws_msk_cluster.this : k => v.encryption_info[0].encryption_at_rest_kms_key_arn
  }
}

# -----------------------------------------------------------------------------
# Outputs Agregados Provisioned (para uso simplificado)
# -----------------------------------------------------------------------------

output "clusters_summary" {
  description = "Resumen de todos los clusters MSK provisioned creados con información clave."
  value = {
    for k, v in aws_msk_cluster.this : k => {
      arn                   = v.arn
      name                  = v.cluster_name
      uuid                  = v.cluster_uuid
      cluster_type          = "provisioned"
      bootstrap_brokers_tls = v.bootstrap_brokers_tls
      bootstrap_brokers_iam = v.bootstrap_brokers_sasl_iam
      zookeeper_connect     = v.zookeeper_connect_string
      zookeeper_connect_tls = v.zookeeper_connect_string_tls
      current_version       = v.current_version
      kms_key_arn           = v.encryption_info[0].encryption_at_rest_kms_key_arn
    }
  }
}

# -----------------------------------------------------------------------------
# Outputs de Identificación del Cluster Serverless
# -----------------------------------------------------------------------------

output "serverless_cluster_arns" {
  description = "Mapa de ARNs de los clusters MSK serverless creados."
  value       = { for k, v in aws_msk_serverless_cluster.this : k => v.arn }
}

output "serverless_cluster_names" {
  description = "Mapa de nombres de los clusters MSK serverless creados."
  value       = { for k, v in aws_msk_serverless_cluster.this : k => v.cluster_name }
}

output "serverless_cluster_uuids" {
  description = "Mapa de UUIDs de los clusters MSK serverless (para políticas IAM)."
  value       = { for k, v in aws_msk_serverless_cluster.this : k => v.cluster_uuid }
}

# -----------------------------------------------------------------------------
# Outputs de Conectividad - Bootstrap Brokers (Serverless)
# -----------------------------------------------------------------------------

output "serverless_bootstrap_brokers_sasl_iam" {
  description = "Mapa de cadenas de conexión bootstrap brokers (SASL/IAM) - Serverless."
  value       = { for k, v in aws_msk_serverless_cluster.this : k => v.bootstrap_brokers_sasl_iam }
}

# -----------------------------------------------------------------------------
# Outputs Agregados Serverless (para uso simplificado)
# -----------------------------------------------------------------------------

output "serverless_clusters_summary" {
  description = "Resumen de todos los clusters MSK serverless creados con información clave."
  value = {
    for k, v in aws_msk_serverless_cluster.this : k => {
      arn                   = v.arn
      name                  = v.cluster_name
      uuid                  = v.cluster_uuid
      cluster_type          = "serverless"
      bootstrap_brokers_iam = v.bootstrap_brokers_sasl_iam
    }
  }
}

# -----------------------------------------------------------------------------
# Output Combinado de Todos los Clusters
# -----------------------------------------------------------------------------

output "all_clusters_summary" {
  description = "Resumen combinado de todos los clusters MSK (provisioned y serverless)."
  value = merge(
    {
      for k, v in aws_msk_cluster.this : k => {
        arn                   = v.arn
        name                  = v.cluster_name
        uuid                  = v.cluster_uuid
        cluster_type          = "provisioned"
        bootstrap_brokers_iam = v.bootstrap_brokers_sasl_iam
      }
    },
    {
      for k, v in aws_msk_serverless_cluster.this : k => {
        arn                   = v.arn
        name                  = v.cluster_name
        uuid                  = v.cluster_uuid
        cluster_type          = "serverless"
        bootstrap_brokers_iam = v.bootstrap_brokers_sasl_iam
      }
    }
  )
}
