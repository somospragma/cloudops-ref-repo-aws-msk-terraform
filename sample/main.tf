# =============================================================================
# MAIN.TF - Invocación del Módulo Padre
# =============================================================================
# PC-IAC-013: Estructura de llamada a módulos (ordering)
# PC-IAC-021: Consumir local.* (nunca var.* directo para config compleja)
# PC-IAC-026: Solo invocar módulo con local.* transformado
# =============================================================================

# -----------------------------------------------------------------------------
# Invocación del Módulo MSK
# -----------------------------------------------------------------------------

module "msk" {
  # A. Fuente del Módulo (PC-IAC-015)
  source = "../"

  # B. Providers (PC-IAC-005)
  providers = {
    aws.project = aws.principal
  }

  # C. Variables de Gobernanza (PC-IAC-003)
  client      = var.client
  project     = var.project
  environment = var.environment

  # D. Configuraciones MSK (PC-IAC-026)
  # ✅ Consumir local transformado (NUNCA var.msk_configurations directo)
  msk_configurations = local.msk_configurations_transformed

  # E. Clusters Provisioned (PC-IAC-026)
  # ✅ Consumir local transformado (NUNCA var.msk_clusters directo)
  msk_clusters = local.msk_clusters_transformed

  # F. Clusters Serverless (PC-IAC-026)
  # ✅ Consumir local transformado (NUNCA var.msk_serverless_clusters directo)
  msk_serverless_clusters = local.msk_serverless_clusters_transformed
}
