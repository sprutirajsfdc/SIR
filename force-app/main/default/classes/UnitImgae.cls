public class UnitImgae {
    public Unit__c property { get; set; }
    public String logoUrl { get; set; }
    public List<String> propertyImages { get; set; }
    public List<String> amenities { get; set; }
    public String formattedCompletionDate { get; set; }
    public String formattedPropertyAvailableFrom { get; set; }
    public String formattedSalesPrice { get; set; }
    
    
    public UnitImgae() {
        amenities = new List<String>();
        String propertyId = ApexPages.currentPage().getParameters().get('propertyId');
        property = [SELECT Id, Name,CD_Description_pb__c,Unit_Number__c,Unit_Address__c,Reference_Number__c,Amenites_Features__c,Status__c,Agent__r.Name,Agent__r.Mobile__c,Agent__r.Email__c,Unit_Available_From__c,CD_Unit_Type__c,CD_Completion_Date__c,CD_Bedrooms__c, CD_Bathrooms_US__c,Internal_Area__c,Total_Area_SQ_FT__c,CD_Year_Built__c,Balcony_Area__c,Community__c,Sub_Community__c,View__c,CD_Sales_Agent_Name__c,CD_Sales_Price__c,CD_uaefields_Community_Propertyfinder__c 
                    FROM Unit__c WHERE Id = :propertyId LIMIT 1];
        
        if (property.Unit_Available_From__c != null) {
            formattedPropertyAvailableFrom = property.Unit_Available_From__c.format();
        }
        
        if (property.CD_Completion_Date__c != null) {
            formattedCompletionDate = property.CD_Completion_Date__c.format();
        }
        if (property.CD_Sales_Price__c != null) {
            Decimal price = property.CD_Sales_Price__c.setScale(2); // Ensure two decimal places
            formattedSalesPrice = 'SAR ' + price.format(); // Adds comma separators
        }
        
        
        propertyImages = new List<String>();
        
        // Get related files (without LIMIT)
        List<ContentDocumentLink> contentDocumentLinks = [SELECT ContentDocumentId FROM ContentDocumentLink WHERE LinkedEntityId = :propertyId];
        
        // Query ContentVersions for each ContentDocumentId
        for (ContentDocumentLink cdl : contentDocumentLinks) {
            List<ContentVersion> contentVersions = [SELECT Id, Title, Sequence_Number__c, FileType FROM ContentVersion WHERE ContentDocumentId = :cdl.ContentDocumentId];
            
            for (ContentVersion contentVersion : contentVersions) {
                if (contentVersion.Sequence_Number__c != null) {
                    String imageUrl = '/sfc/servlet.shepherd/version/download/' + contentVersion.Id;
                    propertyImages.add(imageUrl);
                }
            }
        }
        
        if (property.Amenites_Features__c != null) {
            amenities = property.Amenites_Features__c.split(';');
        }
    }
    public static String formatIndianCurrency(Decimal amount) {
        String[] parts = String.valueOf(amount.setScale(2)).split('\\.');
        String intPart = parts[0];
        String decimalPart = parts.size() > 1 ? parts[1] : '00';

        Integer len = intPart.length();
        if (len <= 3) {
            return 'SAR ' + intPart + '.' + decimalPart;
        }

        String lastThree = intPart.substring(len - 3);
        String rest = intPart.substring(0, len - 3);
        String formatted = '';

        while (rest.length() > 2) {
            formatted = ',' + rest.substring(rest.length() - 2) + formatted;
            rest = rest.substring(0, rest.length() - 2);
        }
        if (rest != '') {
            formatted = rest + formatted;
        }

        return 'SAR ' + formatted + ',' + lastThree + '.' + decimalPart;
    }
}