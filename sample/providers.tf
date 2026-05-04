# =============================================================================
# PROVIDERS.TF - Configuración de Providers del Ejemplo
# =============================================================================
# PC-IAC-004: Tags transversales mediante default_tags
# PC-IAC-005: Alias principal para inyección a módulos
# =============================================================================

# -----------------------------------------------------------------------------
# Provider AWS Principal
# -----------------------------------------------------------------------------

provider "aws" {
  alias  = "principal"
  region = var.region

  # PC-IAC-004: Tags transversales aplicados a todos los recursos
  default_tags {
    tags = var.common_tags
  }
}
