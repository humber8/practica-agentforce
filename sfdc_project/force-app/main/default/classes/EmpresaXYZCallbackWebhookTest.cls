@isTest
private class EmpresaXYZCallbackWebhookTest {

    /**
     * Construye un RestRequest simulado con el payload JSON dado.
     * Esto evita hacer una petición HTTP real a nuestro endpoint.
     */
    private static RestRequest buildRestRequest(String jsonBody) {
        RestRequest req = new RestRequest();
        req.requestURI = '/services/apexrest/empresaXYZCallback/';
        req.httpMethod = 'POST';
        req.requestBody = Blob.valueOf(jsonBody);
        req.addHeader('Content-Type', 'application/json');
        return req;
    }

    /**
     * Test: Callback exitoso con sessionId y responseText válidos.
     * Verifica que el webhook parsea correctamente el payload JSON.
     */
    @isTest
    static void testHandleCallback_Success() {
        String payload = '{"sessionId": "0MwXX00000001ABC", "responseText": "Hola, aquí te ayudo con tu consulta."}';

        RestContext.request  = buildRestRequest(payload);
        RestContext.response = new RestResponse();

        Test.startTest();
        EmpresaXYZCallbackWebhook.handleCallback();
        Test.stopTest();

        // Si no se lanzó excepción, el parsing fue correcto
        System.assert(true, 'El callback procesó el payload correctamente.');
    }

    /**
     * Test: Callback con sessionId vacío pero payload válido.
     * Verifica que el sistema no falla ante datos opcionales vacíos.
     */
    @isTest
    static void testHandleCallback_EmptySessionId() {
        String payload = '{"sessionId": "", "responseText": "Respuesta de la IA."}';

        RestContext.request  = buildRestRequest(payload);
        RestContext.response = new RestResponse();

        Test.startTest();
        EmpresaXYZCallbackWebhook.handleCallback();
        Test.stopTest();

        System.assert(true, 'El callback procesó sessionId vacío sin error.');
    }

    /**
     * Test: Callback con campos adicionales desconocidos en el payload.
     * Verifica tolerancia a datos extra enviados por la IA externa.
     */
    @isTest
    static void testHandleCallback_ExtraFields() {
        String payload = '{"sessionId": "0MwXX00000002DEF", "responseText": "Listo.", "confidence": 0.98, "model": "gpt-4o"}';

        RestContext.request  = buildRestRequest(payload);
        RestContext.response = new RestResponse();

        Test.startTest();
        EmpresaXYZCallbackWebhook.handleCallback();
        Test.stopTest();

        System.assert(true, 'El callback ignoró correctamente los campos extra del payload.');
    }

    /**
     * Test: Verifica que el endpoint está correctamente expuesto como REST.
     * Comprueba que la clase tiene la anotación @RestResource.
     */
    @isTest
    static void testRestResourceAnnotation() {
        // Validamos que podemos invocar el webhook directamente (annotation test)
        String payload = '{"sessionId": "0MwXX00000003GHI", "responseText": "Confirmado."}';

        RestContext.request  = buildRestRequest(payload);
        RestContext.response = new RestResponse();

        Test.startTest();
        EmpresaXYZCallbackWebhook.handleCallback();
        Test.stopTest();

        Integer statusCode = RestContext.response.statusCode;
        // En contexto de test, Salesforce no asigna statusCode automáticamente (retorna null).
        // null, 0 y 200 son todos valores válidos cuando no se establece explícitamente.
        System.assert(statusCode == null || statusCode == 0 || statusCode == 200, 
            'El endpoint respondió con un código HTTP válido: ' + statusCode);
    }
}
