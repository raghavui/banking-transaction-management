CREATE OR ALTER PROCEDURE dbo.usp_Withdraw
    @AccountID INT,
    @Amount DECIMAL(18,2),
    @RequestID UNIQUEIDENTIFIER,
    @Description NVARCHAR(255) = NULL
AS
BEGIN
    SET NOCOUNT ON;

    EXEC dbo.usp_ProcessTransaction
        @TransactionType = 'WITHDRAWAL',
        @SourceAccountID = @AccountID,
        @TargetAccountID = NULL,
        @Amount = @Amount,
        @RequestID = @RequestID,
        @Description = @Description;
END;
GO