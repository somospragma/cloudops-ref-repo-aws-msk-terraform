# =============================================================================
# LOCALS.TF - Valores Locales y Transformaciones
# =============================================================================
# PC-IAC-003: Nomenclatura Estándar (construcción centralizada)
# PC-IAC-004: Tags - Solo Name + additional_tags (transversales en provider)
# PC-IAC-009: Tipos de Datos, Conversiones y Lógica
# PC-IAC-012: Estructuras de Datos y Reutilización
# PC-IAC-025: El nombre viene ya construido desde el Root
# =============================================================================

locals {
  # ---------------------------------------------------------------------------
  # Configuraciones MSK Procesadas
  # PC-IAC-004: Solo Name + additional_tags (transversales en default_tags del provider)
  # PC-IAC-025: El nombre viene ya construido desde el Root
  # ---------------------------------------------------------------------------
  msk_configurations_processed = {
    for key, config in var.msk_configurations : key => {
      name              = config.name
      description       = config.description
      kafka_versions    = config.kafka_versions
      server_properties = config.server_properties

      # Tags: Solo Name + additional_tags
      tags = merge(
        { Name = config.name },
        config.additional_tags
      )
    }
  }

  # ---------------------------------------------------------------------------
  # Configuración de Clusters MSK Provisioned Procesada
  # PC-IAC-004: Solo Name + additional_tags (transversales en default_tags del provider)
  # PC-IAC-025: El nombre viene ya construido desde el Root
  # ---------------------------------------------------------------------------
  msk_clusters_processed = {
    for key, cluster in var.msk_clusters : key => {
      # Configuración básica
      name                   = cluster.name
      kafka_version          = cluster.kafka_version
      number_of_broker_nodes = cluster.number_of_broker_nodes
      instance_type          = cluster.instance_type
      ebs_volume_size        = cluster.ebs_volume_size

      # Networking
      subnet_ids         = cluster.subnet_ids
      security_group_ids = cluster.security_group_ids

      # Seguridad
      kms_key_arn = cluster.kms_key_arn

      # Autenticación
      client_authentication = cluster.client_authentication

      # Cifrado en tránsito
      encryption_in_transit = cluster.encryption_in_transit

      # Monitoreo
      enhanced_monitoring = cluster.enhanced_monitoring
      open_monitoring     = cluster.open_monitoring

      # Logging
      logging_info = cluster.logging_info

      # Configuración MSK - priorizar configuration_key sobre configuration_info
      configuration_key  = cluster.configuration_key
      configuration_info = cluster.configuration_info

      # Throughput provisionado
      provisioned_throughput = cluster.provisioned_throughput

      # Tags: Solo Name + additional_tags (PC-IAC-004)
      tags = merge(
        { Name = cluster.name },
        cluster.additional_tags
      )
    }
  }

  # ---------------------------------------------------------------------------
  # Configuración de Clusters MSK Serverless Procesada
  # PC-IAC-004: Solo Name + additional_tags (transversales en default_tags del provider)
  # PC-IAC-025: El nombre viene ya construido desde el Root
  # ---------------------------------------------------------------------------
  msk_serverless_clusters_processed = {
    for key, cluster in var.msk_serverless_clusters : key => {
      # Configuración básica
      name = cluster.name

      # Networking
      subnet_ids         = cluster.subnet_ids
      security_group_ids = cluster.security_group_ids

      # Tags: Solo Name + additional_tags (PC-IAC-004)
      tags = merge(
        { Name = cluster.name },
        cluster.additional_tags
      )
    }
  }
}
