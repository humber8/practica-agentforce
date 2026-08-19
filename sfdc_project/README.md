# Integración de Agentforce y WhatsApp (MIAW) con IA de EmpresaXYZ

Este repositorio contiene la implementación de referencia para integrar Salesforce Agentforce y WhatsApp (MIAW) con un Agente de Inteligencia Artificial externo (ej. Azure AI) perteneciente a EmpresaXYZ, utilizando un patrón asíncrono basado en **Callbacks (Webhooks)**.

## Arquitectura

La solución implementa una comunicación 100% asíncrona para evitar timeouts y optimizar el uso de recursos en Salesforce:
1. **Outbound:** Un Flujo (Bot Flow) en Salesforce invoca una acción de Apex (`EmpresaXYZOutboundService`) que delega el llamado HTTP a un contexto asíncrono (`@future`).
2. **Inbound (Callback):** Una vez que la IA externa de EmpresaXYZ procesa la petición, envía la respuesta de vuelta haciendo un HTTP POST a un Webhook expuesto en Salesforce mediante Apex REST (`EmpresaXYZCallbackWebhook`).

## Componentes Principales
- `EmpresaXYZOutboundService.cls`: Método Invocable para enviar datos a la IA de manera asíncrona.
- `EmpresaXYZCallbackWebhook.cls`: Endpoint REST público (Webhook) para recibir la respuesta de la IA e inyectarla en la sesión de mensajería.

## Pruebas y Cobertura
Se incluyen pruebas automatizadas (Test Classes) para ambos componentes (`EmpresaXYZOutboundServiceTest` y `EmpresaXYZCallbackWebhookTest`) utilizando técnicas de simulación HTTP (`HttpCalloutMock`) y contextos REST (`RestContext`) para asegurar que el código supere el umbral de cobertura requerido por Salesforce para despliegues a producción.

---

## Flujo de Nueva Oportunidad de Venta y Perfil Contextual

Además de la integración con EmpresaXYZ, el proyecto incluye un flujo de captura de ventas y un panel de contexto en la Cuenta:

- **Flow `New_Sale_Opportunity`**: busca la Cuenta indicada y, si existe, crea una Oportunidad asociada; si no la encuentra, muestra una pantalla de "Cuenta no encontrada".
- **List View `Pipeline_de_Ventas`** en el objeto Opportunity, para dar seguimiento a las oportunidades creadas por el flujo.
- **LWC `perfilContextual`**: panel lateral en la página de registro de Cuenta (`Account_Record_Page` FlexiPage) que muestra un resumen de campos clave (Industria, Tipo, Teléfono, Sitio Web, Rating, Ingresos Anuales, N° de Empleados y Propietario) usando Lightning Data Service, sin necesidad de Apex.
- La FlexiPage `Account_Record_Page` está activada como página por defecto (Org Default y App Default de "Coral Cloud Resorts") para que el panel sea visible en todos los registros de Cuenta.

---

### Salesforce DX Project Info

The `sfdx-project.json` file contains useful configuration information for your project. See [Salesforce DX Project Configuration](https://developer.salesforce.com/docs/atlas.en-us.sfdx_dev.meta/sfdx_dev/sfdx_dev_ws_config.htm) in the _Salesforce DX Developer Guide_ for details about this file.

- [Salesforce Extensions Documentation](https://developer.salesforce.com/tools/vscode/)
- [Salesforce CLI Setup Guide](https://developer.salesforce.com/docs/atlas.en-us.sfdx_setup.meta/sfdx_setup/sfdx_setup_intro.htm)
- [Salesforce DX Developer Guide](https://developer.salesforce.com/docs/atlas.en-us.sfdx_dev.meta/sfdx_dev/sfdx_dev_intro.htm)
