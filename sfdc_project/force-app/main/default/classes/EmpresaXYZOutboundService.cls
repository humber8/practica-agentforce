public with sharing class EmpresaXYZOutboundService {

    public class Request {
        @InvocableVariable(required=true description='ID of the Messaging Session')
        public String sessionId;
        
        @InvocableVariable(required=true description='Message text from the user')
        public String messageText;
    }

    @InvocableMethod(label='Send to EmpresaXYZ AI' description='Sends a message to the external AI asynchronously' callout=true)
    public static void sendToExternalAI(List<Request> requests) {
        if (requests == null || requests.isEmpty()) return;
        
        // Extraemos los datos y los pasamos a un método @future para no bloquear el Flow
        for (Request req : requests) {
            makeAsyncCallout(req.sessionId, req.messageText);
        }
    }
    
    @future(callout=true)
    public static void makeAsyncCallout(String sessionId, String messageText) {
        Http http = new Http();
        HttpRequest request = new HttpRequest();
        // Endpoint genérico para pruebas (reemplazar por la URL real de la IA)
        request.setEndpoint('https://httpbin.org/post');
        request.setMethod('POST');
        request.setHeader('Content-Type', 'application/json');
        
        // Payload a enviar a la IA externa
        String body = '{"sessionId":"' + sessionId + '", "message":"' + messageText.escapeJava() + '"}';
        request.setBody(body);
        
        try {
            HttpResponse response = http.send(request);
            if (response.getStatusCode() == 200) {
                System.debug('Callout successful. Response: ' + response.getBody());
            } else {
                System.debug('Callout failed with status: ' + response.getStatusCode());
            }
        } catch (Exception e) {
            System.debug('Error making callout: ' + e.getMessage());
        }
    }
}
