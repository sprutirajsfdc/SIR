/**
* @File Name : listingfile.cls
* @Description :
* @Author :
* @Last Modified By :
* @Last Modified On : May 2, 2025
* @Modification Log :
*==============================================================================
* Ver | Date | Author | Modification
*==============================================================================
* 1.0 | May 2, 2025 |   | Initial Version
**/

public with sharing class ListingFile {
    @AuraEnabled(cacheable=true)
    public static String getListingThumbnail(Id listingId) {
        try {
            List<ContentDocumentLink> links = [
                SELECT ContentDocument.LatestPublishedVersionId,
                       ContentDocument.CreatedDate
                FROM ContentDocumentLink
                WHERE LinkedEntityId = :listingId
                 ORDER BY ContentDocument.CreatedDate DESC
            ];

            if (!links.isEmpty()) {
                return '/sfc/servlet.shepherd/version/download/' +
                    links[0].ContentDocument.LatestPublishedVersionId;
            }
            return null;
        } catch (Exception e) {
            throw new AuraHandledException('Error fetching listing thumbnail: ' + e.getMessage());
        }
    }
   @AuraEnabled(cacheable=true)
public static List<String> getListingImages(Id listingId) {
    try {
        List<ContentDocumentLink> links = [
            SELECT ContentDocument.LatestPublishedVersionId
            FROM ContentDocumentLink
            WHERE LinkedEntityId = :listingId
            ORDER BY ContentDocument.CreatedDate DESC
        ];

        List<String> imageUrls = new List<String>();

        for (ContentDocumentLink link : links) {
            String versionId = link.ContentDocument.LatestPublishedVersionId;
            String imageUrl = '/sfc/servlet.shepherd/version/renditionDownload?rendition=THUMB720BY480&versionId=' + versionId;
            imageUrls.add(imageUrl);
        }

        return imageUrls;
    } catch (Exception e) {
        throw new AuraHandledException('Error fetching listing images: ' + e.getMessage());
    }
}

}