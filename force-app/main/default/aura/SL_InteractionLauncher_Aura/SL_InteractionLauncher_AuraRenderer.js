({
	afterRender: function (cmp, helper) {
    	this.superAfterRender();
    	helper.afterRenderFunction(cmp, helper);
	}
})