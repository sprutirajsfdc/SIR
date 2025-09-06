public class Response_PortalListingLWC {
    @AuraEnabled
    public Boolean isSuccess { get; set; }

    @AuraEnabled
    public String errorMsg { get; set; }

    public String serializedRequestBody = '';
}