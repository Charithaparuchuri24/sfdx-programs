trigger ContactTrigger on Contact (after insert) {
    List<Case> caseList=new List<Case>();
    for(Contact con:Trigger.new)
    {
        if(con.AccountId!=null)
        {
         Case newCase=new Case();
        newCase.AccountId=con.AccountId;
        newCase.ContactId=con.Id;
        newCase.Status='New';
        caseList.add(newCase);
        }
        
    }
    
    insert caseList;

}