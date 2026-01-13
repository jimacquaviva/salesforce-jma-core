({
    doInit: function (component, event, helper) {
        var InteractionId = component.get("v.customerId");
        var ANIVal = component.get("v.aniVal");
        var isDisplayErrorMessage = false;
        //alert('Customer Interaction Id --> ' + InteractionId);
        let JsonString = {};
        JsonString.interactionId = InteractionId;
        JsonString.ANI = ANIVal;
        if ((InteractionId == undefined && ANIVal == undefined) || (InteractionId == "" && ANIVal == "")) {
            JsonString.isDisplayErrorMessage = true;
        }
        /*if ((InteractionId == undefined && ANIVal != undefined) || (InteractionId == "" && ANIVal != "")) {
            JsonString.isDisplayErrorMessage = true;
        }*/ else {
            JsonString.isDisplayErrorMessage = false;
        }
        // JsonString.isPageLoading=false;
        component.set("v.prefill", JsonString);
        console.log("Prefill ---> ", JsonString);
    },
    closeUtility: function (component, event, helper) {

        console.log('Closing the Utility Bar');
        component.set("v.isDisplayOS", false);
        component.set("v.isDisplayOS", true);
        // var InteractionId = component.get("v.customerId");
        // var ANIVal = component.get("v.aniVal");
        // let JsonString = {};
        // JsonString.interactionId = InteractionId;
        // JsonString.ANI = ANIVal;
        // if ((InteractionId == undefined && ANIVal == undefined) || (InteractionId == "" && ANIVal == "")) {
        //     JsonString.isDisplayErrorMessage = true;
        // }
        // if ((InteractionId == undefined && ANIVal != undefined) || (InteractionId == "" && ANIVal != "")) {
        //     JsonString.isDisplayErrorMessage = false;
        // } else {
        //     JsonString.isDisplayErrorMessage = false;
        // }
        // // JsonString.isPageLoading=false;
        // component.set("v.prefill", JsonString);
        var utilityAPI = component.find("UtilityBarEx");
        utilityAPI.disableUtilityPopOut({
            disabled: true,
            disabledText: "Pop-out is disabled"
        });

        utilityAPI.minimizeUtility();
    }

})