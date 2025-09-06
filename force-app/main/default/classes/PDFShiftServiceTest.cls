/**
* @File Name : PDFShiftServiceTest.cls
* @Description :
* @Author :
* @Last Modified By :
* @Last Modified On : August 17, 2025
* @Modification Log :
*==============================================================================
* Ver | Date | Author | Modification
*==============================================================================
* 1.0 | August 17, 2025 |   | Initial Version
**/

@isTest
public class PDFShiftServiceTest {

    // Mock implementation for the HTTP response
    public class PDFShiftMock implements HttpCalloutMock {
        public HTTPResponse respond(HTTPRequest req) {
            HttpResponse res = new HttpResponse();
            res.setHeader('Content-Type', 'application/json');
            res.setBody('{"url": "https://pdfshift.io/fakefile.pdf"}');
            res.setStatusCode(200);
            return res;
        }
    }

    @isTest
    static void testGeneratePdf_Success() {
        // Set mock response
        Test.setMock(HttpCalloutMock.class, new PDFShiftMock());

        String htmlContent = '<html><body><h1>Test PDF</h1></body></html>';
        String fileName = 'TestDocument.pdf';

        Test.startTest();
        String result = PDFShiftService.generatePdf(htmlContent, fileName);
        Test.stopTest();

        System.assert(result.startsWith('Success: '), 'Expected success response');
        System.assert(result.contains('https://pdfshift.io/fakefile.pdf'), 'Expected mock PDF URL');
    }

    @isTest
    static void testGeneratePdf_EmptyHtml() {
        String result = PDFShiftService.generatePdf('', 'EmptyTest.pdf');
        System.assertEquals('Error: HTML content is empty.', result, 'Should return error for empty content');
    }

    @isTest
    static void testGeneratePdf_WithoutFilename() {
        Test.setMock(HttpCalloutMock.class, new PDFShiftMock());

        String htmlContent = '<html><body><h1>No Filename</h1></body></html>';
        String result = PDFShiftService.generatePdf(htmlContent, '');

        System.assert(result.startsWith('Success: '), 'Expected success response even without filename');
    }

    @isTest
    static void testGeneratePdf_InvalidFileNameCharacters() {
        Test.setMock(HttpCalloutMock.class, new PDFShiftMock());

        String htmlContent = '<html><body><h1>Unsafe Filename</h1></body></html>';
        String unsafeFileName = 'inva*lid:na"me.pdf';

        Test.startTest();
        String result = PDFShiftService.generatePdf(htmlContent, unsafeFileName);
        Test.stopTest();

        System.assert(result.startsWith('Success: '), 'Should succeed with cleaned filename');
    }
}