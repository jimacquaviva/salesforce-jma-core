({
    handleClick : function(cmp, event, helper) { 

        //highlight the component with a red dot when you load contacts
        var utilityAPI = cmp.find("UtilityBarEx");
        //utilityAPI.setUtilityHighlighted({highlighted:true});        
        // Retrieve contacts during component initialization
        //helper.loadContacts(cmp);   
        //
        var utilInfo = utilityAPI.getAllUtilityInfo().then(function(response) {
            for(var idx=0,len=response.length;idx<len;idx++)
            {
                console.log(response[idx]);
            }
       })
        .catch(function(error) {
            console.log(error);
        });
    },
    handleScreenPop : function(cmp, event, helper) {
        // debugger;
        var sParams = JSON.stringify(event.getParams());
        var params = JSON.parse(sParams);
        cmp.set("v.eventResponse", sParams);

        // var url = "/apex/vlocity_ins__OmniScriptUniversalPage?OmniScriptType=VerificationLauncher&OmniScriptSubType=AuthenticateCaller&OmniScriptLang=English&PrefillDataRaptorBundle=&scriptMode=vertical&layout=lightning"
        // url += "&subscriberId=" + params.subscriberId;
        // url += "&providerId=" + params.providerId;
        // url += "&providerTaxId=" + params.providerTaxId;
        // url += "&groupNum=" + params.groupNumber;
        // url += "&agentId=" + params.agentId;
        // url += "&callerType=" + params.callerType;

        // var iFrame = document.getElementById("CallAuth");
        // iFrame.src = url;

        var utilityAPI = cmp.find("UtilityBarEx");
        var utilInfo = utilityAPI.openUtility().then(function(response) {

       })
        .catch(function(error) {
            console.log(error);
        });
    },
    
    handleRecordUpdated: function(cmp, event, helper) {
        //Handle Record Changes
    },

    // Invokes the subscribe method on the empApi component
    subscribe : function(cmp, event, helper) {
        // Get the empApi component
        const empApi = cmp.find('empApi');
        // Get the channel from the input box
        const channel = cmp.find('channel').get('v.value'); // /data/TaskChangeEvent
        // Replay option to get new events
        const replayId = -1;
        
        debugger;

        // Subscribe to an event
        empApi.subscribe(channel, replayId, $A.getCallback(eventReceived => {
            // Process event (this is called each time we receive an event)
            // console.log('Received event ', JSON.stringify(eventReceived));
            
        }))
        .then(subscription => {
            // Subscription response received.
            // We haven't received an event yet.
            // console.log('Subscription request sent to: ', subscription.channel);
            // Save subscription to unsubscribe later
            cmp.set('v.subscription', subscription);
        });
    },

    // Invokes the unsubscribe method on the empApi component
    unsubscribe : function(cmp, event, helper) {
        // Get the empApi component
        const empApi = cmp.find('empApi');
        // Get the subscription that we saved when subscribing
        const subscription = cmp.get('v.subscription');

        // Unsubscribe from event
        empApi.unsubscribe(subscription, $A.getCallback(unsubscribed => {
          // Confirm that we have unsubscribed from the event channel
          console.log('Unsubscribed from channel '+ unsubscribed.subscription);
          cmp.set('v.subscription', null);
        }));
        },
        doInit: function(cmp, event, helper) {

            // console.log('Verification launcher started '); 
            cmp.set("v.isDisplayOS",false);
            cmp.set("v.isDisplayOS",true);
            let JsonString={};
            JsonString.uuid='';
            JsonString.isPageLoading=false;
            cmp.set("v.prefill",JsonString);
            // cmp.set("v.isDisplayOS",true);
            
            // helper.refreshPage(cmp, helper);
            cmp.set('v.loaded', false);

            
                 
              
        },closeUtility :function(component, event, helper) {

            console.log('Closing the Utility Bar');
            component.set("v.isDisplayOS",false);
            component.set("v.isDisplayOS",true);
            let JsonString={};
            JsonString.uuid='';
            component.set("v.prefill",JsonString);
            var utilityAPI = component.find("UtilityBarEx");
             utilityAPI.disableUtilityPopOut({
                disabled: true,
                disabledText: "Pop-out is disabled"
            });

            utilityAPI.minimizeUtility();
            component.set('v.loaded', false);
        },

        openSpinner : function(component, event, helper) {

            component.set('v.loaded', true);
        }

        
})