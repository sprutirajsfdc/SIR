public with sharing class PortalController {

    // Constants
    private static final String REGION_SAUDI_LISTING = 'Saudi Listing';
    private static final String REGION_SAUDI_ARABIA = 'Saudi Arabia';

    // DTO for LWC
    public class PortalDTO {
        @AuraEnabled public String Id;
        @AuraEnabled public String portalName;
        @AuraEnabled public String portalStatus;
        @AuraEnabled public String portalImage;

        public PortalDTO(String Id, String portalName, Boolean isActive, String portalImage) {
            this.Id = Id;
            this.portalName = portalName;
            this.portalStatus = isActive ? 'Active' : 'Inactive';
            this.portalImage = portalImage;
        }
    }

    public class PortalsWrapper {
        @AuraEnabled public String portalId;
        @AuraEnabled public String portalName;
        @AuraEnabled public String portalStatus;
        @AuraEnabled public String portalImage;
        @AuraEnabled public Boolean isPublishedOnPortal;
    }

    @AuraEnabled(cacheable=true)
    public static List<PortalDTO> getPortalsByRegion(String recordId) {
        try {
            Listing__c listing = [
                SELECT Listing_Region__c 
                FROM Listing__c 
                WHERE Id = :recordId 
                LIMIT 1
            ];

            if (listing == null || String.isEmpty(listing.Listing_Region__c)) {
                return new List<PortalDTO>();
            }

            String mappedRegion = mapListingRegion(listing.Listing_Region__c);
            if (String.isEmpty(mappedRegion)) {
                return new List<PortalDTO>();
            }

            List<Portals_Custom__c> portals = [
                SELECT Id, Name, isActive__c, URL__c 
                FROM Portals_Custom__c 
                WHERE Allowed_for_Regions__c INCLUDES (:mappedRegion)
            ];

            List<PortalDTO> portalList = new List<PortalDTO>();
            for (Portals_Custom__c portal : portals) {
                portalList.add(new PortalDTO(
                    portal.Id, 
                    portal.Name, 
                    portal.isActive__c,
                    portal.URL__c // <-- Pass URL to the constructor
                ));
            }

            return portalList;
        } catch (Exception e) {
            System.debug('Error fetching portals: ' + e.getMessage());
            return new List<PortalDTO>();
        }
    }

    private static String mapListingRegion(String listingRegion) {
        Map<String, String> regionMapping = new Map<String, String>{
            REGION_SAUDI_LISTING => REGION_SAUDI_ARABIA
        };
        return regionMapping.containsKey(listingRegion) ? regionMapping.get(listingRegion) : '';
    }

    @AuraEnabled
    public static String updatePortal(String portalId, String portalName, Boolean isActive) {
        if (String.isBlank(portalId)) {
            return 'Error: Portal ID is required';
        }

        try {
            Portals_Custom__c portal = [
                SELECT Id, Name, isActive__c, URL__c 
                FROM Portals_Custom__c 
                WHERE Id = :portalId 
                LIMIT 1
            ];

            if (portalName != null) {
                portal.Name = portalName;
            }
            if (isActive != null) {
                portal.isActive__c = isActive;
            }

            update portal;

            return 'Success: Portal updated successfully';
        } catch (Exception e) {
            System.debug('Error updating portal: ' + e.getMessage());
            return 'Error: ' + e.getMessage();
        }
    }

    @AuraEnabled
    public static void updateListingStatus(
        Id listingId, 
        String portalName, 
        Boolean isPublished, 
        Datetime publishedDate
    ) {
        try {
            if (String.isBlank(portalName)) return;

            portalName = portalName.replaceAll(' ', '');

            Map<String, Map<String, String>> portalFieldMap = getPortalFieldMapping();

            if (!portalFieldMap.containsKey(portalName)) {
                throw new AuraHandledException('Unsupported portal: ' + portalName);
            }

            Map<String, String> fieldNames = portalFieldMap.get(portalName);
            String publishField = fieldNames.get('publishField');
            String publishedDateField = fieldNames.get('publishedDateField');
            String withdrawnDateField = fieldNames.get('withdrawnDateField');

            Map<String, Schema.SObjectField> fieldsMap = Schema.SObjectType.Listing__c.fields.getMap();
            Listing__c updateListing = new Listing__c(Id = listingId);

            if (publishField != null && fieldsMap.containsKey(publishField)) {
                updateListing.put(publishField, isPublished);
            }

            if (isPublished) {
                if (publishedDateField != null && fieldsMap.containsKey(publishedDateField)) {
                    updateListing.put(publishedDateField, Datetime.now());
                }
                if (withdrawnDateField != null && fieldsMap.containsKey(withdrawnDateField)) {
                    updateListing.put(withdrawnDateField, null);
                }
            } else {
                if (publishedDateField != null && fieldsMap.containsKey(publishedDateField)) {
                    updateListing.put(publishedDateField, null);
                }
                if (withdrawnDateField != null && fieldsMap.containsKey(withdrawnDateField)) {
                    updateListing.put(withdrawnDateField, Datetime.now());
                }
            }

            update updateListing;

        } catch (Exception e) {
            System.debug('Error in updateListingStatus: ' + e.getMessage());
            throw new AuraHandledException('Server Error: ' + e.getMessage());
        }
    }

    private static Map<String, Map<String, String>> getPortalFieldMapping() {
        return new Map<String, Map<String, String>> {
             'sir.comanywhere' => new Map<String, String>{
                'publishField' => 'Publish_on_Anywhere__c',
                'publishedDateField' => 'Publish_Date__c',
                'withdrawnDateField' => 'Withdrawn_Date_Anywhere__c'
            },
            'JamesEdition' => new Map<String, String>{
                'publishField' => 'Publish_on_James_Edition__c',
                'publishedDateField' => 'Published_Date_James_Edition__c',
                'withdrawnDateField' => 'Withdrawn_Date_James_Edition__c'
            },
            'KSAWebsite' => new Map<String, String>{
                'publishField' => 'Publish_on_KSA_Website__c',
                'publishedDateField' => 'Published_Date_KSA_Website__c',
                'withdrawnDateField' => 'Withdrawn_Date_KSA_Website__c'
            },
            'LuxuryEstate' => new Map<String, String>{
                'publishField' => 'Publish_on_LuxuryEstate__c',
                'publishedDateField' => 'Published_Date_on_LuxuryEstate__c',
                'withdrawnDateField' => 'Withdrawn_Date_of_LuxuryEstate__c'
            },
            'Properstar' => new Map<String, String>{
                'publishField' => 'Published_On_Properstar__c',
                'publishedDateField' => 'Published_Date_on_Propstar__c',
                'withdrawnDateField' => 'Withdrawn_Date_of_Propstar__c'
            },
            'DubaiWebsite' => new Map<String, String>{
                'publishField' => 'Publish_on_Dubai_SIR_Website__c',
                'publishedDateField' => 'Published_Date_Dubai_SIR_Website__c',
                'withdrawnDateField' => 'Withdrawn_Date_Dubai_SIR_Website__c'
            },
            'UKWebsite' => new Map<String, String>{
                'publishField' => 'Publish_UK_SIR_Website__c',
                'publishedDateField' => 'Publish_on_UK_SIR_Website__c',
                'withdrawnDateField' => 'Withdrawn_Date_United_Kingdom_SIR__c'
            },
                 'AbuDhabiWebsite' => new Map<String, String>{
            'publishField' => 'Publish_on_Abu_Dhabi_SIR_Website__c',
            'publishedDateField' => 'Published_Date_Abu_Dhabi_SIR_Website__c',
            'withdrawnDateField' => 'Withdrawn_Date_Abu_Dhabi_SIR_Website__c'
        }
        };
    }

    @AuraEnabled(cacheable=true)
    public static List<Anywhere_fields__mdt> getAnywhere_FieldsCustomSetting() {
        return [
            SELECT Id, API_Name__c, DeveloperName, Label, Is_Required__c 
            FROM Anywhere_fields__mdt
        ];
    }

    @AuraEnabled(cacheable=true)
    public static Listing__c fetchListings(String listingId) {
        if (String.isBlank(listingId)) {
            return null;
        }

        Map<String, Schema.SObjectField> fieldsMap = Schema.SObjectType.Listing__c.fields.getMap();
        String query = 'SELECT ' + String.join(new List<String>(fieldsMap.keySet()), ', ') +
                       ' FROM Listing__c WHERE Id = :listingId LIMIT 1';

        return Database.query(query);
    }

    @AuraEnabled(cacheable=true)
    public static String fetchPropertyMedia(String listingId) {
        if (String.isBlank(listingId)) {
            return 'listingId is blank';
        }

        Listing__c listing = [
            SELECT Id, Property__c 
            FROM Listing__c 
            WHERE Id = :listingId 
            LIMIT 1
        ];

        if (listing == null) {
            return 'Listing is null';
        }

        List<Property_Media__c> mediaList = [
            SELECT Id, Sort_on_Portal_Feed__c 
            FROM Property_Media__c 
            WHERE Property__c = :listing.Property__c
        ];

        return (mediaList == null || mediaList.isEmpty())
            ? 'Please upload images before proceeding to publish.'
            : 'Listing has media';
    }
}