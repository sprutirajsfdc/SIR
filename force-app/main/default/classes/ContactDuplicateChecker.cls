/**
* @File Name : ContactDuplicateChecker.cls
* @Description :
* @Author :
* @Last Modified By :
* @Last Modified On : June 10, 2025
* @Modification Log :
*==============================================================================
* Ver | Date | Author | Modification
*==============================================================================
* 1.0 | June 10, 2025 |   | Initial Version
**/

public class ContactDuplicateChecker {

    public class DuplicateContactWrapper {
        @AuraEnabled public Contact contact;
        @AuraEnabled public String matchField;
    }

    @AuraEnabled(cacheable=false)
    public static List<DuplicateContactWrapper> findDuplicates(String phone, String mobilePhone, String email) {
        List<DuplicateContactWrapper> results = new List<DuplicateContactWrapper>();

        // Match by Email
        if (String.isNotBlank(email)) {
            for (Contact c : [SELECT Id, FirstName, LastName, Email FROM Contact WHERE Email = :email]) {
                DuplicateContactWrapper wrap = new DuplicateContactWrapper();
                wrap.contact = c;
                wrap.matchField = 'Email';
                results.add(wrap);
            }
        }

        // Match by Mobile Phone
        if (String.isNotBlank(mobilePhone)) {
            for (Contact c : [SELECT Id, FirstName, LastName, MobilePhone FROM Contact WHERE MobilePhone = :mobilePhone]) {
                DuplicateContactWrapper wrap = new DuplicateContactWrapper();
                wrap.contact = c;
                wrap.matchField = 'MobilePhone';
                results.add(wrap);
            }
        }

        // Match by Phone
        if (String.isNotBlank(phone)) {
            for (Contact c : [SELECT Id, FirstName, LastName, Phone FROM Contact WHERE Phone = :phone]) {
                DuplicateContactWrapper wrap = new DuplicateContactWrapper();
                wrap.contact = c;
                wrap.matchField = 'Phone';
                results.add(wrap);
            }
        }

        return results;
    }
}