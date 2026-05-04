# =============================================================================
# VERSIONS.TF - Requisitos de Versión de Terraform y Providers
# =============================================================================
# PC-IAC-005: Configuración y Alias de Providers
# PC-IAC-006: Versiones y Estabilidad
# =============================================================================

terraform {
  required_version = ">= 1.0.0"

  required_providers {
    aws = {
      source  = "hashicorp/aws"
      version = ">= 5.0.0"
      # PC-IAC-005: Alias consumidor obligatorio para módulos de referencia
      configuration_aliases = [aws.project]
    }
  }
}
