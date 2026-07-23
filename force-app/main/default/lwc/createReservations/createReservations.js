import { LightningElement, track, wire } from 'lwc';
import { ShowToastEvent } from 'lightning/platformShowToastEvent';
import executeMethod from '@salesforce/apex/CreateReservationsController.startCreateReservationsBatch';
import executedelete from '@salesforce/apex/CreateReservationsController.deleteReservations';




export default class CreateReservations extends LightningElement {
    @track selectedDate;
    @track selectedInteger;
    @track progressValue = 0; // Initialize progress value to 0


    // This method runs when the component is initialized
    connectedCallback() {
        // Get the current date in the format yyyy-MM-dd
        const today = new Date().toISOString().split('T')[0];

        // Calculate the date 15 days ago
        const fifteenDaysAgo = new Date();
        fifteenDaysAgo.setDate(fifteenDaysAgo.getDate() - 15);
        const fifteenDaysAgoFormatted = fifteenDaysAgo.toISOString().split('T')[0];

        // Assign the date 15 days ago to selectedDate
        this.selectedDate = fifteenDaysAgoFormatted;

        this.selectedInteger = 45;
    }

    handleDateChange(event) {
        this.selectedDate = new Date(event.target.value).toISOString().split('T')[0];
    }

    handleIntegerChange(event) {
        this.selectedInteger = parseInt(event.target.value, 10);

    }

    handleButtonClick() {
        executeMethod({ "startDateIn": this.selectedDate, "extraDaysIn": this.selectedInteger })
            .then((result) => {
                // Handle the result if needed
                this.showToast('Success', 'Reservations are being generated!', 'success');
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

    handleDeleteClick() {
        // Call the Apex method to delete reservations
        console.log("deleteMethod");
        executedelete()
            .then((result) => {
                this.showToast('Success', 'Reservations are being deleted!', 'success');
            })
            .catch((error) => {
                // Show an error toast notification with the error message
                let errorMessage = 'An error occurred while executing the Apex method.';
                if (error.message) {
                    errorMessage += ' Error Message: ' + error.message;
                }
                this.showToast('Error', errorMessage, 'error');
            });

        // Simulate progress for demonstration purposes (you can replace this with actual logic)
        this.progressValue = 10;
        setTimeout(() => {
            this.progressValue = 40;
        }, 1000);
        setTimeout(() => {
            this.progressValue = 80;
        }, 2000);
        setTimeout(() => {
            this.progressValue = 100;
        }, 3000);
    }

    showToast(title, message, variant) {
        const event = new ShowToastEvent({
            title: title,
            message: message,
            variant: variant,
        });
        this.dispatchEvent(event);
    }
}