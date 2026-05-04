# Changelog

Todos los cambios notables en este módulo serán documentados en este archivo.

El formato está basado en [Keep a Changelog](https://keepachangelog.com/es-ES/1.0.0/),
y este proyecto adhiere a [Semantic Versioning](https://semver.org/spec/v2.0.0.html).

## [Unreleased]

## [1.0.0] - 2026-05-04

### Added
- Implementación inicial del módulo MSK (Amazon Managed Streaming for Apache Kafka)
- Soporte para múltiples clusters MSK mediante `for_each`
- Cifrado en reposo con KMS (obligatorio)
- Cifrado en tránsito TLS (obligatorio)
- Autenticación IAM y SCRAM configurable
- Monitoreo mejorado con Prometheus (JMX y Node Exporter)
- Logging configurable a CloudWatch, S3 y Firehose
- Configuración de MSK Configuration personalizada
- Cumplimiento con las 26 reglas PC-IAC de gobernanza
