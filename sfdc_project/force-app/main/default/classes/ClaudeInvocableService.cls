public with sharing class ClaudeInvocableService {
    
    public class ChatRequest {
        @InvocableVariable(label='User Prompt' required=true)
        public String prompt;
    }
    
    public class ChatResponse {
        @InvocableVariable(label='Claude Response')
        public String response;
    }
    
    @InvocableMethod(label='Call Claude AI' description='Sends a prompt to Claude AI (or n8n Agent) and returns the response')
    public static List<ChatResponse> getClaudeResponse(List<ChatRequest> requests) {
        List<ChatResponse> responses = new List<ChatResponse>();
        
        // 1. Get configuration
        List<Claude_Settings__mdt> settingsList = [
            SELECT API_Key__c, Model_Name__c 
            FROM Claude_Settings__mdt 
            LIMIT 1
        ];
        
        String apiKey = !settingsList.isEmpty() ? settingsList[0].API_Key__c : '';
        String modelOrUrl = (!settingsList.isEmpty() && settingsList[0].Model_Name__c != null) 
            ? settingsList[0].Model_Name__c 
            : 'claude-3-haiku-20240307';
        
        for (ChatRequest req : requests) {
            ChatResponse res = new ChatResponse();
            if (modelOrUrl.startsWith('http')) {
                // If it starts with http, we route to n8n webhook directly!
                res.response = callN8nAPI(req.prompt, modelOrUrl, apiKey);
            } else {
                // Default direct call to Anthropic Claude
                res.response = callClaudeAPI(req.prompt, apiKey, modelOrUrl);
            }
            responses.add(res);
        }
        
        return responses;
    }
    
    private static String callN8nAPI(String prompt, String webhookUrl, String apiKey) {
        HttpRequest httpReq = new HttpRequest();
        httpReq.setEndpoint(webhookUrl);
        httpReq.setMethod('POST');
        httpReq.setHeader('Content-Type', 'application/json');
        
        if (String.isNotBlank(apiKey)) {
            // Optional support for Bearer token if n8n has security enabled
            httpReq.setHeader('Authorization', 'Bearer ' + apiKey);
        }
        
        // Build payload
        Map<String, Object> payload = new Map<String, Object>();
        payload.put('prompt', prompt);
        payload.put('sessionId', 'salesforce-session-' + UserInfo.getUserId());
        
        httpReq.setBody(JSON.serialize(payload));
        httpReq.setTimeout(120000); // 2 minutes timeout for LLM
        
        try {
            Http h = new Http();
            HttpResponse httpRes = h.send(httpReq);
            
            if (httpRes.getStatusCode() == 200) {
                String body = httpRes.getBody();
                if (String.isBlank(body)) {
                    return 'Error: n8n retornó una respuesta vacía (0 bytes). Revisa el panel de "Executions" en n8n para ver qué nodo falló.';
                }
                
                try {
                    Map<String, Object> responseMap = (Map<String, Object>) JSON.deserializeUntyped(body);
                    if (responseMap.containsKey('response')) {
                        return (String) responseMap.get('response');
                    }
                    return body;
                } catch (Exception jsonEx) {
                    return 'Respuesta no-JSON recibida de n8n: ' + body;
                }
            } else {
                return 'Error de n8n (' + httpRes.getStatusCode() + '): ' + httpRes.getBody();
            }
        } catch (Exception e) {
            return 'Excepción durante la llamada a n8n: ' + e.getMessage();
        }
    }
    
    private static String callClaudeAPI(String prompt, String apiKey, String model) {
        if (String.isBlank(apiKey)) {
            return 'Error: API Key no configurada en Custom Metadata.';
        }
        
        HttpRequest httpReq = new HttpRequest();
        httpReq.setEndpoint('https://api.anthropic.com/v1/messages');
        httpReq.setMethod('POST');
        httpReq.setHeader('x-api-key', apiKey);
        httpReq.setHeader('anthropic-version', '2023-06-01');
        httpReq.setHeader('Content-Type', 'application/json');
        
        // Build payload
        Map<String, Object> payload = new Map<String, Object>();
        payload.put('model', model);
        payload.put('max_tokens', 1024);
        
        List<Map<String, String>> messages = new List<Map<String, String>>();
        Map<String, String> userMessage = new Map<String, String>();
        userMessage.put('role', 'user');
        userMessage.put('content', prompt);
        messages.add(userMessage);
        
        payload.put('messages', messages);
        
        httpReq.setBody(JSON.serialize(payload));
        httpReq.setTimeout(120000); // 2 minutes timeout for LLM
        
        try {
            Http h = new Http();
            HttpResponse httpRes = h.send(httpReq);
            
            if (httpRes.getStatusCode() == 200) {
                Map<String, Object> responseMap = (Map<String, Object>) JSON.deserializeUntyped(httpRes.getBody());
                List<Object> contentList = (List<Object>) responseMap.get('content');
                if (contentList != null && !contentList.isEmpty()) {
                    Map<String, Object> contentMap = (Map<String, Object>) contentList[0];
                    return (String) contentMap.get('text');
                }
                return 'Claude no devolvió contenido.';
            } else {
                return 'Error de API (' + httpRes.getStatusCode() + '): ' + httpRes.getBody();
            }
        } catch (Exception e) {
            return 'Excepción durante la llamada: ' + e.getMessage();
        }
    }
}
