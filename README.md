# Implementación de Agentforce Asíncrono con Apex y Flow para EmpresaXYZ

El objetivo es crear una solución funcional en tu proyecto que demuestre el patrón asíncrono (Opción 1) para conectar Salesforce con la IA externa de EmpresaXYZ. Dado que los componentes nativos a veces requieren tiempos de espera, la mejor forma de integrarlo en un Flow de Agentforce/Bot es mediante Apex.

> [!IMPORTANT]
> **Patrón de Comunicación: Callbacks (Webhooks)**
> Este diseño implementa el patrón de Callbacks de manera explícita. Evitamos por completo el *polling*. Salesforce enviará la petición asíncrona hacia Azure AI/EmpresaXYZ y se liberará, quedando a la espera de que la IA responda proactivamente en el futuro invocando nuestro Webhook.

## Arquitectura Propuesta

1. **Flujo de Salida (Salesforce -> EmpresaXYZ):** 
   Un Flow (ej. Bot Flow) invoca una acción de Apex (`@InvocableMethod`). Esta clase de Apex delegará el trabajo a un proceso asíncrono (`@future(callout=true)`) para hacer la petición HTTP POST hacia la IA de EmpresaXYZ. De esta forma, el Flow no se queda bloqueado esperando.
2. **Flujo de Entrada / Callback (EmpresaXYZ -> Salesforce):**
   Crearemos un servicio REST en Apex (`@RestResource`) que actuará como tu Webhook. Cuando tu IA termine de procesar, hará un POST a este servicio pasándole la respuesta y el ID de la sesión. El servicio inyectará el mensaje de vuelta en la conversación.

## Tareas a Implementar (Proposed Changes)

Vamos a crear las clases principales y sus respectivas clases de prueba (Test Classes) en el directorio `force-app/main/default/classes/`:

### 1. Componentes Principales
#### [NEW] [EmpresaXYZOutboundService.cls](file:///Users/humbertoalvarez/Downloads/practica-agentforce/sfdc_project/force-app/main/default/classes/EmpresaXYZOutboundService.cls)
Una clase con un `@InvocableMethod` que recibirá parámetros desde el Flow (como el `MessagingSessionId` y el texto del usuario). Incluirá un método `@future(callout=true)` para disparar la petición HTTP hacia el endpoint de la IA.

#### [NEW] [EmpresaXYZCallbackWebhook.cls](file:///Users/humbertoalvarez/Downloads/practica-agentforce/sfdc_project/force-app/main/default/classes/EmpresaXYZCallbackWebhook.cls)
Una clase expuesta como `@RestResource(urlMapping='/empresaXYZCallback/*')`. Tendrá un método `@HttpPost` para recibir la respuesta final de la IA y procesarla dentro de Salesforce.

### 2. Clases de Prueba Automatizadas
#### [NEW] [EmpresaXYZOutboundServiceTest.cls](file:///Users/humbertoalvarez/Downloads/practica-agentforce/sfdc_project/force-app/main/default/classes/EmpresaXYZOutboundServiceTest.cls)
Verificará que el método invocable y el callout `@future` funcionen correctamente simulando un `HttpCalloutMock`.

#### [NEW] [EmpresaXYZCallbackWebhookTest.cls](file:///Users/humbertoalvarez/Downloads/practica-agentforce/sfdc_project/force-app/main/default/classes/EmpresaXYZCallbackWebhookTest.cls)
Validará la recepción de payloads simulando el contexto de la petición entrante mediante `RestContext.request`.

## Verification Plan

### Automated Tests
- Ejecutaremos las pruebas localmente y luego en la sandbox para validar más del 75% de cobertura de código requerida por Salesforce.
- Comando a ejecutar: `sf apex run test -n EmpresaXYZOutboundServiceTest,EmpresaXYZCallbackWebhookTest -c -r human`

### Manual Verification
1. **Prueba Inbound (Webhook):** Simularemos a EmpresaXYZ (Azure AI) enviando un payload POST a la URL expuesta de la sandbox usando una herramienta como cURL o Postman para verificar que Salesforce lo procesa.
2. **Prueba Outbound (Flow):** Te guiaré para crear/modificar el Agentforce Flow para que llame al Invocable Method y validaremos en los logs (Debug Logs) que la llamada HTTP asíncrona ocurre sin bloquear el Flow.

---

## Open Questions
* ¿Tienes una URL específica de la IA de EmpresaXYZ para configurar el envío (Outbound), o prefieres que le pongamos un endpoint temporal (ej. `https://httpbin.org/post`) para que puedas probar la compilación y ejecución?
