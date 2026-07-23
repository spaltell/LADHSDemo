@IsTest
public class Test_EmailService {

    @IsTest
    static void testSendEmails_Success() {
        // 1. Prepare Test Data
        // Since we can't insert OrgWideEmailAddress, we query one from the org
        OrgWideEmailAddress owa = [SELECT Address FROM OrgWideEmailAddress LIMIT 1];
        
        EmailService.EmailRequest request = new EmailService.EmailRequest();
        request.toAddresses = new List<String>{'test@example.com', 'guest@example.com'};
        request.subject = 'Test Subject';
        request.body = '<h1>Hello</h1><p>This is a test email body.</p>';
        request.owaEmail = owa.Address;

        List<EmailService.EmailRequest> requests = new List<EmailService.EmailRequest>{ request };

        // 2. Execute the Test
        Test.startTest();
        EmailService.sendEmails(requests);
        Integer invocations = Limits.getEmailInvocations();
        Test.stopTest();

        // 3. Verify Results
        System.assertEquals(1, invocations, 'One email invocation should have been recorded.');
    }

    @IsTest
    static void testSendEmails_InvalidOWA() {
        // Test behavior when an Org-Wide Address is not found
        EmailService.EmailRequest request = new EmailService.EmailRequest();
        request.toAddresses = new List<String>{'test@example.com'};
        request.subject = 'Test Invalid OWA';
        request.body = 'Test Body';
        request.owaEmail = 'nonexistent@company.com';

        List<EmailService.EmailRequest> requests = new List<EmailService.EmailRequest>{ request };

        Test.startTest();
        EmailService.sendEmails(requests);
        Integer invocations = Limits.getEmailInvocations();
        Test.stopTest();

        // Verify it still sends (the code proceeds even if OWEA is empty)
        System.assertEquals(1, invocations, 'Email should still send even if OWA is not found.');
    }
}