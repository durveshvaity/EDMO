import { LightningElement, api, wire } from 'lwc';

import getLatestScore from '@salesforce/apex/EnrollmentScoreController.getLatestScore';

export default class EnrollmentScoreCard extends LightningElement {

    @api recordId;
    scoreData;

    @wire(getLatestScore, { contactId: '$recordId' })

    wiredScore({ data, error }) {
        if (data) {
            this.scoreData = data;
        }
        if (error) {
            console.error(error);
        }
    }
}