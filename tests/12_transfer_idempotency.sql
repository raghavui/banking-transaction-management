DECLARE @RequestID UNIQUEIDENTIFIER =
    '10000000-0000-0000-0000-000000000003';

EXEC dbo.usp_TransferFunds
    @SourceAccountID = 1,
    @TargetAccountID = 2,
    @Amount = 2000,
    @RequestID = @RequestID;

EXEC dbo.usp_TransferFunds
    @SourceAccountID = 1,
    @TargetAccountID = 2,
    @Amount = 2000,
    @RequestID = @RequestID;

SELECT account_id, balance
FROM dbo.Accounts
WHERE account_id IN (1, 2);

SELECT COUNT(*) AS TransactionCount
FROM dbo.Transactions
WHERE request_id = @RequestID;