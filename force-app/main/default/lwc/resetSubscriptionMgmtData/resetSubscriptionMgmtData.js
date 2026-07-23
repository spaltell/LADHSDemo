import { LightningElement, wire } from 'lwc';
import { ShowToastEvent } from 'lightning/platformShowToastEvent';
import executeMethod from '@salesforce/apex/resetSubscriptionMgmt.run';


export default class UseCaseSelector extends LightningElement {

    handleButtonClick() {
        executeMethod()
            .then((result) => {
                // Handle the result if needed
                this.showToast('Success', 'Success!', 'success');
            })
            .catch((error) => {
                // Show an error toast notification with the error message
                let errorMessage = 'An error occurred while executing the Apex method.';
                if (error.message) {
                    errorMessage += ' Error Message: ' + error.message;
                }
                this.showToast('Error', errorMessage, 'error');
            });
    }

    showToast(title, message, variant) {
        const toastEvent = new ShowToastEvent({
            title: title,
            message: message,
            variant: variant,
        });
        this.dispatchEvent(toastEvent);
    }
}