DECLARE @RequestID UNIQUEIDENTIFIER =
    '10000000-0000-0000-0000-000000000002';

EXEC dbo.usp_Withdraw
    @AccountID = 2,
    @Amount = 1000,
    @RequestID = @RequestID;

EXEC dbo.usp_Withdraw
    @AccountID = 2,
    @Amount = 1000,
    @RequestID = @RequestID;

SELECT balance
FROM dbo.Accounts
WHERE account_id = 2;

SELECT COUNT(*) AS TransactionCount
FROM dbo.Transactions
WHERE request_id = @RequestID;