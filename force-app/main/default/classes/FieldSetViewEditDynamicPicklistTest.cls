/**
 * Created by tristanmartin on 2019-08-27.
 */

@IsTest
private class FieldSetViewEditDynamicPicklistTest {
    @IsTest
    private static void testGetValues() {
        FieldSetViewEditDynamicPicklist picklist = new FieldSetViewEditDynamicPicklist(new VisualEditor.DesignTimePageContext());
        System.assertEquals(2, picklist.getValues().size());
    }

    @IsTest
    private static void testGetDefaultValue() {
        FieldSetViewEditDynamicPicklist picklist = new FieldSetViewEditDynamicPicklist(new VisualEditor.DesignTimePageContext());
        System.assertEquals(FieldSetViewEditDynamicPicklist.DEFAULT_LABEL, picklist.getDefaultValue().getLabel());
    }
}