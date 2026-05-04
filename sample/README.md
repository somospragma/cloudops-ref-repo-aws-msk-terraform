# Ejemplo de Uso del Módulo MSK

Este directorio contiene un ejemplo funcional de cómo consumir el módulo de referencia MSK.

## Requisitos Previos

1. **Infraestructura existente:**
   - VPC con subnets privadas (mínimo 2 AZs)
   - Security Group para MSK
   - Llave KMS para cifrado

2. **Nomenclatura estándar:**
   - Los recursos deben seguir el patrón: `{client}-{project}-{environment}-{type}-{key}`

3. **Credenciales AWS:**
   - Configurar credenciales con permisos para crear clusters MSK

## Estructura del Ejemplo (PC-IAC-026)

```
sample/
├── README.md           # Este archivo
├── terraform.tfvars    # Configuración declarativa (sin IDs hardcodeados)
├── variables.tf        # Definición de tipos de variables
├── data.tf             # Data sources para obtener IDs dinámicos
├── locals.tf           # Transformaciones e inyección de IDs
├── main.tf             # Invocación del módulo padre
├── outputs.tf          # Outputs del ejemplo
└── providers.tf        # Configuración del provider
```

## Flujo de Datos (PC-IAC-026)

```
terraform.tfvars → variables.tf → data.tf → locals.tf → main.tf → ../
     (config)        (tipos)     (consulta)  (transform)  (invoca módulo)
```

## Ejecución

```bash
# Inicializar Terraform
terraform init

# Revisar el plan
terraform plan -var-file="terraform.tfvars"

# Aplicar cambios
terraform apply -var-file="terraform.tfvars"

# Destruir recursos (cuando sea necesario)
terraform destroy -var-file="terraform.tfvars"
```

## Outputs Disponibles

Después de aplicar, estarán disponibles:

- `cluster_arns`: ARNs de los clusters creados
- `bootstrap_brokers_tls`: Cadenas de conexión TLS
- `bootstrap_brokers_iam`: Cadenas de conexión IAM
- `zookeeper_connect_string`: Cadenas de conexión ZooKeeper

## Notas Importantes

1. **Cifrado obligatorio:** El módulo requiere una llave KMS para cifrado en reposo
2. **Alta disponibilidad:** Se requieren mínimo 2 subnets en diferentes AZs
3. **Autenticación:** Por defecto se habilita IAM authentication
4. **Monitoreo:** Se habilita Prometheus (JMX y Node Exporter) por defecto
