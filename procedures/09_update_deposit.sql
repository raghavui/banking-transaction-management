CREATE OR ALTER PROCEDURE dbo.usp_Deposit
    @AccountID INT,
    @Amount DECIMAL(18,2),
    @RequestID UNIQUEIDENTIFIER,
    @Description NVARCHAR(255) = NULL
AS
BEGIN
    SET NOCOUNT ON;

    EXEC dbo.usp_ProcessTransaction
        @TransactionType = 'DEPOSIT',
        @SourceAccountID = NULL,
        @TargetAccountID = @AccountID,
        @Amount = @Amount,
        @RequestID = @RequestID,
        @Description = @Description;
END;
GO