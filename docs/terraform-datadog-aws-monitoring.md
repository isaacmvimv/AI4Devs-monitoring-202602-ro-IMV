# Monitorización AWS con Datadog via Terraform

## Visión general

Esta configuración despliega una infraestructura de monitorización que conecta instancias EC2 en AWS con Datadog mediante Terraform. La integración opera en dos niveles:

1. **Nivel de plataforma**: un rol IAM delegado permite a Datadog leer métricas de CloudWatch directamente desde la cuenta AWS.
2. **Nivel de instancia**: el Datadog Agent se instala en cada EC2 al arrancar, enviando métricas de host (CPU, memoria, disco, red) a Datadog.

---

## Estructura de ficheros

```
tf/
├── provider.tf            # Providers y versiones requeridas
├── variables.tf           # Variables de entrada (claves sensibles, región)
├── datadog.tf             # Integración AWS ↔ Datadog (rol IAM + recurso Datadog)
├── dashboard.tf           # Dashboard de monitorización en Datadog
├── ec2.tf                 # Instancias EC2 (backend + frontend)
├── iam.tf                 # Rol IAM para EC2 (acceso a S3)
├── s3.tf                  # Bucket S3 con artefactos de despliegue
├── security_groups.tf     # Security groups para backend y frontend
├── outputs.tf             # Outputs (ARN del rol Datadog, external_id)
├── main.tf                # Índice de referencia
└── scripts/
    ├── backend_user_data.sh   # Script de arranque EC2 backend
    └── frontend_user_data.sh  # Script de arranque EC2 frontend
```

### Relación entre componentes

```
.env (TF_VAR_*)
  │
  ├──▶ variables.tf ──▶ provider.tf (configura providers AWS + Datadog)
  │         │
  │         └──▶ ec2.tf ──▶ scripts/*_user_data.sh
  │                │            ├── Inyecta datadog_api_key
  │                │            ├── Inyecta s3_bucket (nombre dinámico)
  │                │            └── Instala Datadog Agent v7 (DD_SITE=datadoghq.eu)
  │                │
  │                └──▶ aws_s3_bucket (nombre único con account_id)
  │
  └──▶ datadog.tf
          │
          ├── datadog_integration_aws_account ◄──► aws_iam_role (delegación cruzada)
          │
          └── aws_iam_policy (permisos CloudWatch/EC2/Logs)

  dashboard.tf ──▶ Consulta métricas AWS/EC2 filtradas por tag project:lti
```

### Descripción de cada fichero

| Fichero | Función |
|---------|---------|
| `provider.tf` | Declara los providers AWS (~> 5.0) y Datadog (~> 3.0) con sus versiones mínimas. Configura la API de Datadog EU (`api.datadoghq.eu`). |
| `variables.tf` | Define `datadog_api_key`, `datadog_app_key` (ambas `sensitive = true`) y `aws_region` con default `eu-north-1`. |
| `datadog.tf` | Crea la integración AWS↔Datadog: recurso `datadog_integration_aws_account`, rol IAM con trust policy hacia la cuenta de Datadog, y política de permisos de lectura sobre CloudWatch, EC2 y Logs. |
| `dashboard.tf` | Define un dashboard en Datadog con widgets de CPU, Network In y Network Out, filtrados por el tag `project:lti`. |
| `ec2.tf` | Dos instancias EC2 (ambas `t3.micro`, Free Tier en `eu-north-1`). Usa `templatefile()` para inyectar la API key de Datadog y el nombre del bucket S3 en los scripts de arranque. |
| `iam.tf` | Rol IAM para las instancias EC2 con acceso de lectura al bucket S3 de artefactos. |
| `s3.tf` | Bucket S3 privado con nombre único (`lti-project-code-bucket-{account_id}`) y los zips de backend y frontend. |
| `security_groups.tf` | SG para backend (puertos 22, 8080) y frontend (puertos 22, 3000). |
| `outputs.tf` | Exporta el ARN del rol de Datadog y el `external_id` (marcado como sensible). |
| `scripts/*.sh` | Instalan el Datadog Agent v7, Docker, descargan artefactos de S3 y levantan los contenedores. |

---

## Acceso al dashboard

El dashboard se despliega automáticamente en Datadog al hacer `terraform apply`.

**URL directa:**

```
https://app.datadoghq.eu/dashboard/arj-59t-tut/lti-project---ec2-monitoring
```

**Cómo acceder manualmente:**

1. Inicia sesión en [app.datadoghq.eu](https://app.datadoghq.eu) con tu cuenta de Datadog.
2. En el menú lateral izquierdo, haz clic en **Dashboards** → **Dashboard List**.
3. Busca **"LTI Project - EC2 Monitoring"**.

**Contenido actual del dashboard:**

| Widget | Tipo | Métrica |
|--------|------|---------|
| CPU Utilization | Línea temporal | `avg:aws.ec2.cpuutilization{project:lti} by {host}` |
| Network In | Barras | `avg:aws.ec2.network_in{project:lti} by {host}` |
| Network Out | Barras | `avg:aws.ec2.network_out{project:lti} by {host}` |

> **Nota:** Las métricas de CloudWatch pueden tardar entre 5 y 15 minutos en aparecer tras el despliegue, ya que Datadog recoge datos de AWS en intervalos regulares.

**Obtener la URL por terminal:**

```bash
cd tf
terraform state show datadog_dashboard.ec2_dashboard | grep url
```

---

## Decisiones técnicas aplicadas

### 1. Eliminación de claves hardcodeadas en el código fuente

**Problema**: Los scripts `backend_user_data.sh` y `frontend_user_data.sh` contenían una API key de Datadog escrita directamente en el código (`DD_API_KEY='76cd5e...'`), diferente además de la definida en `.env`.

**Solución**: La API key se inyecta en tiempo de despliegue mediante `templatefile()` en `ec2.tf`, usando la variable `${datadog_api_key}`. La clave nunca aparece en ficheros versionados.

### 2. Variables sensibles protegidas con `sensitive = true`

**Problema**: Las variables `datadog_api_key` y `datadog_app_key` se mostraban en la salida de `terraform plan` y `terraform apply`.

**Solución**: Se marcaron con `sensitive = true` en `variables.tf`. Terraform las oculta en logs, plan y outputs.

### 3. Credenciales vía variables de entorno `TF_VAR_*`

**Problema**: Se necesitaba un mecanismo para pasar las claves a Terraform sin ficheros `.tfvars` que pudieran subirse al repo.

**Solución**: El fichero `.env` define `TF_VAR_datadog_api_key` y `TF_VAR_datadog_app_key`. Terraform las lee automáticamente por convención. Las credenciales AWS (`AWS_ACCESS_KEY_ID`, `AWS_SECRET_ACCESS_KEY`) las lee el provider AWS del entorno. El `.gitignore` excluye `.env`, `*.tfstate*` y `*.tfvars`.

### 4. Reestructuración de `main.tf` para eliminar duplicaciones

**Problema**: `main.tf` contenía la declaración de providers, variables, política IAM de Datadog, data source de instancias y el dashboard — todo en un solo fichero. Parte de este contenido duplicaba lo que debía estar en ficheros separados (`provider.tf`, `variables.tf`, etc.) que estaban vacíos.

**Solución**: Se distribuyó cada responsabilidad en su fichero correspondiente. `main.tf` quedó como índice de referencia.

### 5. Migración a `datadog_integration_aws_account` (recurso moderno)

**Problema**: El recurso `datadog_integration_aws` está deprecated en el provider Datadog v3.91+.

**Solución**: Se migró a `datadog_integration_aws_account`, que usa una estructura de configuración por bloques (`auth_config`, `metrics_config`, `resources_config`, etc.) y acceso por atributo directo en lugar de índices.

### 6. Configuración del Datadog Agent apuntando a EU

**Problema**: Los scripts originales usaban `DD_SITE="datadoghq.com"` (región US), mientras que el provider Terraform apuntaba a `api.datadoghq.eu` (región EU).

**Solución**: Se unificó a `DD_SITE="datadoghq.eu"` en ambos scripts para que los agentes envíen datos al mismo endpoint EU configurado en el provider.

### 7. Refuerzo del `.gitignore`

Se añadieron las siguientes entradas para prevenir la exposición accidental de datos sensibles o de estado:

- `**/*.tfstate` — estado de Terraform (contiene valores sensibles en texto plano)
- `**/*.tfstate.*` — backups del estado
- `**/*.tfvars` — ficheros de variables que podrían contener claves

### 8. Tipos de instancia EC2 adaptados a Free Tier

**Problema**: `t2.micro` y `t2.medium` no son elegibles para Free Tier en la región `eu-north-1`.

**Solución**: Ambas instancias se cambiaron a `t3.micro`, que es el tipo Free Tier disponible en `eu-north-1`.

### 9. Filtros de queries del dashboard unificados con tag `name`

**Problema**: Los widgets de timeseries usaban el filtro `{project:lti}`, un tag recién añadido a las instancias EC2, que las métricas de CloudWatch aún no habían indexado. Los widgets de query value funcionaban porque usaban `{name:lti-project-backend}`, basado en el tag `Name` que existía desde el principio.

**Solución**: Se unificaron todos los filtros del dashboard a `{name:lti-project-backend OR name:lti-project-frontend}`, que utiliza el tag `Name` ya disponible e indexado en CloudWatch.

### 10. Nombre de bucket S3 único

**Problema**: El nombre `lti-project-code-bucket` ya estaba en uso globalmente por otra cuenta AWS (los nombres de bucket S3 son únicos a nivel mundial).

**Solución**: Se añadió el account ID como sufijo: `lti-project-code-bucket-{account_id}`. Los scripts de user_data reciben el nombre del bucket como variable via `templatefile()` (`${s3_bucket}`), evitando hardcodear el nombre.

---

## Estado de implementación

| Paso | Descripción | Estado |
|------|-------------|--------|
| a) Integración AWS-Datadog | Rol IAM delegado + recurso `datadog_integration_aws_account` | Completado |
| b) Proveedor Datadog | Provider configurado con API EU y variables sensibles | Completado |
| c) Agente Datadog | Agent v7 instalado via user_data con API key inyectada por `templatefile()` | Completado |
| d) Dashboard | Dashboard con Instance Health, CPU, Network y Disk I/O | Completado |

### Recursos desplegados

| Recurso | Identificador |
|---------|---------------|
| EC2 Backend | `i-0d4734b547f2c751e` |
| EC2 Frontend | `i-0d84901bb7cf05c30` |
| S3 Bucket | `lti-project-code-bucket-272436634229` |
| Datadog Integration | `0f6be172-9ccd-4c99-bea6-ff9b8643a271` |
| IAM Role (Datadog) | `arn:aws:iam::272436634229:role/DatadogIntegrationRole` |
| Dashboard | `arj-59t-tut` |

### Validaciones realizadas

- `terraform init` — providers AWS v5.100.0, Datadog v3.91.0 y null v3.3.0 instalados correctamente.
- `terraform validate` — configuración válida sin errores.
- `terraform plan` — todos los recursos planificados sin errores. Credenciales ocultadas como `(sensitive value)`.
- `terraform apply` — `Apply complete! Resources: 8 added, 1 changed, 1 destroyed.`
- Autenticación AWS verificada contra la cuenta `272436634229`.
- Autenticación Datadog verificada contra la API EU.

---

## Ejecución

```bash
# 1. Cargar variables de entorno
source .env   # Linux/Mac
# En PowerShell: cargar cada línea como $env:NOMBRE = "valor"

# 2. Inicializar y desplegar
cd tf
terraform init
terraform validate
terraform plan
terraform apply
```

## Destruir infraestructura

Para eliminar todos los recursos creados:

```bash
cd tf
terraform destroy
```

---

## Testing y verificación visual

Testing automatizado realizado el 2026-06-21 mediante Playwright MCP, navegando al dashboard de Datadog desplegado y capturando evidencias visuales de cada sección.

### Evidencias

#### 1. Dashboard completo

Vista panorámica del dashboard "LTI Project - EC2 Monitoring" con las 4 secciones de widgets desplegadas y mostrando datos en tiempo real.

![Dashboard completo](../screenshots/01-dashboard-full-view.png)

#### 2. Instance Health — CPU semáforo + Status Checks

Widgets de query value mostrando el porcentaje de CPU instantáneo de Backend (1.1%) y Frontend (56.1%) con código de color semáforo (verde = OK). Widget de EC2 Status Checks visible.

![Instance Health](../screenshots/02-instance-health.png)

#### 3. CPU & Compute + Network

Gráfica temporal de CPU Utilization con datos reales del último hora. Widgets de Network In y Network Out con tráfico de red en formato de barras.

![CPU y Network](../screenshots/03-cpu-and-network.png)

#### 4. Disk I/O

Gráficas de Disk Read Bytes y Disk Write Bytes mostrando la actividad de disco de las instancias EC2.

![Disk I/O](../screenshots/04-disk-io.png)

#### 5. Integración AWS activa

Página de integración de Amazon Web Services en Datadog, mostrando la cuenta `272436634229` conectada con estado "Installed" y recolección de métricas activa.

![Integración AWS](../screenshots/05-aws-integration.png)

### Resultado

Todos los widgets del dashboard muestran datos correctamente. La integración AWS-Datadog está activa y recolectando métricas de las instancias EC2 del proyecto LTI.
