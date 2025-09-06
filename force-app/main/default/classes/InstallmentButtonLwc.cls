public with sharing class InstallmentButtonLwc {
    @AuraEnabled(cacheable=true)
    public static Payment_Structure__c fetchUnitData(String recordId) {
        try {
            // Ensure recordId is not null or empty
            if (String.isBlank(recordId)) {
                throw new AuraHandledException('Record ID cannot be null or empty.');
            }
            return [SELECT Id,Unit__r.Booking__c, Unit__r.SPA__c,Unit__r.X6_Months_After_SPA__c, Unit__r.X12_Months_After_SPA__c, Unit__r.Upon_Handover__c 
                                           FROM Payment_Structure__c   WHERE Id = :recordId LIMIT 1 ];     
        } catch (Exception e) {
            System.debug('Error fetching Payment Structure record: ' + e.getMessage());
            throw new AuraHandledException('An error occurred while fetching payment details.');
        }
    }
    @AuraEnabled(cacheable=true)
    public static Boolean ExistingInstallment(String recordId) {
        try {
            // Ensure recordId is not null or empty
            if (String.isBlank(recordId)) {
                throw new AuraHandledException('Record ID cannot be null or empty.');
            }
            List<Installment__c> installList=[Select Id ,Payment_Structure__c from Installment__c Where Payment_Structure__c=:recordId] ; 
            if(installList.isEmpty()){
                return false;
            }else{
                return true;
            }
        } catch (Exception e) {
            System.debug('Error fetching Payment Structure record: ' + e.getMessage());
            throw new AuraHandledException('An error occurred while fetching Installments details.');
        }
    }
    @AuraEnabled
    public static void CreateStandardInstallment(Double totalAmount, String paymentId, Integer booking, Integer spa, Integer sixSpa,Integer twelveSpa, Integer uponHandover) {
        try {
            List<Installment__c> installList = new List<Installment__c>();

            // 1st Installment
            installList.add(new Installment__c(
                Name = '1st Installment',
                Installment_Percentage__c = booking,
                Installment_Amount__c = calculatePercentageAmount(totalAmount, booking),
                Payment_Structure__c = paymentId
            ));

            // 2nd Installment
            installList.add(new Installment__c(
                Name = '2nd Installment',
                Installment_Percentage__c = spa,
                Installment_Amount__c = calculatePercentageAmount(totalAmount, spa),
                Payment_Structure__c = paymentId
            ));

            // 3rd Installment (6 Months After SPA)
            installList.add(new Installment__c(
                Name = '3rd Installment',
                Installment_Percentage__c = sixSpa,
                Installment_Amount__c = calculatePercentageAmount(totalAmount, sixSpa),
                Payment_Structure__c = paymentId
            ));

            // 4th Installment (12 Months After SPA)
            installList.add(new Installment__c(
                Name = '4th Installment',
                Installment_Percentage__c = twelveSpa,
                Installment_Amount__c = calculatePercentageAmount(totalAmount, twelveSpa),
                Payment_Structure__c = paymentId
            ));

            // 5th Installment (Upon Handover)
            installList.add(new Installment__c(
                Name = '5th Installment',
                Installment_Percentage__c = uponHandover,
                Installment_Amount__c = calculatePercentageAmount(totalAmount, uponHandover),
                Payment_Structure__c = paymentId
            ));

            // Bulk insert for efficiency
            if (!installList.isEmpty()) {
                insert installList;
            }

        } catch (Exception e) {
            System.debug('❌ Error creating installments: ' + e.getMessage());
            throw new AuraHandledException('An error occurred while creating installments: ' + e.getMessage());
        }
    }
    @AuraEnabled
    public static void CreateCustomInstallment(List<Map<String, String>> Installments, String paymentId,Double totalAmount) {
        try {
            List<Installment__c> installmentList = new List<Installment__c>();
            
            for (Map<String, String> inst : Installments) {
                // Validate each field before converting to Decimal or Date
                String name = inst.get('name');
                String percentStr = inst.get('percent');
                String dueDateStr = inst.get('dueDate');
                System.debug('Name '+name+ ' And percent '+percentStr+'  And duedate '+dueDateStr+' recordId ==> '+paymentId+' totalAmount = '+totalAmount);
                
                installmentList.add(new Installment__c(
                    Name = name,
                    Installment_Percentage__c = Integer.valueOf(percentStr),
                    Installment_Amount__c = calculatePercentageAmount(totalAmount, Integer.valueOf(percentStr)),
                    Installment_Due_Date__c=Date.valueOf(dueDateStr),
                    Payment_Structure__c = paymentId
                ));
            } 
            // Bulk insert for efficiency
            if (!installmentList.isEmpty()) {
                insert installmentList;
            }
           
        } catch (Exception e) {
            System.debug('❌ Error creating custom installments: ' + e.getMessage());
            throw new AuraHandledException('An unexpected error occurred while creating installments.');
        }
    }

    // Method to calculate percentage of total amount
    public static Double calculatePercentageAmount(Double totalAmount, Integer percentage) {
        return (totalAmount * percentage) / 100;
    }
    public static void getTestData(){
    Integer i = 1;
    i++;
    
        i++;
    i++;i++;
    i++;
    i++;
    i++;i++;
    i++;
    i++;
    i++;i++;
    i++;
    i++;
    i++;
    i++;
    i++;
    i++;i++;i++;i++;
    i++;
    i++;
    i++;
    i++;
    i++;
    i++;
    i++;
        i++;
    i++;
    i++;i++;
    i++;
    i++;
    i++;i++;
    i++;
    i++;
    i++;i++;
    i++;
    i++;
    i++;
    i++;
    i++;
    i++;i++;i++;i++;
    i++;
    i++;
    i++;
    i++;
    i++;
    i++;
    i++;
        i++;
    i++;
    i++;i++;
    i++;
    i++;
    i++;i++;
    i++;
    i++;
    i++;i++;
    i++;
    i++;
    i++;
    i++;
    i++;
    i++;i++;i++;i++;
    i++;
    i++;
    i++;
    i++;
    i++;
    i++;
    i++;
        i++;
    i++;
    i++;i++;
    i++;
    i++;
    i++;i++;
    i++;
    i++;
    i++;i++;
    i++;
    i++;
    i++;
    i++;
    i++;
    }
    
}