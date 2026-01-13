({
  invoke: function (component, event, helper) {
    const record = component.get("v.caseId");
    let redirect = $A.get("e.force:navigateToURL");
    console.log("location", location.origin);
    const url = location.origin + "/Providers/s/interqualframe?c__caseId=" + record + "&c__referringId=" +
      record + "&c__newReview=true&c__community=Community";
    console.log("url", url);
    redirect.setParams({
      url: url
    });
    redirect.fire();
  }
});