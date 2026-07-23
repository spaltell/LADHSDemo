@isTest
private class Test_Ctrl_ReservationExport {
    @isTest 
    private static void testEventQuote() {
		PageReference pageRef = Page.reservationExport;
        Test.setCurrentPage(pageRef);
        

        B25__Reservation__c rsv = Test_DataHelper_ReservationExport.createBooker();
        // Add parameters to page URL
        ApexPages.currentPage().getParameters().put('ids', rsv.Id);
        
        // Instantiate a new controller with all parameters in the page
        Ctrl_ReservationExport controller = new Ctrl_ReservationExport();
        System.assertEquals(1, controller.reservations.size());
    }

    @isTest static void testDateTimeComponent(){        
        Ctrl_DateTimeComponent etdfc = new Ctrl_DateTimeComponent();
        String s4 = etdfc.getFormattedDatetime();
        etdfc.dt = Datetime.newInstance(2013, 09, 24, 2, 30, 0);
        String s5 = etdfc.getFormattedDatetime();
        etdfc.definedFormat = 'dd/MM/yyyy';
        String s6 = etdfc.getFormattedDatetime();

        System.assertEquals('24/09/2013', s6);
    }

    @isTest static void testCurrencyComponent(){        
        Ctrl_CurrencyComponent ccfc = new Ctrl_CurrencyComponent();
        ccfc.nr = 1.20;
        String s2 = ccfc.getFormattedString();
        System.assertEquals('1,20', s2);

        ccfc.nrString = '1.40';
        String s3 = ccfc.getFormattedString();
        System.assertEquals('1,40', s3);
    }



}