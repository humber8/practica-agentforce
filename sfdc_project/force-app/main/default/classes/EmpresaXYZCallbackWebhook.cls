@RestResource(urlMapping='/empresaXYZCallback/*')
global with sharing class EmpresaXYZCallbackWebhook {
    
    @HttpPost
    global static void handleCallback() {
        RestRequest req = RestContext.request;
        String requestBody = req.requestBody.toString();
        
        // Parsear el JSON para extraer los datos
        // Formato esperado: {"sessionId": "0Mw...", "responseText": "Hola, te ayudo con eso."}
        Map<String, Object> payload = (Map<String, Object>) JSON.deserializeUntyped(requestBody);
        String sessionId = (String) payload.get('sessionId');
        String responseText = (String) payload.get('responseText');
        
        System.debug('Callback exitoso de EmpresaXYZ. Reanudando sesión: ' + sessionId);
        System.debug('Respuesta de la IA: ' + responseText);
        
        // Aquí puedes incluir la lógica para usar ConnectApi e inyectar el mensaje 
        // de vuelta en el objeto MessagingSession (MIAW).
        // Ejemplo (requiere configuración exacta de tu entorno de Messaging):
        // ConnectApi.TextResponseMessage textMessage = new ConnectApi.TextResponseMessage();
        // textMessage.text = responseText;
        // ConnectApi.Messaging.sendMessage('Tu_Canal_ID', sessionId, textMessage);
    }
}
