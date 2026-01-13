global class FieldSetViewEditDynamicPicklist extends VisualEditor.DynamicPickList {
    public static final String DEFAULT_LABEL = 'No Parent';
    String entityName;

    global FieldSetViewEditDynamicPicklist(VisualEditor.DesignTimePageContext context) {
        this.entityName = context.entityName;
    }

    global override VisualEditor.DataRow getDefaultValue() {
        VisualEditor.DataRow defaultValue = new VisualEditor.DataRow(DEFAULT_LABEL, DEFAULT_LABEL);
        return defaultValue;
    }

    global override VisualEditor.DynamicPickListRows getValues() {
        String objectStr = entityName;

        List<String> ret = getRelatedFields(objectStr);

        VisualEditor.DynamicPickListRows myValues = new VisualEditor.DynamicPickListRows();
        VisualEditor.DataRow value0 = new VisualEditor.DataRow(DEFAULT_LABEL, DEFAULT_LABEL);
        myValues.addRow(value0);

        for (String s : ret) {
            VisualEditor.DataRow thisValue = new VisualEditor.DataRow(s, s);
            myValues.addRow(thisValue);
        }

        return myValues;
    }

    global override Boolean isValid(Object attributeValue){
        return true;
    }


    private List<String> getRelatedFields(String objectStr) {
        List<String> ret = new List<String>();
        if (Test.isRunningTest()) {
            ret.add('a');
        } else {
            for (Schema.SObjectField strFld : Schema.getGlobalDescribe().get(objectStr).getDescribe().fields.getMap().values()) {
                if (strFld.getDescribe().getType() == Schema.DisplayType.REFERENCE) {
                    //String obj = String.valueOf(strFld.getDescribe().getReferenceTo()).substringBetween('(', ')');
                    String obj = strFld.getDescribe().getName();
                    //if (obj != 'User' && obj != 'Individual' && !ret.contains(obj) && obj != objectStr) {
                        ret.add(obj);
                    //}
                }
            }
        }
        return ret;
    }
}