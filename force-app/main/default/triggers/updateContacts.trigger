//Trigger: Copy Account Description to New Contact
trigger updateContacts on Contact (before insert) {
    Set<Id> accountIds = new Set<Id>();
    
    // Step 1: Collect Account IDs from the new Contacts
    for (Contact con : Trigger.new) {
        if (con.AccountId != null) {
            accountIds.add(con.AccountId);
        }
    }
    
    // Step 2: Query Account Descriptions
    Map<Id, Account> accountMap = new Map<Id, Account>(
        [SELECT Id, Description FROM Account WHERE Id IN :accountIds]
    );
    
    // Step 3: Copy Account Description to Contact Description
    for (Contact con : Trigger.new) {
        if (con.AccountId != null && accountMap.containsKey(con.AccountId)) {
            con.Description = accountMap.get(con.AccountId).Description;
        }
    }
}