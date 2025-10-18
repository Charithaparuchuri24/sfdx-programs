trigger OpportunityTrigger on Opportunity (before update) {

    //  Get all Opportunity Owner IDs
    Set<Id> ownerIds = new Set<Id>();
    for (Opportunity opp : Trigger.new) {
        ownerIds.add(opp.OwnerId);
    }

    //  Query each owner’s manager
    Map<Id, User> ownerMap = new Map<Id, User>(
        [SELECT Id, ManagerId FROM User WHERE Id IN :ownerIds]
    );

    //  Get System Administrator profile Id once (outside loop)
    Id sysAdminProfileId = [SELECT Id FROM Profile WHERE Name = 'System Administrator' LIMIT 1].Id;

    // Loop through updated Opportunities
    for (Opportunity opp : Trigger.new) {
        Opportunity oldOpp = Trigger.oldMap.get(opp.Id);

        // If the Opportunity was already Closed (Closed Won or Closed Lost)
        if (oldOpp.IsClosed) {

            Id currentUserId = UserInfo.getUserId();
            Id currentUserProfileId = UserInfo.getProfileId();

            // Get manager of the Opportunity owner
            Id managerId = ownerMap.get(opp.OwnerId).ManagerId;

            // Allow only System Admin or owner’s manager to edit
            if (currentUserProfileId != sysAdminProfileId && currentUserId != managerId) {
                opp.addError('You cannot edit a Closed Opportunity. Only the Opportunity owner’s manager or a System Administrator can edit it.');
            }
        }
    }
}