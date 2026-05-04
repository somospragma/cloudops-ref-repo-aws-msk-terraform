# Módulo de Referencia: Amazon MSK (Managed Streaming for Apache Kafka)

Módulo de Terraform para la creación y gestión de clusters Amazon MSK con cumplimiento de las reglas de gobernanza PC-IAC.

## Descripción

Este módulo permite desplegar clusters de Amazon Managed Streaming for Apache Kafka (MSK) con las siguientes características:

- **Clusters Provisioned**: Control total sobre instancias, almacenamiento y configuración
- **Clusters Serverless**: Auto-scaling automático, pago por uso
- **Configuraciones MSK**: Propiedades personalizadas de Kafka
- **Alta disponibilidad**: Soporte para múltiples AZs
- **Seguridad por defecto**: Cifrado en reposo (KMS) y en tránsito (TLS) obligatorio
- **Autenticación flexible**: Soporte para IAM, SCRAM y TLS (Provisioned) / Solo IAM (Serverless)
- **Monitoreo integrado**: Prometheus (JMX y Node Exporter) habilitado por defecto
- **Logging configurable**: CloudWatch, S3 y Kinesis Firehose
- **Múltiples clusters**: Soporte para crear varios clusters mediante `for_each`

## Uso

### Cluster Provisioned con Configuración Personalizada

```hcl
module "msk" {
  source = "git::https://github.com/org/cloudops-ref-repo-aws-msk-terraform.git?ref=v1.0.0"

  providers = {
    aws.project = aws.principal
  }

  # Variables de gobernanza
  client      = "pragma"
  project     = "streaming"
  environment = "dev"

  # Configuraciones MSK personalizadas
  msk_configurations = local.msk_configurations_transformed

  # Clusters provisioned
  msk_clusters = local.msk_clusters_transformed

  # Clusters serverless
  msk_serverless_clusters = local.msk_serverless_clusters_transformed
}
```

## Requisitos

| Nombre | Versión |
|--------|---------|
| terraform | >= 1.0.0 |
| aws | >= 5.0.0 |

## Providers

| Nombre | Versión |
|--------|---------|
| aws.project | >= 5.0.0 |

## Inputs

| Nombre | Descripción | Tipo | Requerido |
|--------|-------------|------|-----------|
| client | Nombre del cliente o unidad de negocio | `string` | Sí |
| project | Nombre del proyecto | `string` | Sí |
| environment | Ambiente de despliegue (dev, qa, pdn) | `string` | Sí |
| msk_configurations | Mapa de configuraciones MSK personalizadas | `map(object)` | No |
| msk_clusters | Mapa de configuración de clusters MSK provisioned | `map(object)` | No |
| msk_serverless_clusters | Mapa de configuración de clusters MSK serverless | `map(object)` | No |

### Estructura de `msk_configurations`

```hcl
msk_configurations = {
  "config-key" = {
    name              = string           # Nombre de la configuración
    description       = string           # Descripción (opcional)
    kafka_versions    = list(string)     # Versiones compatibles ["3.6.0", "3.7.x"]
    server_properties = string           # Propiedades Kafka (key=value)
    additional_tags   = map(string)      # Tags adicionales (opcional)
  }
}
```

### Estructura de `msk_clusters` (Provisioned)

```hcl
msk_clusters = {
  "cluster-key" = {
    name                   = string           # Nombre del cluster (construido en Root)
    kafka_version          = string           # Versión de Kafka (ej: "3.6.0")
    number_of_broker_nodes = number           # Número de brokers (múltiplo de AZs)
    instance_type          = string           # Tipo de instancia (ej: "kafka.m5.large")
    ebs_volume_size        = number           # Tamaño EBS en GiB (1-16384)
    subnet_ids             = list(string)     # IDs de subnets (mínimo 2)
    security_group_ids     = list(string)     # IDs de Security Groups
    kms_key_arn            = string           # ARN de llave KMS (obligatorio)
    
    client_authentication = {                 # Configuración de autenticación
      unauthenticated = bool                  # Default: false
      sasl = {
        iam   = bool                          # Default: true
        scram = bool                          # Default: false
      }
      tls = {
        certificate_authority_arns = list(string)
      }
    }
    
    encryption_in_transit = {                 # Cifrado en tránsito
      client_broker = string                  # "TLS", "TLS_PLAINTEXT", "PLAINTEXT"
      in_cluster    = bool                    # Default: true
    }
    
    enhanced_monitoring = string              # Nivel de monitoreo
    open_monitoring = { ... }                 # Configuración Prometheus
    logging_info = { ... }                    # Configuración de logging
    
    # Usar configuration_key para referenciar msk_configurations
    configuration_key = string                # Clave de msk_configurations (opcional)
    
    # O usar configuration_info para configuración externa
    configuration_info = {                    # Configuración MSK externa (opcional)
      arn      = string
      revision = number
    }
    
    additional_tags = map(string)             # Tags adicionales
  }
}
```

### Estructura de `msk_serverless_clusters`

```hcl
msk_serverless_clusters = {
  "serverless-key" = {
    name               = string           # Nombre del cluster (construido en Root)
    subnet_ids         = list(string)     # IDs de subnets (mínimo 2 en diferentes AZs)
    security_group_ids = list(string)     # IDs de Security Groups (máximo 5, opcional)
    additional_tags    = map(string)      # Tags adicionales (opcional)
  }
}
```

## Outputs

### Configuraciones MSK

| Nombre | Descripción |
|--------|-------------|
| configuration_arns | Mapa de ARNs de las configuraciones MSK |
| configuration_latest_revisions | Mapa de últimas revisiones |
| configurations_summary | Resumen de todas las configuraciones |

### Clusters Provisioned

| Nombre | Descripción |
|--------|-------------|
| cluster_arns | Mapa de ARNs de los clusters provisioned |
| cluster_names | Mapa de nombres de los clusters |
| cluster_uuids | Mapa de UUIDs (para políticas IAM) |
| bootstrap_brokers | Cadenas de conexión PLAINTEXT |
| bootstrap_brokers_tls | Cadenas de conexión TLS |
| bootstrap_brokers_sasl_iam | Cadenas de conexión SASL/IAM |
| bootstrap_brokers_sasl_scram | Cadenas de conexión SASL/SCRAM |
| zookeeper_connect_string | Cadenas de conexión ZooKeeper |
| zookeeper_connect_string_tls | Cadenas de conexión ZooKeeper TLS |
| clusters_summary | Resumen completo de clusters provisioned |

### Clusters Serverless

| Nombre | Descripción |
|--------|-------------|
| serverless_cluster_arns | Mapa de ARNs de los clusters serverless |
| serverless_cluster_names | Mapa de nombres de los clusters serverless |
| serverless_cluster_uuids | Mapa de UUIDs (para políticas IAM) |
| serverless_bootstrap_brokers_sasl_iam | Cadenas de conexión SASL/IAM |
| serverless_clusters_summary | Resumen de clusters serverless |

### Combinado

| Nombre | Descripción |
|--------|-------------|
| all_clusters_summary | Resumen combinado de todos los clusters |

## Ejemplo Completo

Ver el directorio `sample/` para un ejemplo funcional completo.

---

## Comparación: Provisioned vs Serverless

| Característica | Provisioned | Serverless |
|----------------|-------------|------------|
| **Escalado** | Manual (broker nodes) | Automático |
| **Pricing** | Por instancia/hora | Por throughput |
| **Autenticación** | IAM, SCRAM, TLS, Unauthenticated | Solo IAM |
| **KMS** | Customer-managed (obligatorio) | AWS-managed |
| **Configuración Kafka** | Personalizable | No soportado |
| **Monitoreo** | Enhanced + Prometheus | Básico |
| **Logging** | CloudWatch, S3, Firehose | Limitado |
| **ZooKeeper** | Incluido | No aplica |
| **Caso de uso** | Producción, control total | Dev/test, cargas variables |

---

## Cumplimiento de Reglas PC-IAC

| Regla | Descripción | Implementación |
|-------|-------------|----------------|
| **PC-IAC-001** | Estructura de Módulo | ✅ 10 archivos raíz + 8 archivos sample/ |
| **PC-IAC-002** | Variables | ✅ Variables con `type`, `description`, `validation` |
| **PC-IAC-003** | Nomenclatura | ✅ Patrón `{client}-{project}-{environment}-msk-{key}` |
| **PC-IAC-004** | Etiquetas | ✅ Tags base + `additional_tags` + `merge()` |
| **PC-IAC-005** | Providers | ✅ Alias `aws.project` + `provider = aws.project` explícito |
| **PC-IAC-006** | Versiones | ✅ `required_version >= 1.0.0`, provider `>= 5.0.0` |
| **PC-IAC-007** | Outputs | ✅ Outputs granulares (ARNs, IDs, bootstrap strings) |
| **PC-IAC-009** | Tipos de Datos | ✅ `map(object)` con `optional()` para valores por defecto |
| **PC-IAC-010** | For_Each | ✅ `for_each = local.msk_*_processed` |
| **PC-IAC-014** | Bloques Dinámicos | ✅ `dynamic` para sasl, tls, logging, configuration |
| **PC-IAC-020** | Hardenizado | ✅ KMS obligatorio, TLS por defecto, acceso público deshabilitado |
| **PC-IAC-023** | Responsabilidad Única | ✅ Solo recursos MSK, VPC/SG/KMS como inputs |
| **PC-IAC-025** | Naming en Payload | ✅ Nombre construido en Root, recibido en `name` |
| **PC-IAC-026** | Patrón sample/ | ✅ tfvars → data.tf → locals.tf → main.tf |

---

## Decisiones de Diseño

### 1. Cifrado Obligatorio (PC-IAC-020)

El módulo **requiere** una llave KMS para cifrado en reposo en clusters provisioned. Esta decisión se basa en:
- AWS Security Hub control MSK.1: "MSK clusters should be encrypted in transit"
- AWS Well-Architected Framework - Security Pillar
- Cumplimiento con estándares de seguridad corporativos

```hcl
# Validación obligatoria en variables.tf
validation {
  condition     = length(v.kms_key_arn) > 0
  error_message = "El ARN de la llave KMS es obligatorio para cifrado en reposo."
}
```

### 2. Autenticación IAM por Defecto

Se habilita IAM authentication por defecto porque:
- No requiere gestión de credenciales adicionales
- Se integra con políticas IAM existentes
- Soporta rotación automática de credenciales

### 3. Monitoreo Prometheus Habilitado

JMX Exporter y Node Exporter están habilitados por defecto para:
- Visibilidad inmediata de métricas del cluster
- Integración con sistemas de monitoreo existentes
- Detección temprana de problemas de rendimiento

### 4. Acceso Público Deshabilitado

El acceso público está deshabilitado por defecto (PC-IAC-020):
- AWS Security Hub control MSK.4: "MSK clusters should have public access disabled"
- Principio de mínimo privilegio
- Los clientes deben conectarse desde la misma VPC o mediante VPC peering

### 5. Estructura de Variables con `map(object)`

Se utiliza `map(object)` en lugar de `list(object)` para:
- Estabilidad del estado de Terraform (PC-IAC-010)
- Identificadores lógicos en lugar de índices numéricos
- Prevención de destrucción accidental al reordenar elementos

### 6. Configuraciones MSK Integradas

El módulo permite crear configuraciones MSK y referenciarlas desde clusters usando `configuration_key`:
- Evita dependencias circulares
- Simplifica la gestión de configuraciones compartidas
- Permite versionado automático de configuraciones

---

## Recursos Creados

Este módulo crea los siguientes recursos AWS:

| Recurso | Descripción |
|---------|-------------|
| `aws_msk_configuration` | Configuraciones personalizadas de Kafka |
| `aws_msk_cluster` | Clusters MSK provisioned |
| `aws_msk_serverless_cluster` | Clusters MSK serverless |

**Recursos NO creados** (deben existir previamente - PC-IAC-023):
- VPC y Subnets
- Security Groups
- KMS Keys
- CloudWatch Log Groups (si se habilita logging)
- S3 Buckets (si se habilita logging a S3)
- Kinesis Firehose (si se habilita logging a Firehose)

---

## Consideraciones de Seguridad

1. **Cifrado en reposo**: Obligatorio con KMS para provisioned (customer-managed key recomendado)
2. **Cifrado en tránsito**: TLS habilitado por defecto entre clientes y brokers
3. **Autenticación**: IAM habilitado por defecto, SCRAM disponible en provisioned
4. **Acceso de red**: Solo desde la VPC, acceso público deshabilitado
5. **Monitoreo**: Enhanced monitoring y Prometheus habilitados en provisioned

---

## Limitaciones Conocidas

1. **Tiempo de creación**: Los clusters MSK pueden tardar hasta 30-60 minutos en crearse
2. **Actualizaciones**: Algunas actualizaciones requieren recreación del cluster
3. **Versiones de Kafka**: Verificar versiones soportadas en la documentación de AWS
4. **Throughput provisionado**: Solo disponible para instancias kafka.m5.4xlarge o mayores
5. **Serverless**: Solo soporta autenticación IAM, no permite configuraciones personalizadas
6. **Regiones Serverless**: Disponible solo en regiones específicas

---

## Referencias

- [Amazon MSK Developer Guide](https://docs.aws.amazon.com/msk/latest/developerguide/what-is-msk.html)
- [MSK Serverless](https://docs.aws.amazon.com/msk/latest/developerguide/serverless.html)
- [Terraform AWS MSK Cluster](https://registry.terraform.io/providers/hashicorp/aws/latest/docs/resources/msk_cluster)
- [Terraform AWS MSK Configuration](https://registry.terraform.io/providers/hashicorp/aws/latest/docs/resources/msk_configuration)
- [Terraform AWS MSK Serverless Cluster](https://registry.terraform.io/providers/hashicorp/aws/latest/docs/resources/msk_serverless_cluster)
- [AWS Security Hub MSK Controls](https://docs.aws.amazon.com/securityhub/latest/userguide/msk-controls.html)
- [AWS Well-Architected Framework](https://aws.amazon.com/architecture/well-architected/)
