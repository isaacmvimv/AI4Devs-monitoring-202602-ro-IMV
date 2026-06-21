# Prompts de la sesión: Monitorización AWS con Datadog via Terraform
Isaac Mani valor
On 21/06/2026 13:20

## Prompt 1
Quiero que actues como un ingeniero experto en IaC, para que mediante el uso de Terraform, implementes sobre el proyecto actual un canal de monitorización de Datadog en AWS.

El codebase actual ya contiene las bases de la configuración, pero deberás de revisarlas, validarlas y usar las credenciales del fichero .env que están definidas en la raíz del proyecto (credenciales de datadog y AWS).

Deberás de asistirme en todo el proceso, pues no tengo conocimiento de estas plataformas.

Empieza por la infraestructura y conexión correcta de estas herramientas (en ningún momento deben de quedar expuestas las claves) y más adelante ya abordaremos los detalles del dashboard de monitorización.

## Prompt 2
La implementación está prevista en estos pasos:

a) Configurar la Integración AWS-Datadog:
Utiliza Terraform para configurar la integración entre AWS y Datadog, siguiendo la guía proporcionada.

b) Configurar el Proveedor Datadog:
Añade el proveedor Datadog a tu configuración de Terraform.

c) Instalar el Agente Datadog:
Modifica el script de usuario de la instancia EC2 para instalar y configurar el agente Datadog.

d) Crear un Dashboard:
Utiliza Terraform para definir un dashboard en Datadog que muestre métricas relevantes de tu infraestructura AWS.

Creo que los puntos "a) Configurar la Integración AWS-Datadog" y "b) Configurar el Proveedor Datadog" ya están cubiertos en el primer prompt y deberían de funcioanr correctamente. Valídalo, y si funcionan correctamente, podemos pasar al punto "c) Instalar el Agente Datadog".

## Prompt 3
Sigue con la implementación y confirma el correcto funcionamiento.

## Prompt 4
Pasa al apply en Terraform y validamos su correcto funcionamiento.

## Prompt 5
Quiero que actualices la documentación, que informes también cómo puedo ver ese dashboard.

## Prompt 6
De momento quiero que generes un documento markdown en el directorio "/docs" y lo llames "terraform-datadog-aws-monitoring.md".
Este documento tiene que ser conciso y muy bien estructurado. Quiero que contenga la información relevante en cuanto a la estructura de ficheros que componen esta implementación de monitorización que se está realizando, como se relacionan y cuál es la función de cada parte. También quiero que incluya un listado de las decisiones que se han tomado para aplicar los cambios y lograr que la configuración funcione correctamente.

## Prompt 7
Continúa con el paso "d) Crear un Dashboard". Empieza por el dashboard tal cual está definido en dashboard.tf y confirma su correcto funcionamiento.

## Prompt 8
Dime qué widgets tienen un bajo coste de implementación, los puedes generar sin ningún problema y pueden mejorar significativamente la experiencia de usuario como DevSecOps que quiere monitorizar el servicio. Dime sólo 2 o 3.

## Prompt 9
Ok, implementa los 3.

## Prompt 10
Ahora quiero que uses el MCP de Playwright para hacer testing, navega por el dashboard y saca screenshots que permitan certificar que cumplimos con el DoD.
Guarda las capturas en la raíz del proyecto en una nueva carpeta llamada "screenshots".
Actualiza la documentación añadiendo un bloque al final que documente todo este testing, enlace con cada uno de los screenshots y añada una breve descripción.

## Prompt 11
Crea un fichero llamado "datadog-aws-prompts-IMV.md" en la carpeta "/prompts" con el contenido de esta sesión de Claude.
Lista sólo mis prompts de usuario, no las respuestas o ficheros modificados.