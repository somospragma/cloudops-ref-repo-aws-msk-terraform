# =============================================================================
# LOCALS.TF - Transformaciones del Ejemplo
# =============================================================================
# PC-IAC-009: Lógica de inyección y transformación
# PC-IAC-012: Estructuras de datos y reutilización
# PC-IAC-025: Construcción de nomenclatura en el Root
# PC-IAC-026: Transformar var.* agregando IDs desde data sources
# =============================================================================

locals {
  # ---------------------------------------------------------------------------
  # Prefijo de Gobernanza (PC-IAC-003, PC-IAC-025)
  # ---------------------------------------------------------------------------
  governance_prefix = "${var.client}-${var.project}-${var.environment}"

  # ---------------------------------------------------------------------------
  # Transformación de Configuraciones MSK (PC-IAC-026)
  # ---------------------------------------------------------------------------
  msk_configurations_transformed = {
    for key, config in var.msk_configurations : key => merge(config, {
      # PC-IAC-025: Construir nombre completo con nomenclatura estándar
      name = "${local.governance_prefix}-msk-config-${key}"
    })
  }

  # ---------------------------------------------------------------------------
  # Transformación de Clusters MSK Provisioned (PC-IAC-026)
  # Inyectar IDs dinámicos desde data sources
  # ---------------------------------------------------------------------------
  msk_clusters_transformed = {
    for key, config in var.msk_clusters : key => merge(config, {
      # PC-IAC-025: Construir nombre completo con nomenclatura estándar
      name = "${local.governance_prefix}-msk-${key}"

      # PC-IAC-009: Inyectar subnet_ids si están vacíos
      subnet_ids = length(config.subnet_ids) > 0 ? config.subnet_ids : data.aws_subnets.private.ids

      # PC-IAC-009: Inyectar security_group_ids si están vacíos
      security_group_ids = length(config.security_group_ids) > 0 ? config.security_group_ids : [data.aws_security_group.msk.id]

      # PC-IAC-009: Inyectar kms_key_arn si está vacío
      kms_key_arn = length(config.kms_key_arn) > 0 ? config.kms_key_arn : data.aws_kms_key.msk.arn

      # PC-IAC-009: Transformar logging_info para inyectar log_group si está vacío
      logging_info = config.logging_info != null ? {
        broker_logs = {
          cloudwatch_logs = {
            enabled   = config.logging_info.broker_logs.cloudwatch_logs.enabled
            log_group = config.logging_info.broker_logs.cloudwatch_logs.enabled && length(config.logging_info.broker_logs.cloudwatch_logs.log_group) == 0 ? data.aws_cloudwatch_log_group.msk.name : config.logging_info.broker_logs.cloudwatch_logs.log_group
          }
          firehose = config.logging_info.broker_logs.firehose
          s3       = config.logging_info.broker_logs.s3
        }
      } : null
    })
  }

  # ---------------------------------------------------------------------------
  # Transformación de Clusters MSK Serverless (PC-IAC-026)
  # Inyectar IDs dinámicos desde data sources
  # ---------------------------------------------------------------------------
  msk_serverless_clusters_transformed = {
    for key, config in var.msk_serverless_clusters : key => merge(config, {
      # PC-IAC-025: Construir nombre completo con nomenclatura estándar
      name = "${local.governance_prefix}-msk-serverless-${key}"

      # PC-IAC-009: Inyectar subnet_ids si están vacíos
      subnet_ids = length(config.subnet_ids) > 0 ? config.subnet_ids : data.aws_subnets.private.ids

      # PC-IAC-009: Inyectar security_group_ids si están vacíos
      security_group_ids = length(config.security_group_ids) > 0 ? config.security_group_ids : [data.aws_security_group.msk.id]
    })
  }
}
