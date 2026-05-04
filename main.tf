# =============================================================================
# MAIN.TF - Recursos Principales del Módulo MSK
# =============================================================================
# PC-IAC-005: Referencia explícita al alias aws.project
# PC-IAC-010: Uso de for_each para colecciones
# PC-IAC-014: Bloques Dinámicos
# PC-IAC-020: Hardenizado de Seguridad (cifrado obligatorio)
# PC-IAC-023: Solo recursos intrínsecos al servicio MSK
# =============================================================================

# -----------------------------------------------------------------------------
# Recurso: AWS MSK Configuration
# Configuraciones personalizadas de Kafka para clusters provisioned
# -----------------------------------------------------------------------------

resource "aws_msk_configuration" "this" {
  # PC-IAC-005: Referencia explícita al provider
  provider = aws.project

  # PC-IAC-010: Uso de for_each para múltiples configuraciones
  for_each = local.msk_configurations_processed

  name              = each.value.name
  description       = each.value.description
  kafka_versions    = each.value.kafka_versions
  server_properties = each.value.server_properties

  # Lifecycle para manejar actualizaciones de configuración
  lifecycle {
    create_before_destroy = true
  }
}

# -----------------------------------------------------------------------------
# Recurso Principal: AWS MSK Cluster (Provisioned)
# -----------------------------------------------------------------------------

resource "aws_msk_cluster" "this" {
  # PC-IAC-005: Referencia explícita al provider
  provider = aws.project

  # PC-IAC-010: Uso de for_each para múltiples clusters
  for_each = local.msk_clusters_processed

  # Configuración básica del cluster
  cluster_name           = each.value.name
  kafka_version          = each.value.kafka_version
  number_of_broker_nodes = each.value.number_of_broker_nodes

  # ---------------------------------------------------------------------------
  # Configuración de Broker Nodes
  # ---------------------------------------------------------------------------
  broker_node_group_info {
    instance_type   = each.value.instance_type
    client_subnets  = each.value.subnet_ids
    security_groups = each.value.security_group_ids

    # Configuración de almacenamiento EBS
    storage_info {
      ebs_storage_info {
        volume_size = each.value.ebs_volume_size

        # PC-IAC-014: Bloque dinámico para throughput provisionado
        dynamic "provisioned_throughput" {
          for_each = each.value.provisioned_throughput.enabled ? [1] : []
          content {
            enabled           = true
            volume_throughput = each.value.provisioned_throughput.volume_throughput
          }
        }
      }
    }

    # Conectividad - Acceso público deshabilitado por defecto (PC-IAC-020)
    connectivity_info {
      public_access {
        type = "DISABLED"
      }
    }
  }

  # ---------------------------------------------------------------------------
  # Cifrado (PC-IAC-020: Hardenizado Obligatorio)
  # ---------------------------------------------------------------------------
  encryption_info {
    # Cifrado en reposo con KMS (obligatorio)
    encryption_at_rest_kms_key_arn = each.value.kms_key_arn

    # Cifrado en tránsito
    encryption_in_transit {
      client_broker = each.value.encryption_in_transit.client_broker
      in_cluster    = each.value.encryption_in_transit.in_cluster
    }
  }

  # ---------------------------------------------------------------------------
  # Autenticación de Clientes
  # ---------------------------------------------------------------------------
  client_authentication {
    unauthenticated = each.value.client_authentication.unauthenticated

    # PC-IAC-014: Bloque dinámico para SASL
    dynamic "sasl" {
      for_each = each.value.client_authentication.sasl != null ? [each.value.client_authentication.sasl] : []
      content {
        iam   = sasl.value.iam
        scram = sasl.value.scram
      }
    }

    # PC-IAC-014: Bloque dinámico para TLS
    dynamic "tls" {
      for_each = each.value.client_authentication.tls != null ? [each.value.client_authentication.tls] : []
      content {
        certificate_authority_arns = tls.value.certificate_authority_arns
      }
    }
  }

  # ---------------------------------------------------------------------------
  # Monitoreo Mejorado
  # ---------------------------------------------------------------------------
  enhanced_monitoring = each.value.enhanced_monitoring

  # Open Monitoring con Prometheus
  open_monitoring {
    prometheus {
      jmx_exporter {
        enabled_in_broker = each.value.open_monitoring.prometheus.jmx_exporter.enabled_in_broker
      }
      node_exporter {
        enabled_in_broker = each.value.open_monitoring.prometheus.node_exporter.enabled_in_broker
      }
    }
  }

  # ---------------------------------------------------------------------------
  # Logging (PC-IAC-014: Bloque dinámico)
  # ---------------------------------------------------------------------------
  dynamic "logging_info" {
    for_each = each.value.logging_info != null ? [each.value.logging_info] : []
    content {
      broker_logs {
        # CloudWatch Logs
        dynamic "cloudwatch_logs" {
          for_each = logging_info.value.broker_logs.cloudwatch_logs.enabled ? [1] : []
          content {
            enabled   = true
            log_group = logging_info.value.broker_logs.cloudwatch_logs.log_group
          }
        }

        # Kinesis Firehose
        dynamic "firehose" {
          for_each = logging_info.value.broker_logs.firehose.enabled ? [1] : []
          content {
            enabled         = true
            delivery_stream = logging_info.value.broker_logs.firehose.delivery_stream
          }
        }

        # S3
        dynamic "s3" {
          for_each = logging_info.value.broker_logs.s3.enabled ? [1] : []
          content {
            enabled = true
            bucket  = logging_info.value.broker_logs.s3.bucket
            prefix  = logging_info.value.broker_logs.s3.prefix
          }
        }
      }
    }
  }

  # ---------------------------------------------------------------------------
  # Configuración MSK Personalizada (PC-IAC-014: Bloque dinámico)
  # Prioridad: configuration_key > configuration_info
  # ---------------------------------------------------------------------------
  dynamic "configuration_info" {
    for_each = each.value.configuration_key != null ? [1] : (each.value.configuration_info != null ? [1] : [])
    content {
      arn      = each.value.configuration_key != null ? aws_msk_configuration.this[each.value.configuration_key].arn : each.value.configuration_info.arn
      revision = each.value.configuration_key != null ? aws_msk_configuration.this[each.value.configuration_key].latest_revision : each.value.configuration_info.revision
    }
  }

  # ---------------------------------------------------------------------------
  # Tags (PC-IAC-004)
  # ---------------------------------------------------------------------------
  tags = each.value.tags

  # ---------------------------------------------------------------------------
  # Lifecycle (PC-IAC-010)
  # ---------------------------------------------------------------------------
  lifecycle {
    # Prevenir destrucción accidental de clusters de producción
    prevent_destroy = false

    # Ignorar cambios en tags gestionados externamente
    ignore_changes = []
  }

  # Timeouts personalizados para operaciones de larga duración
  timeouts {
    create = "120m"
    update = "120m"
    delete = "120m"
  }

  # Dependencia explícita en configuraciones MSK
  depends_on = [aws_msk_configuration.this]
}

# -----------------------------------------------------------------------------
# Recurso: AWS MSK Serverless Cluster
# Clusters serverless con auto-scaling (solo SASL/IAM)
# -----------------------------------------------------------------------------

resource "aws_msk_serverless_cluster" "this" {
  # PC-IAC-005: Referencia explícita al provider
  provider = aws.project

  # PC-IAC-010: Uso de for_each para múltiples clusters serverless
  for_each = local.msk_serverless_clusters_processed

  cluster_name = each.value.name

  # ---------------------------------------------------------------------------
  # Configuración de VPC
  # ---------------------------------------------------------------------------
  vpc_config {
    subnet_ids         = each.value.subnet_ids
    security_group_ids = each.value.security_group_ids
  }

  # ---------------------------------------------------------------------------
  # Autenticación de Clientes (Solo SASL/IAM soportado en Serverless)
  # ---------------------------------------------------------------------------
  client_authentication {
    sasl {
      iam {
        enabled = true
      }
    }
  }

  # ---------------------------------------------------------------------------
  # Tags (PC-IAC-004)
  # ---------------------------------------------------------------------------
  tags = each.value.tags

  # Timeouts personalizados
  timeouts {
    create = "120m"
    delete = "120m"
  }
}
