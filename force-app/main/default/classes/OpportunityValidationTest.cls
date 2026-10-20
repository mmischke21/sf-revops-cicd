@IsTest
private class OpportunityValidationTest {
    private static Opportunity build(String stage, Decimal amount) {
        return new Opportunity(
            Name = 'Test Opp',
            StageName = stage,
            CloseDate = Date.today().addDays(30),
            Amount = amount
        );
    }

    @IsTest
    static void blocksClosedWonWithoutAmount() {
        Database.SaveResult sr = Database.insert(build('Closed Won', null), false);
        System.assert(!sr.isSuccess(), 'Closed Won with no amount should be blocked');
        System.assert(
            sr.getErrors()[0].getMessage().contains('Amount is required'),
            'Expected the validation rule message'
        );
    }

    @IsTest
    static void blocksClosedWonWithZeroAmount() {
        Database.SaveResult sr = Database.insert(build('Closed Won', 0), false);
        System.assert(!sr.isSuccess(), 'Closed Won with zero amount should be blocked');
    }

    @IsTest
    static void allowsClosedWonWithAmount() {
        Database.SaveResult sr = Database.insert(build('Closed Won', 5000), false);
        System.assert(sr.isSuccess(), 'Closed Won with an amount should save');
    }

    @IsTest
    static void allowsOpenStageWithoutAmount() {
        Database.SaveResult sr = Database.insert(build('Prospecting', null), false);
        System.assert(sr.isSuccess(), 'Open opportunities should not need an amount');
    }

    @IsTest
    static void bulkMixedBatchBlocksOnlyInvalidRecords() {
        List<Opportunity> opps = new List<Opportunity>();
        for (Integer i = 0; i < 100; i++) {
            opps.add(build('Closed Won', null)); // invalid
            opps.add(build('Prospecting', null)); // valid
        }
        Database.SaveResult[] results = Database.insert(opps, false);
        Integer failures = 0;
        for (Database.SaveResult sr : results) {
            if (!sr.isSuccess()) {
                failures++;
            }
        }
        System.assertEquals(100, failures, 'Exactly the 100 invalid records should fail');
    }
}