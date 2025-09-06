@isTest
public class ContactFieldTrackingTest {
    @isTest
    public static void testmain(){
        //test data create 
        Account acc = New Account();
        acc.Name='Test data';
        insert acc;
        
        Contact con = New Contact();
        con.LastName='Test lastname';
        con.Phone='9999999';
        insert con;
        con.Phone='111111';
        update con;
    }

}