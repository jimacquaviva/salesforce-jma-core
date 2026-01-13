({
	handleClick : function(component, event, helper) {
        $A.get("e.force:closeQuickAction").fire();
	},
    destroyDockedPopup : function(cmp,event,helper){
        $A.get("e.force:closeQuickAction").fire();
    }
})