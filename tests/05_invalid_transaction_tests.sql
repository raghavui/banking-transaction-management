-- Insufficient balance
DECLARE @RequestID UNIQUEIDENTIFIER = NEWID();
EXEC dbo.usp_Withdraw @AccountID = 1, @Amount = 50000, @RequestID = @RequestID;
GO

-- Negative deposit
DECLARE @RequestID UNIQUEIDENTIFIER = NEWID();
EXEC dbo.usp_Deposit @AccountID = 1, @Amount = -1000, @RequestID = @RequestID;
GO

-- Zero withdrawal
DECLARE @RequestID UNIQUEIDENTIFIER = NEWID();
EXEC dbo.usp_Withdraw @AccountID = 1, @Amount = 0, @RequestID = @RequestID;
GO

-- Missing account
DECLARE @RequestID UNIQUEIDENTIFIER = NEWID();
EXEC dbo.usp_Deposit @AccountID = 999, @Amount = 5000, @RequestID = @RequestID;
