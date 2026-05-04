# =============================================================================
# VARIABLES.TF - Variables de Entrada del Módulo
# =============================================================================
# PC-IAC-002: Variables Obligatorias y Buenas Prácticas
# PC-IAC-009: Tipos de Datos y Conversiones
# PC-IAC-016: Manejo de Secretos y Datos Sensibles
# PC-IAC-023: Roles/SG/VPC deben ser variables de entrada
# =============================================================================

# -----------------------------------------------------------------------------
# Variables de Gobernanza (Obligatorias - PC-IAC-002)
# -----------------------------------------------------------------------------

variable "client" {
  description = "Nombre del cliente o unidad de negocio. Usado para nomenclatura y tagging."
  type        = string

  validation {
    condition     = length(var.client) > 0 && length(var.client) <= 10
    error_message = "El cliente debe tener entre 1 y 10 caracteres."
  }
}

variable "project" {
  description = "Nombre del proyecto. Usado para nomenclatura y tagging."
  type        = string

  validation {
    condition     = length(var.project) > 0 && length(var.project) <= 15
    error_message = "El proyecto debe tener entre 1 y 15 caracteres."
  }
}

variable "environment" {
  description = "Ambiente de despliegue (dev, qa, pdn)."
  type        = string

  validation {
    condition     = contains(["dev", "qa", "pdn", "stg", "uat"], var.environment)
    error_message = "El ambiente debe ser uno de: dev, qa, pdn, stg, uat."
  }
}

# -----------------------------------------------------------------------------
# Variable de Configuraciones MSK (PC-IAC-009: map(object))
# -----------------------------------------------------------------------------

variable "msk_configurations" {
  description = <<-EOT
    Mapa de configuraciones MSK personalizadas. Cada clave representa una configuración única.
    
    Atributos:
    - name: Nombre de la configuración (se construye con nomenclatura estándar en el Root)
    - description: Descripción de la configuración
    - kafka_versions: Lista de versiones de Kafka compatibles (ej: ["3.6.0", "3.7.x"])
    - server_properties: Propiedades del servidor Kafka en formato key=value
    - additional_tags: Tags adicionales específicos de la configuración
  EOT

  type = map(object({
    name              = string
    description       = optional(string, "")
    kafka_versions    = list(string)
    server_properties = string
    additional_tags   = optional(map(string), {})
  }))

  default = {}

  validation {
    condition = alltrue([
      for k, v in var.msk_configurations : length(v.name) > 0
    ])
    error_message = "Todas las configuraciones deben tener un nombre definido."
  }

  validation {
    condition = alltrue([
      for k, v in var.msk_configurations : length(v.kafka_versions) > 0
    ])
    error_message = "Todas las configuraciones deben especificar al menos una versión de Kafka."
  }

  validation {
    condition = alltrue([
      for k, v in var.msk_configurations : length(v.server_properties) > 0
    ])
    error_message = "Todas las configuraciones deben tener server_properties definidas."
  }
}

# -----------------------------------------------------------------------------
# Variable Principal de Configuración MSK Provisioned (PC-IAC-009: map(object))
# -----------------------------------------------------------------------------

variable "msk_clusters" {
  description = <<-EOT
    Mapa de configuración de clusters MSK Provisioned. Cada clave representa un cluster único.
    
    Atributos:
    - name: Nombre del cluster (se construye con nomenclatura estándar en el Root)
    - kafka_version: Versión de Apache Kafka (ej: "3.6.0", "3.7.x")
    - number_of_broker_nodes: Número total de brokers (múltiplo de AZs)
    - instance_type: Tipo de instancia del broker (ej: "kafka.m5.large")
    - ebs_volume_size: Tamaño del volumen EBS en GiB (1-16384)
    - subnet_ids: Lista de IDs de subnets (una por AZ)
    - security_group_ids: Lista de IDs de Security Groups
    - kms_key_arn: ARN de la llave KMS para cifrado en reposo
    - client_authentication: Configuración de autenticación de clientes
    - encryption_in_transit: Configuración de cifrado en tránsito
    - enhanced_monitoring: Nivel de monitoreo (DEFAULT, PER_BROKER, PER_TOPIC_PER_BROKER, PER_TOPIC_PER_PARTITION)
    - open_monitoring: Configuración de Prometheus
    - logging_info: Configuración de logging
    - configuration_key: Clave de msk_configurations para usar (opcional, alternativa a configuration_info)
    - configuration_info: Configuración MSK externa (opcional, ARN y revision)
    - additional_tags: Tags adicionales específicos del cluster
  EOT

  type = map(object({
    # Configuración básica del cluster
    name                   = string
    kafka_version          = string
    number_of_broker_nodes = number
    instance_type          = string
    ebs_volume_size        = number

    # Networking (PC-IAC-023: recibidos como entrada)
    subnet_ids         = list(string)
    security_group_ids = list(string)

    # Seguridad y Cifrado (PC-IAC-020: Hardenizado obligatorio)
    kms_key_arn = string

    # Autenticación de clientes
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

    # Cifrado en tránsito (PC-IAC-020: TLS obligatorio)
    encryption_in_transit = optional(object({
      client_broker = optional(string, "TLS")
      in_cluster    = optional(bool, true)
      }), {
      client_broker = "TLS"
      in_cluster    = true
    })

    # Monitoreo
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
      }), {
      prometheus = {
        jmx_exporter  = { enabled_in_broker = true }
        node_exporter = { enabled_in_broker = true }
      }
    })

    # Logging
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
        }), {
        cloudwatch_logs = { enabled = false, log_group = "" }
        firehose        = { enabled = false, delivery_stream = "" }
        s3              = { enabled = false, bucket = "", prefix = "" }
      })
    }), null)

    # Configuración MSK - usar configuration_key para referenciar msk_configurations
    configuration_key = optional(string, null)

    # Configuración MSK externa (opcional, alternativa a configuration_key)
    configuration_info = optional(object({
      arn      = string
      revision = number
    }), null)

    # Throughput provisionado (opcional, para instancias kafka.m5.4xlarge o mayores)
    provisioned_throughput = optional(object({
      enabled           = optional(bool, false)
      volume_throughput = optional(number, 250)
    }), { enabled = false, volume_throughput = 250 })

    # Tags adicionales (PC-IAC-004)
    additional_tags = optional(map(string), {})
  }))

  default = {}

  validation {
    condition = alltrue([
      for k, v in var.msk_clusters : length(v.name) > 0
    ])
    error_message = "Todos los clusters deben tener un nombre definido."
  }

  validation {
    condition = alltrue([
      for k, v in var.msk_clusters : v.number_of_broker_nodes >= 1
    ])
    error_message = "El número de broker nodes debe ser al menos 1."
  }

  validation {
    condition = alltrue([
      for k, v in var.msk_clusters : length(v.subnet_ids) >= 2
    ])
    error_message = "Se requieren al menos 2 subnets para alta disponibilidad."
  }

  validation {
    condition = alltrue([
      for k, v in var.msk_clusters : length(v.security_group_ids) >= 1
    ])
    error_message = "Se requiere al menos un Security Group."
  }

  validation {
    condition = alltrue([
      for k, v in var.msk_clusters : length(v.kms_key_arn) > 0
    ])
    error_message = "El ARN de la llave KMS es obligatorio para cifrado en reposo (PC-IAC-020)."
  }

  validation {
    condition = alltrue([
      for k, v in var.msk_clusters : contains(["DEFAULT", "PER_BROKER", "PER_TOPIC_PER_BROKER", "PER_TOPIC_PER_PARTITION"], v.enhanced_monitoring)
    ])
    error_message = "El nivel de monitoreo debe ser: DEFAULT, PER_BROKER, PER_TOPIC_PER_BROKER o PER_TOPIC_PER_PARTITION."
  }

  validation {
    condition = alltrue([
      for k, v in var.msk_clusters : contains(["TLS", "TLS_PLAINTEXT", "PLAINTEXT"], v.encryption_in_transit.client_broker)
    ])
    error_message = "El cifrado en tránsito debe ser: TLS, TLS_PLAINTEXT o PLAINTEXT."
  }
}

# -----------------------------------------------------------------------------
# Variable de Configuración MSK Serverless (PC-IAC-009: map(object))
# -----------------------------------------------------------------------------

variable "msk_serverless_clusters" {
  description = <<-EOT
    Mapa de configuración de clusters MSK Serverless. Cada clave representa un cluster único.
    
    Nota: MSK Serverless solo soporta autenticación SASL/IAM (obligatorio).
    No soporta configuraciones personalizadas, KMS custom, ni monitoreo avanzado.
    
    Atributos:
    - name: Nombre del cluster (se construye con nomenclatura estándar en el Root)
    - subnet_ids: Lista de IDs de subnets (mínimo 2 en diferentes AZs)
    - security_group_ids: Lista de IDs de Security Groups (mínimo 1, máximo 5)
    - additional_tags: Tags adicionales específicos del cluster
  EOT

  type = map(object({
    # Configuración básica del cluster
    name = string

    # Networking (PC-IAC-023: recibidos como entrada)
    subnet_ids         = list(string)
    security_group_ids = list(string)

    # Tags adicionales (PC-IAC-004)
    additional_tags = optional(map(string), {})
  }))

  default = {}

  validation {
    condition = alltrue([
      for k, v in var.msk_serverless_clusters : length(v.name) > 0
    ])
    error_message = "Todos los clusters serverless deben tener un nombre definido."
  }

  validation {
    condition = alltrue([
      for k, v in var.msk_serverless_clusters : length(v.subnet_ids) >= 2
    ])
    error_message = "Se requieren al menos 2 subnets en diferentes AZs para clusters serverless."
  }

  validation {
    condition = alltrue([
      for k, v in var.msk_serverless_clusters : length(v.security_group_ids) >= 1
    ])
    error_message = "Se requiere al menos un Security Group para clusters serverless."
  }

  validation {
    condition = alltrue([
      for k, v in var.msk_serverless_clusters : length(v.security_group_ids) <= 5
    ])
    error_message = "MSK Serverless soporta máximo 5 Security Groups."
  }
}
