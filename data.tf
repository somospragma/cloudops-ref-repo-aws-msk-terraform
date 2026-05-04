# =============================================================================
# DATA.TF - Data Sources del Módulo
# =============================================================================
# PC-IAC-011: Los Data Sources deben declararse en el Módulo Raíz (IaC Root)
# PC-IAC-023: El módulo de referencia NO debe buscar recursos externos
# =============================================================================

# Este archivo existe para cumplir con PC-IAC-001 (estructura obligatoria).
#
# IMPORTANTE (PC-IAC-011):
# Los Data Sources para obtener VPC, Subnets, Security Groups, KMS Keys, etc.
# deben declararse en el Módulo Raíz (IaC Root) y pasarse como variables
# de entrada a este módulo.
#
# Ejemplo en el Root:
#   data "aws_vpc" "selected" { ... }
#   data "aws_subnets" "private" { ... }
#   data "aws_kms_key" "msk" { ... }
#
#   module "msk" {
#     source = "..."
#     msk_clusters = local.msk_clusters_transformed  # Con IDs inyectados
#   }
