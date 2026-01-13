trigger CareDiagnosisTrigger on CareDiagnosis (after insert) {    
    CareDiagnosisDomain.onAfterInsert(Trigger.new);
}