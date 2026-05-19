@IsTest
public class ClaudeInvocableServiceTest {
    
    private class ClaudeMock implements HttpCalloutMock {
        public HttpResponse respond(HttpRequest req) {
            HttpResponse res = new HttpResponse();
            res.setHeader('Content-Type', 'application/json');
            if (req.getEndpoint().contains('anthropic.com')) {
                res.setBody('{"content": [{"text": "Hello! I am Claude."}]}');
            } else {
                res.setBody('{"response": "Hello from n8n Agent!"}');
            }
            res.setStatusCode(200);
            return res;
        }
    }

    @IsTest
    static void testGetClaudeResponseDirect() {
        // Setup
        ClaudeInvocableService.ChatRequest req = new ClaudeInvocableService.ChatRequest();
        req.prompt = 'Hi Claude';
        List<ClaudeInvocableService.ChatRequest> requests = new List<ClaudeInvocableService.ChatRequest>{req};
        
        Test.setMock(HttpCalloutMock.class, new ClaudeMock());
        
        // Execute
        Test.startTest();
        List<ClaudeInvocableService.ChatResponse> responses = ClaudeInvocableService.getClaudeResponse(requests);
        Test.stopTest();
        
        // Verify
        Assert.isNotNull(responses, 'Response list should not be null');
        Assert.areEqual(1, responses.size(), 'Should have one response');
    }
}
