# =============================================================================
# DATA.TF - Data Sources del Ejemplo
# =============================================================================
# PC-IAC-011: Data Sources para obtener IDs dinámicos
# PC-IAC-017: Comunicación entre dominios mediante Data Sources
# PC-IAC-026: Consulta de recursos existentes para el ejemplo
# =============================================================================

# -----------------------------------------------------------------------------
# VPC - Obtener por nomenclatura estándar
# -----------------------------------------------------------------------------

data "aws_vpc" "selected" {
  provider = aws.principal

  filter {
    name   = "tag:Name"
    values = ["${var.client}-${var.project}-${var.environment}-vpc"]
  }
}

# -----------------------------------------------------------------------------
# Subnets Privadas - Obtener por VPC y tipo
# -----------------------------------------------------------------------------

data "aws_subnets" "private" {
  provider = aws.principal

  filter {
    name   = "vpc-id"
    values = [data.aws_vpc.selected.id]
  }

  filter {
    name   = "tag:Type"
    values = ["private"]
  }
}

# -----------------------------------------------------------------------------
# Security Group para MSK - Obtener por nomenclatura estándar
# -----------------------------------------------------------------------------

data "aws_security_group" "msk" {
  provider = aws.principal

  filter {
    name   = "tag:Name"
    values = ["${var.client}-${var.project}-${var.environment}-sg-msk"]
  }

  filter {
    name   = "vpc-id"
    values = [data.aws_vpc.selected.id]
  }
}

# -----------------------------------------------------------------------------
# KMS Key para MSK - Obtener por alias
# -----------------------------------------------------------------------------

data "aws_kms_key" "msk" {
  provider = aws.principal

  key_id = "alias/${var.client}-${var.project}-${var.environment}-kms-msk"
}

# -----------------------------------------------------------------------------
# CloudWatch Log Group para MSK (opcional)
# -----------------------------------------------------------------------------

data "aws_cloudwatch_log_group" "msk" {
  provider = aws.principal

  name = "/aws/msk/${var.client}-${var.project}-${var.environment}"
}

# -----------------------------------------------------------------------------
# Caller Identity (para información de cuenta)
# -----------------------------------------------------------------------------

data "aws_caller_identity" "current" {
  provider = aws.principal
}

# -----------------------------------------------------------------------------
# Región actual
# -----------------------------------------------------------------------------

data "aws_region" "current" {
  provider = aws.principal
}
