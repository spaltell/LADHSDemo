public class GM_Timezone_Helper {

    public class Input {
        @InvocableVariable(label='Date' required=true)
        public Date inputDate;

        @InvocableVariable(label='Time' required=true)
        public Time inputTime; 
    }

    public class Output {
        @InvocableVariable(label='UTC DateTime' required=true)
        public DateTime constructedDateTime;
    }

    @InvocableMethod(label='Construct UTC DateTime' description='Combines Date and Time using the User\'s Timezone to create a correct UTC DateTime.')
    public static List<Output> getLocalTimeAsUtc(List<Input> inputs) {
        List<Output> results = new List<Output>();
        
        for (Input i : inputs) {
            Output out = new Output();

            // DateTime.newInstance(Date, Time) automatically uses the 
            // Context User's Timezone to create the correct UTC value.
            // No manual timezone math is required.
            out.constructedDateTime = DateTime.newInstance(
                i.inputDate,
                i.inputTime
            );

            results.add(out);
        }
        return results;
    }
}