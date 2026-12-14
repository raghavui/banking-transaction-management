DECLARE @RequestID UNIQUEIDENTIFIER;

SET @RequestID = NEWID();

EXEC dbo.usp_Deposit
    @AccountID = 1,
    @Amount = 10000,
    @RequestID = @RequestID,
    @Description = 'Initial deposit';

SET @RequestID = NEWID();

EXEC dbo.usp_Deposit
    @AccountID = 2,
    @Amount = 15000,
    @RequestID = @RequestID,
    @Description = 'Initial deposit';

SET @RequestID = NEWID();

EXEC dbo.usp_Deposit
    @AccountID = 3,
    @Amount = 25000,
    @RequestID = @RequestID,
    @Description = 'Initial deposit';

SET @RequestID = NEWID();

EXEC dbo.usp_Deposit
    @AccountID = 4,
    @Amount = 8000,
    @RequestID = @RequestID,
    @Description = 'Initial deposit';

SET @RequestID = NEWID();

EXEC dbo.usp_Deposit
    @AccountID = 5,
    @Amount = 12000,
    @RequestID = @RequestID,
    @Description = 'Initial deposit';