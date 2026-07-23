@isTest
private class GM_Timezone_HelperTest {

    @isTest
    static void testGetLocalTimeAsUtc_StandardTime() {
        // 1. Setup a user with a known Timezone (New York = UTC-5 during Winter/Standard Time)
        // We do this to ensure the test is deterministic regardless of the Org's default timezone.
        Profile p = [SELECT Id FROM Profile WHERE Name='Standard User' LIMIT 1];
        User testUser = new User(
            Alias = 'tztest', 
            Email='tztest@example.com',
            EmailEncodingKey='UTF-8', 
            LastName='TimezoneTest', 
            LanguageLocaleKey='en_US',
            LocaleSidKey='en_US', 
            ProfileId = p.Id,
            TimeZoneSidKey='America/New_York', // Fixed Timezone
            UserName='tztest_' + DateTime.now().getTime() + '@example.com'
        );

        System.runAs(testUser) {
            // 2. Prepare Input
            // Date: Jan 1st, 2024 (Standard Time, Offset is -5 hours)
            Date testDate = Date.newInstance(2024, 1, 1);
            Time testTime = Time.newInstance(12, 0, 0, 0); // 12:00 PM Local NY Time

            GM_Timezone_Helper.Input input = new GM_Timezone_Helper.Input();
            input.inputDate = testDate;
            input.inputTime = testTime;

            List<GM_Timezone_Helper.Input> inputList = new List<GM_Timezone_Helper.Input>{input};

            // 3. Execute Action
            Test.startTest();
            List<GM_Timezone_Helper.Output> results = GM_Timezone_Helper.getLocalTimeAsUtc(inputList);
            Test.stopTest();

            // 4. Assertions
            System.assertEquals(1, results.size(), 'Should return exactly one output');
            
            DateTime actualDateTime = results[0].constructedDateTime;
            
            // Expected Math: 12:00 PM NY + 5 hours offset = 17:00 (5:00 PM) UTC
            // Note: Apex DateTime methods usually return results in the context of the user, 
            // but the internal storage is UTC. We verify by checking the formatGMT or hour components.
            
            // Verifying the GMT (UTC) hour is 17
            System.assertEquals(17, actualDateTime.hourGmt(), '12pm EST should convert to 17:00 UTC');
            System.assertEquals(2024, actualDateTime.yearGmt());
            System.assertEquals(1, actualDateTime.monthGmt());
            System.assertEquals(1, actualDateTime.dayGmt());
        }
    }

    @isTest
    static void testGetLocalTimeAsUtc_Bulk() {
        // Bulk testing to ensure the List processing works correctly
        GM_Timezone_Helper.Input input1 = new GM_Timezone_Helper.Input();
        input1.inputDate = Date.today();
        input1.inputTime = Time.newInstance(10, 0, 0, 0);

        GM_Timezone_Helper.Input input2 = new GM_Timezone_Helper.Input();
        input2.inputDate = Date.today().addDays(1);
        input2.inputTime = Time.newInstance(14, 0, 0, 0);

        List<GM_Timezone_Helper.Input> inputs = new List<GM_Timezone_Helper.Input>{input1, input2};

        Test.startTest();
        List<GM_Timezone_Helper.Output> results = GM_Timezone_Helper.getLocalTimeAsUtc(inputs);
        Test.stopTest();

        System.assertEquals(2, results.size(), 'Should handle bulk inputs correctly');
        System.assertNotEquals(null, results[0].constructedDateTime);
        System.assertNotEquals(null, results[1].constructedDateTime);
    }
}