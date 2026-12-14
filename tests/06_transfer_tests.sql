DECLARE @RequestID UNIQUEIDENTIFIER;

-- Transfer 1
SET @RequestID = NEWID();

EXEC dbo.usp_TransferFunds
    @SourceAccountID = 1,
    @TargetAccountID = 2,
    @Amount = 3000,
    @RequestID = @RequestID,
    @Description = 'Personal transfer';

-- Transfer 2
SET @RequestID = NEWID();

EXEC dbo.usp_TransferFunds
    @SourceAccountID = 3,
    @TargetAccountID = 4,
    @Amount = 5000,
    @RequestID = @RequestID,
    @Description = 'Fund transfer';

-- Transfer 3
SET @RequestID = NEWID();

EXEC dbo.usp_TransferFunds
    @SourceAccountID = 5,
    @TargetAccountID = 1,
    @Amount = 2000,
    @RequestID = @RequestID,
    @Description = 'Personal payment';