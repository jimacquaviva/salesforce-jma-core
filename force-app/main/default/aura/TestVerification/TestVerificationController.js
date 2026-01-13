({
    doInit : function(component, event, helper) {
        var InteractionId = component.get("v.customerId");
        var ANIVal = component.get("v.aniVal");
        //alert('Customer Interaction Id --> ' + InteractionId);
        let JsonString={};
       JsonString.interactionId=InteractionId;
       JsonString.ANI=ANIVal;
       // JsonString.isPageLoading=false;
       component.set("v.prefill",JsonString);
       console.log("Prefill ---> ", JsonString);
    }
})