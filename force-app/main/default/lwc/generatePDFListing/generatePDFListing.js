import { LightningElement, api, track } from 'lwc';
import { ShowToastEvent } from 'lightning/platformShowToastEvent';
import getListing from '@salesforce/apex/ListingMediaController.getListing';
import getMedia from '@salesforce/apex/ListingMediaController.getMedia';
import generatePdf from '@salesforce/apex/PDFShiftService.generatePdf';

export default class GeneratePDF extends LightningElement {
    // @api recordId;
    @track listing = {};
    @track media = [];
    isLoading = false;
 

    mainImageUrl = '';
    mediaImage1 = '';
    mediaImage2 = '';
    mediaImage3 = '';
    mediaImage4 = '';
    mediaImage5 = '';
    mediaImage6 = '';
    mediaImage7 = '';
    mediaImage8 = '';
    mediaImage9 = '';
    mediaImage10 = '';

    connectedCallback() {
    if (this.recordId) {
        this.fetchData();
    }
}


  @api
    set recordId(value) {
        this._recordId = value;
        if (this._recordId) {
            this.fetchData();
        }
    }

    get recordId() {
        return this._recordId;
    }

    async fetchData() {
        this.isLoading = true;
        try {
            const [listingData, mediaData] = await Promise.all([
                getListing({ listingId: this._recordId }),
                getMedia({ listingId: this._recordId })
            ]);

            this.listing = listingData || {};
            this.media = mediaData || [];

            if (this.media.length > 0) {
                this.mainImageUrl = this.media[0]?.Public_URL__c || '';
                [
                    this.mediaImage1, this.mediaImage2, this.mediaImage3, this.mediaImage4,
                    this.mediaImage5, this.mediaImage6, this.mediaImage7, this.mediaImage8,
                    this.mediaImage9, this.mediaImage10
                ] = this.media.slice(1, 11).map(m => m?.Public_URL__c || '');
            }
        } catch (error) {
            this.showError('Failed to load listing data', error);
        } finally {
            this.isLoading = false;
        }
    }


 async generatePDF() {
  this.isLoading = true;
  try {
    const sanitizeText = (text) => {
      const div = document.createElement('div');
      div.textContent = text || '';
      return div.innerHTML;
    };

    const htmlContent = `
<!DOCTYPE html>
<html lang="en">
<head>
<meta charset="UTF-8" />
<title>${sanitizeText(this.listing?.Name || 'Property Brochure')}</title>
<style>
  /* Use fallback fonts for better PDF compatibility */
  body {
    margin: 0; padding: 0;
    font-family: Georgia, serif;
  }
  h1, h2, h3 {
    font-family: Georgia, serif;
    margin: 0;
  }
  p {
    margin: 0;
  }
</style>
</head>
<body>
  <div class="brochure-content" id="pdf-content" style="width:794px; margin:auto; font-family:Georgia, serif;">

    <!-- Page 1 -->
    <section style="width:100%; padding:0; margin:0;">
      <section style="position:relative; display:flex; align-items:center; justify-content:center; width:100%; height:422px; background-color:#002349;">
        <h1 style="font-size:24px; color:white;">${sanitizeText(this.listing?.Name || '')}</h1>
        <div style="position:absolute; bottom:40px; left:50%; transform: translateX(-50%);">
          <img src="https://ksamedia.s3.eu-north-1.amazonaws.com/Listing_s3/LogoImage.png" style="width:150px;" />
        </div>
      </section>

      <section style="position:relative; margin-top:10px;">
        <img src="${this.mainImageUrl}" style="width:100%; height:250px; object-fit:cover;" alt="Main Property Image" />
        <div style="position:absolute; top:0; width:100%; height:250px; background:linear-gradient(to top, rgba(0,35,73,0.8), rgba(0,35,73,0.4)); display:flex; flex-direction:column; align-items:center; justify-content:center; text-align:center; padding: 0 20px;">
          <h2 style="color:white; font-size:18px;">${sanitizeText(this.listing.gsir_property_finder_title__c)}</h2>
          <p style="font-size:10px; color:rgba(255,255,255,0.8);">${sanitizeText(this.listing.Description__c)}</p>
        </div>
      </section>

      <section style="width:100%; display:flex; flex-direction:column; align-items:center; text-align:center; gap:20px; padding:40px 20px 20px;">
        <h2 style="font-size:18px;">${sanitizeText(this.listing.gsir_property_finder_title__c)}</h2>
        <p style="font-size:10px; max-width:600px; margin:0 auto;">${sanitizeText(this.listing.Website_Description__c)}</p>
        <div style="display:grid; grid-template-columns:1fr 1fr; gap:16px; max-width:600px; margin-top:20px;">
          <img src="${this.mediaImage1}" style="object-fit:cover; width:100%; height:200px; border-radius:8px;" />
          <img src="${this.mediaImage2}" style="object-fit:cover; width:100%; height:200px; border-radius:8px;" />
        </div>
      </section>
    </section>

    <!-- Page 2 -->
    <section style="width:100%; padding:32px; background-color:#002349; color:white;">
      <section style="display:grid; grid-template-columns:1fr 1fr; gap:16px; max-width:740px; margin:auto;">
        <div style="display:flex; flex-direction:column; align-items:center; text-align:center; gap:20px;">
          <h3 style="font-size:18px;">${sanitizeText(this.listing.gsir_property_finder_title__c)}</h3>
          <p style="font-size:10px;">${sanitizeText(this.listing.Highlight_Description__c)}</p>
        </div>
        <img src="${this.mediaImage3}" style="object-fit:cover; width:100%; height:250px; border-radius:8px;" />
      </section>

      <section style="margin-top:16px; max-width:740px; margin-left:auto; margin-right:auto;">
        <img src="${this.mediaImage4}" style="width:100%; height:250px; object-fit:cover; border-radius:8px;" />
      </section>

      <section style="display:grid; grid-template-columns:1fr 1fr; gap:16px; margin-top:16px; max-width:740px; margin:auto;">
        <img src="${this.mediaImage5}" style="object-fit:cover; width:100%; height:250px; border-radius:8px;" />
        <div style="display:flex; flex-direction:column; justify-content:center; align-items:center; text-align:center; gap:16px;">
          <div>
            <div style="font-size:20px;">£${sanitizeText(this.listing.os_ListingPrice_pb__c)}</div>
            <div style="font-size:10px;">PRICE</div>
          </div>
          <div>
            <div style="font-size:20px;">${sanitizeText(this.listing.os_TotalArea_pb__c)} sqft</div>
            <div style="font-size:10px;">SIZE</div>
          </div>
          <div>
            <div style="font-size:20px;">${sanitizeText(this.listing.Bedrooms__c)}</div>
            <div style="font-size:10px;">BEDROOMS</div>
          </div>
          <div>
            <div style="font-size:20px;">${sanitizeText(this.listing.Bathrooms__c)}</div>
            <div style="font-size:10px;">BATHROOMS</div>
          </div>
        </div>
      </section>

      <section style="margin-top:16px; max-width:740px; margin-left:auto; margin-right:auto;">
        <img src="${this.mediaImage7}" style="width:100%; height:250px; object-fit:cover; border-radius:8px;" alt="Property Image" />
      </section>
    </section>

    <!-- Page 3 -->
    <section style="width:100%; padding:32px;">
      <section style="display:grid; grid-template-columns:1fr 1fr; gap:16px; max-width:740px; margin:auto;">
        <img src="${this.mediaImage7}" style="object-fit:cover; width:100%; height:500px; grid-column:span 2; border-radius:8px;" />
        <img src="${this.mediaImage8}" style="object-fit:cover; width:100%; height:250px; border-radius:8px;" />
        <img src="${this.mediaImage9}" style="object-fit:cover; width:100%; height:250px; border-radius:8px;" />
        <img src="${this.mediaImage10}" style="object-fit:cover; width:100%; height:250px; grid-column:span 2; border-radius:8px;" />
      </section>
    </section>

    <!-- Page 4 (Agent Info + Logo) -->
    <section style="width:100%; padding:40px 20px; display:flex; flex-direction:column; align-items:center; gap:60px;">
      <div style="width:150px;">
        <img src="https://ksa-real-estate-feed.s3.eu-north-1.amazonaws.com/saudi.png" style="width:100%;" />
      </div>

      <!-- Agent 1 -->
      <section style="width:500px; background:#002349; color:white; padding:20px; display:flex; border-radius:8px; gap:20px;">
        <div style="width:250px; height:400px; background:#D9D9D9; border-radius:8px;"></div>
        <div style="flex:1; display:flex; gap:20px;">
          <img src="https://ksamedia.s3.eu-north-1.amazonaws.com/James_Gubbins.jpg" alt="James Gubbins" style="width:150px; height:250px; object-fit:cover; border-radius:8px;" />
          <div style="display:flex; flex-direction:column; justify-content:space-between; text-align:center;">
            <div>
              <div style="font-size:20px;">James Gubbins</div>
              <div style="font-size:10px;">Senior Director - Sales</div>
            </div>
            <div>
              <div style="font-size:8px;">PHONE</div>
              <div style="font-size:10px;">+44 2045867135</div>
              <div style="margin-top:10px; font-size:8px;">EMAIL</div>
              <div style="font-size:10px;">jgpf@sothebysrealty.co.uk</div>
            </div>
          </div>
        </div>
      </section>

      <!-- Agent 2 -->
      <section style="width:500px; background:#002349; color:white; padding:20px; display:flex; border-radius:8px; gap:20px;">
        <div style="width:250px; height:400px; background:#D9D9D9; border-radius:8px;"></div>
        <div style="flex:1; display:flex; gap:20px;">
          <img src="https://ksamedia.s3.eu-north-1.amazonaws.com/Becky_Fatemi_UK.jpg" alt="Ben Robson" style="width:150px; height:250px; object-fit:cover; border-radius:8px;" />
          <div style="display:flex; flex-direction:column; justify-content:space-between; text-align:center;">
            <div>
              <div style="font-size:20px;">Ben Robson</div>
              <div style="font-size:10px;">Director - Sales</div>
            </div>
            <div>
              <div style="font-size:8px;">PHONE</div>
              <div style="font-size:10px;">+44 2045867134</div>
              <div style="margin-top:10px; font-size:8px;">EMAIL</div>
              <div style="font-size:10px;">brpf@sothebysrealty.co.uk</div>
            </div>
          </div>
        </div>
      </section>
    </section>
  </div>
</body>
</html>
    `;

    const result = await generatePdf({ htmlContent, fileName: this.generateSafeFileName() });

    if (result && result.startsWith('Success:')) {
      const pdfUrl = result.replace('Success: ', '');
      window.open(pdfUrl, '_blank');
      this.showToast('Success', 'PDF generated successfully.', 'success');
    } else {
      throw new Error(result || 'Unexpected response');
    }
  } catch (error) {
    this.showError('PDF generation failed', error);
  } finally {
    this.isLoading = false;
  }
}





generateSafeFileName() {
    const base = this.listing?.Name || 'ListingPDF';
    const sanitized = base.replace(/[^A-Za-z0-9_-]/g, '_');
    const timestamp = Date.now();
    let finalName = `${sanitized}_${timestamp}`;

    if (finalName.length < 7) {
        finalName += '_1234567';
    }

    if (!finalName.toLowerCase().endsWith('.pdf')) {
        finalName += '.pdf';
    }

    return finalName;
}




    prepareHtmlContent() {
        const listing = this.listing;

        const formatImageUrl = (url) => {
            if (!url) return '';
            return url.startsWith('http') ? url : `https://${url}`;
        };

        const sanitizeText = (text) => {
            const div = document.createElement('div');
            div.textContent = text || '';
            return div.innerHTML;
        };

        return `
<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8">
    <title>${sanitizeText(listing.Name || 'Property Brochure')}</title>
    <style>
        body {
            font-family: Arial, sans-serif;
            color: #000;
            margin: 0;
            padding: 0;
        }
        h1, h2, h3 {
            text-align: center;
        }
        .section {
            padding: 30px;
            page-break-after: always;
        }
        .image-grid {
            display: flex;
            flex-wrap: wrap;
            justify-content: center;
            gap: 10px;
        }
        .image-grid img {
            width: 45%;
            height: auto;
            object-fit: cover;
        }
        .main-image {
            width: 100%;
            height: 300px;
            object-fit: cover;
            display: block;
            margin-bottom: 20px;
        }
        .logo {
            width: 150px;
            margin: 0 auto 20px auto;
            display: block;
        }
    </style>
</head>
<body>

    <div class="section" style="background-color: #002349; color: white;">
        <img src="https://ksa-real-estate-feed.s3.eu-north-1.amazonaws.com/saudi.png" class="logo" />
        <h1>${sanitizeText(listing.Name || 'Property Details')}</h1>
    </div>

    <div class="section">
        <img src="${formatImageUrl(this.mainImageUrl)}" alt="Main Image" class="main-image" onerror="this.style.display='none'" />
        <h2>${sanitizeText(listing.gsir_property_finder_title__c || '')}</h2>
        <p>${sanitizeText(listing.Description__c || '')}</p>
    </div>

    <div class="section">
        <h3>Property Details</h3>
        <p>${sanitizeText(listing.Website_Description__c || '')}</p>
        <div class="image-grid">
            ${this.media.slice(1, 11).map(img =>
                `<img src="${formatImageUrl(img.Public_URL__c)}" onerror="this.style.display='none'" />`
            ).join('')}
        </div>
    </div>

</body>
</html>
        `;
    }

    showToast(title, message, variant) {
        this.dispatchEvent(new ShowToastEvent({ title, message, variant }));
    }

    showError(message, error) {
        console.error(message, error);
        const errorMessage = error?.body?.message || error?.message || 'Unknown error';
        this.showToast('Error', `${message}: ${errorMessage}`, 'error');
    }
}