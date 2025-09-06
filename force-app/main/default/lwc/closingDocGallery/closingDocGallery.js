import { LightningElement, api, track } from 'lwc';
import uploadFileToSalesforce from '@salesforce/apex/Closing_Doc_Uploader.uploadFile';
import getUploadedImages from '@salesforce/apex/Closing_Doc_Uploader.getUploadedImages';
import updateImageOrder from '@salesforce/apex/Closing_Doc_Uploader.updateImageOrder';
import { ShowToastEvent } from 'lightning/platformShowToastEvent';

export default class ClosingDocGallery extends LightningElement {
    @api recordId;
    @track images = [];
    draggedIndex = null;

    connectedCallback() {
        this.fetchImages();
    }

    fetchImages() {
        getUploadedImages({ recordId: this.recordId })
            .then(result => {
                this.images = result.map((file, index) => {
                    const url = file.Public_URL__c?.toLowerCase() || '';
                    const isPdf = url.endsWith('.pdf');
                    const isDoc = url.endsWith('.doc') || url.endsWith('.docx');
                    const isImage = !isPdf && !isDoc && (url.endsWith('.jpg') || url.endsWith('.jpeg') || url.endsWith('.png'));
                    return {
                        id: file.Id,
                        url: file.Public_URL__c,
                        name: file.Title || `File ${index + 1}`,
                        serialNumber: index + 1,
                        ispdf: isPdf,
                        isdoc: isDoc,
                        isimage: isImage
                    };
                });
            })
            .catch(error => {
                console.error('Error fetching images', error);
            });
    }

    handleFileChange(event) {
        const files = Array.from(event.target.files);

        files.forEach(file => {
            const reader = new FileReader();
            reader.readAsDataURL(file);
            reader.onload = () => {
                const base64 = reader.result.split(',')[1];

                const tempId = `temp-${Date.now()}`;
                const name = file.name;
                const lowerName = name.toLowerCase();
                const isPdf = lowerName.endsWith('.pdf');
                const isDoc = lowerName.endsWith('.doc') || lowerName.endsWith('.docx');
                const isImage = !isPdf && !isDoc && (lowerName.endsWith('.jpg') || lowerName.endsWith('.jpeg') || lowerName.endsWith('.png'));

                this.images.push({
                    id: tempId,
                    url: URL.createObjectURL(file),
                    name: name,
                    serialNumber: this.images.length + 1,
                    ispdf: isPdf,
                    isdoc: isDoc,
                    isimage: isImage
                });

                uploadFileToSalesforce({
                    fileName: name,
                    base64Data: base64,
                    recordId: this.recordId
                })
                    .then(() => {
                        this.showToast('Success', 'File uploaded successfully', 'success');
                        this.fetchImages(); // Refresh with actual IDs and URLs
                    })
                    .catch(error => {
                        console.error('Upload Error:', JSON.stringify(error));
                        this.showToast('Error', 'Failed to upload file: ' + (error.body?.message || 'Unknown Error'), 'error');
                        this.images = this.images.filter(img => img.id !== tempId);
                    });
            };
        });
    }

    handleDragStart(event) {
        this.draggedIndex = Number(event.currentTarget.dataset.index);
        event.dataTransfer.effectAllowed = 'move';
    }

    handleDrop(event) {
        event.preventDefault();
        const droppedIndex = Number(event.currentTarget.dataset.index);

        if (this.draggedIndex !== null && this.draggedIndex !== droppedIndex) {
            const updatedImages = [...this.images];
            const temp = updatedImages[this.draggedIndex];
            updatedImages[this.draggedIndex] = updatedImages[droppedIndex];
            updatedImages[droppedIndex] = temp;

            updatedImages.forEach((img, index) => {
                img.serialNumber = index + 1;
            });

            this.images = [...updatedImages];

            updateImageOrder({ mediaList: updatedImages })
                .then(() => this.showToast('Success', 'Order updated successfully', 'success'))
                .catch(error => {
                    this.showToast('Error', 'Failed to update order', 'error');
                });
        }
        this.draggedIndex = null;
    }

    allowDrop(event) {
        event.preventDefault();
    }

    showToast(title, message, variant) {
        this.dispatchEvent(new ShowToastEvent({ title, message, variant }));
    }
}