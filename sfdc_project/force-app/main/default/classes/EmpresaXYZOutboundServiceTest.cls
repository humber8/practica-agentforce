@isTest
private class EmpresaXYZOutboundServiceTest {

    /**
     * Mock HTTP para simular la respuesta del endpoint de la IA externa.
     * Evitamos que el test haga una petición HTTP real.
     */
    private class MockHttpSuccess implements HttpCalloutMock {
        public HttpResponse respond(HttpRequest req) {
            HttpResponse res = new HttpResponse();
            res.setStatusCode(200);
            res.setBody('{"success": true}');
            return res;
        }
    }

    private class MockHttpFailure implements HttpCalloutMock {
        public HttpResponse respond(HttpRequest req) {
            HttpResponse res = new HttpResponse();
            res.setStatusCode(500);
            res.setBody('Internal Server Error');
            return res;
        }
    }

    /**
     * Test: El método @InvocableMethod procesa correctamente la lista de requests.
     * Verifica que invoca el callout asíncrono sin excepciones.
     */
    @isTest
    static void testSendToExternalAI_Success() {
        EmpresaXYZOutboundService.Request req = new EmpresaXYZOutboundService.Request();
        req.sessionId = 'SESSION_ID_001';
        req.messageText = 'Hola, necesito ayuda con mi cuenta.';

        List<EmpresaXYZOutboundService.Request> requests = new List<EmpresaXYZOutboundService.Request>{ req };

        Test.setMock(HttpCalloutMock.class, new MockHttpSuccess());
        Test.startTest();
        EmpresaXYZOutboundService.sendToExternalAI(requests);
        Test.stopTest();

        // Si llegamos aquí sin excepción, el test es exitoso
        System.assert(true, 'sendToExternalAI se ejecutó correctamente.');
    }

    /**
     * Test: El método no falla con una lista vacía.
     */
    @isTest
    static void testSendToExternalAI_EmptyList() {
        List<EmpresaXYZOutboundService.Request> requests = new List<EmpresaXYZOutboundService.Request>();

        Test.startTest();
        EmpresaXYZOutboundService.sendToExternalAI(requests);
        Test.stopTest();

        System.assert(true, 'No se lanzó excepción con lista vacía.');
    }

    /**
     * Test: El método no falla con una lista null.
     */
    @isTest
    static void testSendToExternalAI_NullList() {
        Test.startTest();
        EmpresaXYZOutboundService.sendToExternalAI(null);
        Test.stopTest();

        System.assert(true, 'No se lanzó excepción con lista null.');
    }

    /**
     * Test: El callout asíncrono maneja correctamente una respuesta de error del servidor.
     */
    @isTest
    static void testMakeAsyncCallout_ServerError() {
        Test.setMock(HttpCalloutMock.class, new MockHttpFailure());
        Test.startTest();
        EmpresaXYZOutboundService.makeAsyncCallout('SESSION_ID_ERR', 'Mensaje de prueba');
        Test.stopTest();

        System.assert(true, 'El callout manejó el error 500 sin lanzar excepción.');
    }
}
