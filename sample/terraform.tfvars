# =============================================================================
# TERRAFORM.TFVARS - Configuración de Ejemplo
# =============================================================================
# PC-IAC-024: Origen de configuración compleja
# PC-IAC-026: Configuración declarativa sin IDs hardcodeados
# =============================================================================

# -----------------------------------------------------------------------------
# Variables de Gobernanza
# -----------------------------------------------------------------------------

client      = "pragma"
project     = "streaming"
environment = "dev"
region      = "us-east-1"

# -----------------------------------------------------------------------------
# Configuraciones MSK Personalizadas
# PC-IAC-026: Propiedades de Kafka para clusters provisioned
# -----------------------------------------------------------------------------

msk_configurations = {
  "optimized" = {
    description       = "Configuración optimizada para alto throughput"
    kafka_versions    = ["3.6.0", "3.7.x"]
    server_properties = <<-PROPERTIES
auto.create.topics.enable = false
delete.topic.enable = true
log.retention.hours = 168
log.retention.bytes = 1073741824
num.partitions = 6
default.replication.factor = 3
min.insync.replicas = 2
unclean.leader.election.enable = false
log.message.timestamp.type = CreateTime
PROPERTIES
    additional_tags = {
      "ConfigType" = "high-throughput"
    }
  }
}

# -----------------------------------------------------------------------------
# Configuración de Clusters MSK Provisioned
# PC-IAC-026: Campos vacíos se llenarán desde data sources en locals.tf
# -----------------------------------------------------------------------------

msk_clusters = {
  "main" = {
    # Configuración básica
    kafka_version          = "3.6.0"
    number_of_broker_nodes = 3
    instance_type          = "kafka.m5.large"
    ebs_volume_size        = 100

    # Networking - Se llenarán automáticamente desde data sources
    subnet_ids         = [] # Se inyectará desde data.aws_subnets.private.ids
    security_group_ids = [] # Se inyectará desde data.aws_security_group.msk.id

    # Seguridad - Se llenará automáticamente desde data source
    kms_key_arn = "" # Se inyectará desde data.aws_kms_key.msk.arn

    # Autenticación (IAM habilitado por defecto)
    client_authentication = {
      unauthenticated = false
      sasl = {
        iam   = true
        scram = false
      }
      tls = null
    }

    # Cifrado en tránsito (TLS obligatorio)
    encryption_in_transit = {
      client_broker = "TLS"
      in_cluster    = true
    }

    # Monitoreo mejorado
    enhanced_monitoring = "PER_BROKER"

    # Prometheus habilitado
    open_monitoring = {
      prometheus = {
        jmx_exporter = {
          enabled_in_broker = true
        }
        node_exporter = {
          enabled_in_broker = true
        }
      }
    }

    # Logging a CloudWatch (opcional)
    logging_info = {
      broker_logs = {
        cloudwatch_logs = {
          enabled   = true
          log_group = "" # Se inyectará desde data source
        }
        firehose = {
          enabled         = false
          delivery_stream = ""
        }
        s3 = {
          enabled = false
          bucket  = ""
          prefix  = ""
        }
      }
    }

    # Usar configuración MSK personalizada creada en este módulo
    configuration_key = "optimized"

    # Sin throughput provisionado (requiere kafka.m5.4xlarge o mayor)
    provisioned_throughput = {
      enabled           = false
      volume_throughput = 250
    }

    # Tags adicionales
    additional_tags = {
      "Team"        = "data-engineering"
      "Application" = "kafka-streaming"
    }
  }
}

# -----------------------------------------------------------------------------
# Configuración de Clusters MSK Serverless
# PC-IAC-026: Clusters serverless con auto-scaling (solo SASL/IAM)
# -----------------------------------------------------------------------------

msk_serverless_clusters = {
  "events" = {
    # Networking - Se llenarán automáticamente desde data sources
    subnet_ids         = [] # Se inyectará desde data.aws_subnets.private.ids
    security_group_ids = [] # Se inyectará desde data.aws_security_group.msk.id

    # Tags adicionales
    additional_tags = {
      "Team"        = "platform"
      "Application" = "event-streaming"
      "CostModel"   = "pay-per-use"
    }
  }
}

# -----------------------------------------------------------------------------
# Tags Comunes (PC-IAC-004)
# -----------------------------------------------------------------------------

common_tags = {
  Client      = "pragma"
  Project     = "streaming"
  Environment = "dev"
  Owner       = "cloudops-team"
  CostCenter  = "CC-001"
}
