({
    afterRenderFunction: function (cmp, helper) {


        var userId = $A.get("$SObjectType.CurrentUser.Id");

        // console.log('User Id is ---->', userId);

        cmp.set("v.userId", userId);

        // cmp.find("recordLoader").reloadRecord (
        //     true,     // skip cache?
        //     $A.getCallback(function() {
        //         var rec = cmp.get("v.userRecord");
        //         var error = cmp.get("v.recordError");
        //         if(error || (rec === null)) {
        //             console.log("Error initializing record template: " + error);
        //         }
        //         else {
        //             console.log("Record template initialized: " + rec.apiName);
        //             console.log("Record template initialized: " , JSON.parse(rec));
        //         }
        //     })
        // );


        var utilityAPI = cmp.find("UtilityBarEx");
        var utilInfo = utilityAPI.disableUtilityPopOut({
                "disabled": true
            }).then(function (response) {
                //debugger;
            })
            .catch(function (error) {
                // console.log(error);
            });
        //cmp.set("v.isDisplayOS",true);

        const empApi = cmp.find('empApi');

        // Uncomment below line to enable debug logging (optional)
        empApi.setDebugFlag(true);

        // Register error listener and pass in the error handler function
        empApi.onError($A.getCallback(error => {
            // Error can be any type of error (subscribe, unsubscribe...)
            // console.error('EMP API error: ', JSON.stringify(error));
        }));

        // Get the channel from the input box
        const channel = "/data/vlocity_ins__CustomerInteraction__c__ChangeEvent";
        //const channel =  "/data/TaskChangeEvent";
        // Replay option to get new events
        const replayId = -1;


        //Calling an Apex Class
        // var action = cmp.get("c.checkForCustomPermission");
        // action.setParams({
        //     customPermissionName: 'Enable_Screenpop'
        // });
        // action.setCallback(this, function (response) {
        //     var state = response.getState();
        // if (state === "SUCCESS") {
        // console.log('Response from server is ********************************', response.getReturnValue());
        // cmp.set("v.isDisplayOS",false);

        // if (response.getReturnValue()) {
        // Subscribe to an event
        empApi.subscribe(channel, replayId, $A.getCallback(eventReceived => {

                // if (eventReceived.data.payload.OwnerId && eventReceived.data.payload.OwnerId == cmp.get("v.userId")) {
                //     cmp.set("v.isDisplayOS", false);
                // }
                // Process event (this is called each time we receive an event)
                // console.log('Received event ', JSON.stringify(eventReceived));
                helper.processTaskEvent(cmp, eventReceived.data.payload, helper);
            }))
            .then(subscription => {
                // Subscription response received.
                // We haven't received an event yet.
                //    console.log('Subscription request sent to: ', subscription.channel);
                //    console.log('Inside the Helper Block');
                //    // Save subscription to unsubscribe later
                // //   cmp.set("v.isDisplayOS",false);
                //     cmp.set("v.isDisplayOS",true);
                //     let JsonString={};
                //     JsonString.uuid='908754567896754';
                //     cmp.set("v.prefill",JsonString);
                cmp.set('v.subscription', subscription);
            });
        // }
        // }
        // });
        // $A.enqueueAction(action);
    },
    processTaskEvent: function (cmp, data, helper) {
        //debugger;
        // if(data.OwnerId && data.OwnerId==cmp.get("v.userId"))
        // {
        //We have a task update for current user
        // if(data.UUI__c)
        // {
        //We have a task event with a UUID so this is a call
        helper.handleScreenPop(cmp, helper, data.UUI__c);
        // }
        // }

    },
    handleScreenPop: function (cmp, helper, uuid) {
        // var url = "/apex/vlocity_ins__OmniScriptUniversalPage?OmniScriptType=VerificationLauncher&OmniScriptSubType=AuthenticateCaller&OmniScriptLang=English&PrefillDataRaptorBundle=&scriptMode=vertical&layout=lightning"
        /*url += "&subscriberId=" + params.subscriberId;
        url += "&providerId=" + params.providerId;
        url += "&providerTaxId=" + params.providerTaxId;
        url += "&groupNum=" + params.groupNumber;
        url += "&agentId=" + params.agentId;
        url += "&callerType=" + params.callerType;*/

        // url += "&uuid=" + uuid;

        // var iFrame = document.getElementById("CallAuth");
        // iFrame.src = url;

        let JsonString = {};
        JsonString.uuid = uuid;
        cmp.set("v.prefill", JsonString);

        var utilityAPI = cmp.find("UtilityBarEx");
        var utilInfo = utilityAPI.openUtility().then(function (response) {

                cmp.set("v.isDisplayOS", true);

            })
            .catch(function (error) {
                console.log(error);
            });
    },
    refreshPage: function (cmp, helper) {
        console.log('Closing the Utility Bar');
        cmp.set("v.isDisplayOS", false);
        cmp.set("v.isDisplayOS", true);
        let JsonString1 = {};
        JsonString1.uuid = '';
        cmp.set("v.prefill", JsonString1);
        var utilityAPI = cmp.find("UtilityBarEx");
        utilityAPI.disableUtilityPopOut({
            disabled: true,
            disabledText: "Pop-out is disabled"
        });

        utilityAPI.minimizeUtility();
    }
})