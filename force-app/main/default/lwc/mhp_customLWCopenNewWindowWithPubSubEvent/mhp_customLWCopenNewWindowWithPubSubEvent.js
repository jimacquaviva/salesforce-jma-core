import {
    LightningElement,
    api
} from 'lwc';
import pubsub from "vlocity_ins/pubsub";
import {
    NavigationMixin
} from 'lightning/navigation';
import {
    OmniscriptActionCommonUtil
} from "vlocity_ins/omniscriptActionUtils";
import {
    ShowToastEvent
} from 'lightning/platformShowToastEvent';
export default class Mhp_customLWCopenNewWindowWithPubSubEvent extends NavigationMixin(LightningElement) {

    showSpinner = false;
    PaymentURL = '';

    @api
    get recordId() {
        return true;
    }

    set recordId(value) {
        try {
            this.getRecurringPaymentURL(value);
        } catch (error) {
            console.log('Something is Wrogn ---> ', error)
        }
    }
    connectedCallback() {

        try {
            //Calling a Method to Fetch Recurring Payment URL

            // this.getRecurringPaymentURL(this.recordId);

            // Calling a Method to Subscribe to pubsub Event
            this.registerPubSub();
        } catch (e) {}
    }

    // Method to Subscribe OpenNewWindow Pubsub channel and OpenNewWindowEvent Event
    registerPubSub() {

        try {

            this.handleEventObj = {
                OpenNewWindowEvent: this.handleEventAction.bind(this)
            };
            // Registering to Pubsub channel and when the Event is raised the handleEventObj Method will be executed To OPen Single Payment URL
            pubsub.register("OpenNewWindow", this.handleEventObj);

            this.handleEventObjRecurringPayment = {
                RecurringPaymentEvent: this.handleRecurringPaymentURL.bind(this)
            };
            // Registering to Pubsub channel and when the Event is raised the handleEventObjRecurringPayment Method will be executed To Open Recurring Payment URL
            pubsub.register("RecurringPayment", this.handleEventObjRecurringPayment);




        } catch {}
    }

    //  Method to Call New window for Recurring Payment URL.
    handleRecurringPaymentURL(actionObj, index, event) {
        this.NewWindow(this.PaymentURL)
        //Fetching Recurring Payment URL again. 
        this.getRecurringPaymentURL(actionObj.userAccountId);
    }

    //Method to fetch Recurring Payment URL
    async getRecurringPaymentURL(AccountId) {
        try {

            this.showSpinner = true;
            //Creating an Input to be sent to IP
            let input = {
                userAccountId: AccountId
            };

            // Creating new OmniscriptActionCommonUtil to call the IP
            let omniUtils = new OmniscriptActionCommonUtil();

            // Creating the required Parameters for calling an IP from the LWC
            const params = {
                input: JSON.stringify(input),
                sClassName: "vlocity_ins.IntegrationProcedureService",
                sMethodName: "mhpIP_recurringPayments",
                options: "{}"
            };

            let response = await omniUtils
                .executeAction(params, null, this, null, null);
            let recurringPaymentURL = JSON.parse(JSON.stringify(response.result.IPResult.sessionTransferUrl));
            if (recurringPaymentURL) {
                this.showSpinner = false;
                this.PaymentURL = recurringPaymentURL;
            }
            this.showSpinner = false;

        } catch (error) {
            this.showSpinner = false;
        }
    }

    //Method to Open URL in a New Window
    NewWindow(navUrl) {
        this.showSpinner = false;
        try {
            if (navUrl) {
                this[NavigationMixin.GenerateUrl]({
                    type: 'standard__webPage',
                    attributes: {
                        url: navUrl
                    }
                }).then(generatedUrl => {
                    window.open(generatedUrl, 'windowName', 'height=784,width=1366');
                });
            } else {
                const evt = new ShowToastEvent({
                    title: 'Error',
                    message: 'Billing Member Account Number is not found',
                    variant: 'error',
                    mode: 'dismissable'
                });
                this.dispatchEvent(evt);
            }
        } catch (error) {
            console.log('error display', JSON.stringify(error));
        }
    }

    //Method to Open New Window for Single Payment URL.
    handleEventAction(actionObj, index, event) {
        try {
            if (actionObj.url) {
                this.NewWindow(actionObj.url);
            }
        } catch {}
    }

    //Disconnected Callback Un registering the Events.
    disconnectedCallback() {
        try {
            // Calling a Method to UnSubscribe to pubsub Event
            this.unregisterEvents();
        } catch (e) {}
    }

    // Method to Unregister the pubsub.
    unregisterEvents() {

        try {
            pubsub.unregister("OpenNewWindow", this.handleEventObj);

            pubsub.unregister("RecurringPayment", this.handleEventObjRecurringPayment);
        } catch (e) {}
    }
}