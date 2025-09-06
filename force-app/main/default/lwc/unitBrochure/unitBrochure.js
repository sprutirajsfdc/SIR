import { LightningElement, api, wire } from 'lwc';
import getUnitWithImages from '@salesforce/apex/UnitBrochureController.getUnitWithImages';
import { loadScript } from 'lightning/platformResourceLoader';
import jsPDF from '@salesforce/resourceUrl/jsPDF';
import { CurrentPageReference } from 'lightning/navigation';

export default class UnitBrochure extends LightningElement {
    @api recordId;
    unit;
    imageUrls = [];
    jsPdfInitialized = false;
    heroImage;
    otherImages = [];
    isLoading = true; // State to control spinner visibility

     renderedCallback() {
    if (this.jsPdfInitialized) return;

    this.jsPdfInitialized = true;

    loadScript(this, jsPDF)
        .then(() => {
             const { jsPDF } = window.jspdf;
              this.jsPDFInstance = jsPDF;
            console.log('jsPDF loaded successfully!');
        })
        .catch(error => {
            console.error('Error loading jsPDF:', error);
        });
}


    // Get unit data and images using wire service
    @wire(getUnitWithImages, { unitId: '$recordId' })
    wiredUnit({ data, error }) {
        if (data) {
            this.unit = data.unit;
            if (data.imageUrls && data.imageUrls.length > 0) {
                this.heroImage = data.imageUrls[0];
                this.otherImages = data.imageUrls.slice(1);
            }
            this.isLoading = false; // Data is ready, hide the spinner
        } else if (error) {
            console.error('Apex Error:', error);
            this.isLoading = false; // Even if there’s an error, stop the spinner
        }
    }

    // Generate PDF using jsPDF
   async generatePDF() {
    console.log('Generating PDF...');

    if (typeof window.jspdf === 'undefined') {
        console.error('jsPDF not loaded!');
        return;
    }

    const doc = new window.jspdf.jsPDF('p', 'mm', 'a4');
    let y = 10;

    // 1️⃣ Logo (Top Center)
    const logoUrl = 'https://my-dubai-real-estate.s3.eu-north-1.amazonaws.com/Dubai_SIR_Horz_BLU+(2).jpg';
    try {
        const logoBase64 = await this.convertImageToBase64(logoUrl);
        doc.addImage(logoBase64, 'JPEG', 70, y, 70, 20);
        y += 25;
    } catch (err) {
        console.warn('Logo failed to load', err);
    }

    // 2️⃣ Title (Centered)
    doc.setFont('helvetica', 'bold');
    doc.setFontSize(16);
    doc.text(this.unit.CD_Title__c || 'Unit Title', 105, y, { align: 'center' });
    y += 10;

    // 3️⃣ Hero Image
    if (this.heroImage) {
        try {
            const base64Hero = await this.convertImageToBase64(this.heroImage);
            doc.addImage(base64Hero, 'JPEG', 10, y, 190, 70);
            y += 80;
        } catch (err) {
            console.warn('Hero image failed:', err);
        }
    }

    // 4️⃣ Unit Info (Left/Right layout)
    doc.setFontSize(12);
    doc.setFont('helvetica', 'normal');

    // Left Info block
    const leftX = 15;
    const rightX = 105;
    let infoY = y;

    const leftInfo = [
        `Price: AED ${this.unit.CD_Sales_Price__c || 'N/A'}`,
        `Internal Area: ${this.unit.Internal_Area__c || 'N/A'} sq ft`,
        `External Area: ${this.unit.Balcony_Area__c || 'N/A'} sq ft`,
        `Total Area: ${this.unit.Total_Area__c || 'N/A'} sq ft`,
        `Location: ${this.unit.CD_Area__c || 'N/A'}`,
        `Bedrooms: ${this.unit.CD_Bedrooms__c || 'N/A'}`,
        `Bathrooms: ${this.unit.CD_Bathrooms_US__c || 'N/A'}`
    ];

    leftInfo.forEach((line, i) => {
        doc.text(line, leftX, infoY + (i * 7));
    });

    // Right Info block (Description)
    doc.setFont('helvetica', 'bold');
    doc.text('Description:', rightX, infoY);
    doc.setFont('helvetica', 'normal');

    const desc = this.unit.CD_Description_pb__c || '';
    const wrappedDesc = doc.splitTextToSize(desc, 90);
    doc.text(wrappedDesc, rightX, infoY + 7);

    y = Math.max(infoY + leftInfo.length * 7, infoY + wrappedDesc.length * 7) + 10;

    // 5️⃣ Gallery Section
    if (this.otherImages.length > 0) {
        doc.setFont('helvetica', 'bold');
        doc.text('Gallery:', 15, y);
        y += 7;

        let x = 15;
        let imgSize = 40;
        let count = 0;

        for (let imgUrl of this.otherImages) {
            try {
                const base64Img = await this.convertImageToBase64(imgUrl);
                doc.addImage(base64Img, 'JPEG', x, y, imgSize, imgSize);
                x += imgSize + 5;
                count++;

                if (count % 4 === 0) {
                    x = 15;
                    y += imgSize + 5;
                }
            } catch (err) {
                console.warn('Gallery image failed:', err);
            }
        }

        y += imgSize + 10;
    }

    // 6️⃣ Footer
    doc.setFontSize(10);
    doc.setTextColor(150);
    doc.text('© 2025 Real Estate Company. All rights reserved.', 105, 285, { align: 'center' });

    // ✅ Save PDF
    doc.save(`${this.unit.CD_Title__c || 'Unit'}_Brochure.pdf`);
}




    // Convert image to base64 for PDF generation
  convertImageToBase64(url) {
    return new Promise((resolve, reject) => {
        const img = new Image();
        img.setAttribute('crossOrigin', 'Anonymous'); // Use setAttribute
        img.onload = () => {
            const canvas = document.createElement('canvas');
            canvas.width = img.width;
            canvas.height = img.height;
            const ctx = canvas.getContext('2d');
            ctx.drawImage(img, 0, 0);
            try {
                const base64 = canvas.toDataURL('image/jpeg');
                resolve(base64);
            } catch (e) {
                reject(e);
            }
        };
        img.onerror = (err) => {
            console.error('❌ Failed to load image for PDF:', url);
            reject('Image load error');
        };
        img.src = url + (url.includes('?') ? '&' : '?') + 'cacheBust=' + Date.now(); // avoid caching issues
    });
}


     loadUnitData() {
        if (this.recordId) {
            this.isLoading = true;
            // Call Apex method to get the unit data
            getUnitWithImages({ unitId: this.recordId })
                .then((result) => {
                    this.unit = result.unit;
                    this.isLoading = false;
                })
                .catch((error) => {
                    console.error('Error loading unit data:', error);
                    this.isLoading = false;
                });
        }
    }

    // Get current page parameters (recordId)
    @wire(CurrentPageReference)
getStateParameters(currentPageReference) {
    if (currentPageReference && currentPageReference.state.c__recordId) {
        this.recordId = currentPageReference.state.c__recordId;
    }
}


    // Check if unit data is ready before rendering content or showing spinner
    get isDataReady() {
        return this.unit && !this.isLoading;
    }
}