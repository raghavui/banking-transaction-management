DECLARE @RequestID UNIQUEIDENTIFIER;

SET @RequestID = NEWID();

EXEC dbo.usp_Withdraw
    @AccountID = 1,
    @Amount = 2000,
    @RequestID = @RequestID,
    @Description = 'ATM withdrawal';

SET @RequestID = NEWID();

EXEC dbo.usp_Withdraw
    @AccountID = 2,
    @Amount = 3000,
    @RequestID = @RequestID,
    @Description = 'Cash withdrawal';