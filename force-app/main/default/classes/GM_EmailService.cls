public class GM_EmailService {

    // 1. Define the Wrapper Class for Flow Inputs
    public class EmailRequest {
        @InvocableVariable(label='Recipient Addresses' required=true)
        public List<String> toAddresses;
        
        @InvocableVariable(label='Subject' required=true)
        public String subject;
        
        @InvocableVariable(label='Body' required=true)
        public String body;
        
        @InvocableVariable(label='Org-Wide Email Address' required=true)
        public String owaEmail;
    }

    // 2. Define the Invocable Method
    @InvocableMethod(label='GoMeddo - Send Email' category='Email')
    public static void sendEmails(List<EmailRequest> requests) {
        for (EmailRequest req : requests) {
            // Query the Org-Wide Email ID based on the provided address string
            OrgWideEmailAddress[] owea = [SELECT Id FROM OrgWideEmailAddress WHERE Address = :req.owaEmail LIMIT 1];
            
            Messaging.SingleEmailMessage mail = new Messaging.SingleEmailMessage();
            mail.setToAddresses(req.toAddresses);
            mail.setSubject(req.subject);
            
            // Matches 'Rich-Text-Formatted Body = True' from your screenshot
            mail.setHtmlBody(req.body); 
            
            // Set the dynamic Org-Wide Address if found
            if (!owea.isEmpty()) {
                mail.setOrgWideEmailAddressId(owea[0].Id);
            }
            
            Messaging.sendEmail(new Messaging.SingleEmailMessage[] { mail });
        }
    }
}