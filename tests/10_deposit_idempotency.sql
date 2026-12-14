DECLARE @RequestID UNIQUEIDENTIFIER =
    '10000000-0000-0000-0000-000000000001';

-- First request
EXEC dbo.usp_Deposit
    @AccountID = 1,
    @Amount = 1000,
    @RequestID = @RequestID;

-- Duplicate request
EXEC dbo.usp_Deposit
    @AccountID = 1,
    @Amount = 1000,
    @RequestID = @RequestID;

SELECT balance
FROM dbo.Accounts
WHERE account_id = 1;

SELECT COUNT(*) AS TransactionCount
FROM dbo.Transactions
WHERE request_id = @RequestID;