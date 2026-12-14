-- Insufficient balance
DECLARE @RequestID UNIQUEIDENTIFIER = NEWID();

EXEC dbo.usp_TransferFunds
    @SourceAccountID = 1,
    @TargetAccountID = 2,
    @Amount = 50000,
    @RequestID = @RequestID;
GO

-- Transfer to same account
DECLARE @RequestID UNIQUEIDENTIFIER = NEWID();

EXEC dbo.usp_TransferFunds
    @SourceAccountID = 1,
    @TargetAccountID = 1,
    @Amount = 1000,
    @RequestID = @RequestID;
GO

-- Negative transfer amount
DECLARE @RequestID UNIQUEIDENTIFIER = NEWID();

EXEC dbo.usp_TransferFunds
    @SourceAccountID = 1,
    @TargetAccountID = 2,
    @Amount = -500,
    @RequestID = @RequestID;
GO

-- Invalid target account
DECLARE @RequestID UNIQUEIDENTIFIER = NEWID();

EXEC dbo.usp_TransferFunds
    @SourceAccountID = 1,
    @TargetAccountID = 999,
    @Amount = 1000,
    @RequestID = @RequestID;
