# Monitorización AWS con Datadog — Isaac Mani Valor

Implementación de un canal de monitorización de infraestructura AWS mediante Datadog, gestionado íntegramente con Terraform (IaC).

## Qué se ha implementado

- **Integración AWS ↔ Datadog** con rol IAM delegado para lectura de métricas CloudWatch.
- **Datadog Agent v7** instalado automáticamente en las instancias EC2 al arrancar.
- **Dashboard de monitorización** con widgets de Instance Health (CPU semáforo), CPU Utilization, Network In/Out y Disk I/O.
- **Gestión segura de credenciales** — todas las claves inyectadas via variables de entorno, marcadas como `sensitive`, sin exposición en código ni logs.

## Documentación

| Recurso | Descripción |
|---------|-------------|
| [Documentación técnica](docs/terraform-datadog-aws-monitoring.md) | Estructura de ficheros, relación entre componentes, decisiones técnicas, estado de implementación y evidencias de testing. |
| [Prompts de la sesión](prompts/datadog-aws-prompts-IMV.md) | Resumen de prompts lanzados para la implementación asistida con IA (Claude Code). |
| [Screenshots de verificación](screenshort/) | Capturas del dashboard y la integración AWS para certificar el cumplimiento del DoD. |
