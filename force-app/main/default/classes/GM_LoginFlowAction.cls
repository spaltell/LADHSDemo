public class GM_LoginFlowAction implements Schedulable {
    
    // 1. Create a member variable to hold the state (the flow name)
    private String targetFlowApiName;

    // 2. Create a Constructor that accepts the flow name and stores it
    public GM_LoginFlowAction(String flowName) {
        this.targetFlowApiName = flowName;
    }
    
    // (Optional) Default constructor is sometimes needed for coverage/serialization
    public GM_LoginFlowAction() {}

    @InvocableMethod(label='Schedule Flow Collection' description='Schedules a list of flows dynamically')
    public static void scheduleFlows(List<List<String>> flowNameCollections) {
        for (List<String> flowNames : flowNameCollections) {
            for (String flowName : flowNames) {
                scheduleJob(flowName);
            }
        }
    }

    // 3. The Execute method runs when the time comes
    public void execute(SchedulableContext SC) {
        // Use 'this.targetFlowApiName' which was saved via the constructor
        if (String.isNotBlank(this.targetFlowApiName)) {
            Map<String, Object> params = new Map<String, Object>();
            Flow.Interview myFlow = Flow.Interview.createInterview(this.targetFlowApiName, params);
            myFlow.start();
        }
    }
    
    private static void scheduleJob(String flowApiName) {
        String jobName = 'Job for ' + flowApiName;
        
        // Check for duplicates
        List<CronTrigger> existingJobs = [SELECT Id FROM CronTrigger WHERE CronJobDetail.Name = :jobName LIMIT 1];
        
        if (existingJobs.isEmpty()) {
            // Cron for 7:00 PM every day. Format: Seconds Minutes Hours DayOfMonth Month DayOfWeek
            String cronExp = '0 0 19 * * ?'; 
            
            // 4. Instantiate THIS class (LoginFlowAction) and pass the flow name
            System.schedule(jobName, cronExp, new GM_LoginFlowAction(flowApiName));
        }
    }
}