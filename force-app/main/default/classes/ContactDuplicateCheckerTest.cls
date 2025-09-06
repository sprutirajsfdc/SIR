@isTest
public class ContactDuplicateCheckerTest {

    @testSetup
    static void setupTestData() {
        // Creating Contacts to match against
        insert new Contact(
            FirstName = 'John',
            LastName = 'Doe',
            Email = 'john@example.com',
            MobilePhone = '1234567890',
            Phone = '0987654321'
        );
        
        insert new Contact(
            FirstName = 'Jane',
            LastName = 'Smith',
            Email = 'jane@example.com',
            MobilePhone = '5551112222',
            Phone = '2223334444'
        );
    }

    @isTest
    static void testFindDuplicatesByEmail() {
        List<ContactDuplicateChecker.DuplicateContactWrapper> results =
            ContactDuplicateChecker.findDuplicates('', '', 'john@example.com');

        System.assertEquals(1, results.size(), 'Should return one match by email');
        System.assertEquals('Email', results[0].matchField);
        System.assertEquals('john@example.com', results[0].contact.Email);
    }

    @isTest
    static void testFindDuplicatesByMobilePhone() {
        List<ContactDuplicateChecker.DuplicateContactWrapper> results =
            ContactDuplicateChecker.findDuplicates('', '5551112222', '');

        System.assertEquals(1, results.size(), 'Should return one match by mobile phone');
        System.assertEquals('MobilePhone', results[0].matchField);
        System.assertEquals('5551112222', results[0].contact.MobilePhone);
    }

    @isTest
    static void testFindDuplicatesByPhone() {
        List<ContactDuplicateChecker.DuplicateContactWrapper> results =
            ContactDuplicateChecker.findDuplicates('0987654321', '', '');

        System.assertEquals(1, results.size(), 'Should return one match by phone');
        System.assertEquals('Phone', results[0].matchField);
        System.assertEquals('0987654321', results[0].contact.Phone);
    }

    @isTest
    static void testNoDuplicates() {
        List<ContactDuplicateChecker.DuplicateContactWrapper> results =
            ContactDuplicateChecker.findDuplicates('0000000000', '1111111111', 'nomatch@example.com');

        System.assertEquals(0, results.size(), 'Should return no matches');
    }

    @isTest
    static void testMultipleMatches() {
        // Matching by both Email and Phone
        List<Contact> contacts = [
            SELECT Id, Email, Phone FROM Contact WHERE Email = 'jane@example.com' OR Phone = '2223334444'
        ];
        System.assertEquals(1, contacts.size(), 'Jane should exist in test data');

        List<ContactDuplicateChecker.DuplicateContactWrapper> results =
            ContactDuplicateChecker.findDuplicates('2223334444', '', 'jane@example.com');

        System.assert(results.size() >= 1, 'Should return at least one match');
        Set<String> matchFields = new Set<String>();
        for (ContactDuplicateChecker.DuplicateContactWrapper wrap : results) {
            matchFields.add(wrap.matchField);
        }
        System.assert(matchFields.contains('Email') || matchFields.contains('Phone'),
            'Should detect duplicate on Email and/or Phone');
    }
}