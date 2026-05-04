# =============================================================================
# PROVIDERS.TF - Configuración de Providers
# =============================================================================
# PC-IAC-005: El provider se inyecta desde el Root mediante el alias aws.project
# PC-IAC-011: Los módulos de referencia NO declaran providers, solo los consumen
# =============================================================================

# Este archivo existe para cumplir con PC-IAC-001 (estructura obligatoria).
# El provider AWS se inyecta desde el Módulo Raíz (IaC Root) mediante:
#
#   module "msk" {
#     source = "..."
#     providers = {
#       aws.project = aws.principal
#     }
#   }
#
# Todos los recursos en este módulo referencian explícitamente: provider = aws.project
