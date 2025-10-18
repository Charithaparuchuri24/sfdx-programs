trigger AccountTrigger on Account (after update) {
    //storing the ids of all accounts with description changed
    Set<Id> accwhichareupdated=new Set<Id>();
    
    for(Account acc:Trigger.new)
    {
        Account oldacc=Trigger.oldMap.get(acc.Id);
        if(acc.Description!=oldacc.Description)
        {
            accwhichareupdated.add(acc.Id);
        }
    }
    
    if(accwhichareupdated.isEmpty())
    {
        return;
    }
    
    //getting the list of contacts which are associated with those account ids

   List<Contact> contactsToUpdate=   [SELECT Id,AccountId,Description From Contact WHERE AccountId IN:accwhichareupdated];
    
    //storing the account id and description
    Map<Id,String> accDescriptionMap=new Map<Id,String>();
    for(Account acc:Trigger.new)
    {
        if(accwhichareupdated.contains(acc.Id))
        {
           accDescriptionMap.put(acc.Id,acc.Description) ;
        
    }
    }
        //updating the contact description
        for(Contact con:contactsToUpdate)
        {
            con.Description=accDescriptionMap.get(con.AccountId);
        }
        
        update contactsToUpdate;
}