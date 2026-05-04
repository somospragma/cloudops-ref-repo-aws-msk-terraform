# =============================================================================
# VARIABLES.TF - Variables del Ejemplo
# =============================================================================
# PC-IAC-002: Definición de tipos explícitos
# PC-IAC-026: Variables de entrada del ejemplo
# =============================================================================

# -----------------------------------------------------------------------------
# Variables de Gobernanza
# -----------------------------------------------------------------------------

variable "client" {
  description = "Nombre del cliente o unidad de negocio."
  type        = string
}

variable "project" {
  description = "Nombre del proyecto."
  type        = string
}

variable "environment" {
  description = "Ambiente de despliegue (dev, qa, pdn)."
  type        = string
}

variable "region" {
  description = "Región AWS para el despliegue."
  type        = string
  default     = "us-east-1"
}

# -----------------------------------------------------------------------------
# Configuraciones MSK Personalizadas
# -----------------------------------------------------------------------------

variable "msk_configurations" {
  description = "Mapa de configuraciones MSK personalizadas."
  type = map(object({
    description       = optional(string, "")
    kafka_versions    = list(string)
    server_properties = string
    additional_tags   = optional(map(string), {})
  }))
  default = {}
}

# -----------------------------------------------------------------------------
# Configuración de Clusters MSK Provisioned
# -----------------------------------------------------------------------------

variable "msk_clusters" {
  description = "Mapa de configuración de clusters MSK provisioned."
  type = map(object({
    kafka_version          = string
    number_of_broker_nodes = number
    instance_type          = string
    ebs_volume_size        = number
    subnet_ids             = list(string)
    security_group_ids     = list(string)
    kms_key_arn            = string

    client_authentication = optional(object({
      unauthenticated = optional(bool, false)
      sasl = optional(object({
        iam   = optional(bool, true)
        scram = optional(bool, false)
      }), { iam = true, scram = false })
      tls = optional(object({
        certificate_authority_arns = optional(list(string), [])
      }), null)
      }), {
      unauthenticated = false
      sasl            = { iam = true, scram = false }
      tls             = null
    })

    encryption_in_transit = optional(object({
      client_broker = optional(string, "TLS")
      in_cluster    = optional(bool, true)
      }), {
      client_broker = "TLS"
      in_cluster    = true
    })

    enhanced_monitoring = optional(string, "PER_BROKER")

    open_monitoring = optional(object({
      prometheus = optional(object({
        jmx_exporter = optional(object({
          enabled_in_broker = optional(bool, true)
        }), { enabled_in_broker = true })
        node_exporter = optional(object({
          enabled_in_broker = optional(bool, true)
        }), { enabled_in_broker = true })
        }), {
        jmx_exporter  = { enabled_in_broker = true }
        node_exporter = { enabled_in_broker = true }
      })
    }), null)

    logging_info = optional(object({
      broker_logs = optional(object({
        cloudwatch_logs = optional(object({
          enabled   = optional(bool, false)
          log_group = optional(string, "")
        }), { enabled = false, log_group = "" })
        firehose = optional(object({
          enabled         = optional(bool, false)
          delivery_stream = optional(string, "")
        }), { enabled = false, delivery_stream = "" })
        s3 = optional(object({
          enabled = optional(bool, false)
          bucket  = optional(string, "")
          prefix  = optional(string, "")
        }), { enabled = false, bucket = "", prefix = "" })
      }), null)
    }), null)

    # Usar configuration_key para referenciar msk_configurations
    configuration_key = optional(string, null)

    # O usar configuration_info para configuración externa
    configuration_info = optional(object({
      arn      = string
      revision = number
    }), null)

    provisioned_throughput = optional(object({
      enabled           = optional(bool, false)
      volume_throughput = optional(number, 250)
    }), { enabled = false, volume_throughput = 250 })

    additional_tags = optional(map(string), {})
  }))
  default = {}
}

# -----------------------------------------------------------------------------
# Configuración de Clusters MSK Serverless
# -----------------------------------------------------------------------------

variable "msk_serverless_clusters" {
  description = "Mapa de configuración de clusters MSK serverless."
  type = map(object({
    subnet_ids         = list(string)
    security_group_ids = list(string)
    additional_tags    = optional(map(string), {})
  }))
  default = {}
}

# -----------------------------------------------------------------------------
# Tags Comunes
# -----------------------------------------------------------------------------

variable "common_tags" {
  description = "Tags comunes para todos los recursos."
  type        = map(string)
  default     = {}
}
