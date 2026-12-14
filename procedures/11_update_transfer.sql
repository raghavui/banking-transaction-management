CREATE OR ALTER PROCEDURE dbo.usp_TransferFunds
    @SourceAccountID INT,
    @TargetAccountID INT,
    @Amount DECIMAL(18,2),
    @RequestID UNIQUEIDENTIFIER,
    @Description NVARCHAR(255) = NULL
AS
BEGIN
    SET NOCOUNT ON;

    EXEC dbo.usp_ProcessTransaction
        @TransactionType = 'TRANSFER',
        @SourceAccountID = @SourceAccountID,
        @TargetAccountID = @TargetAccountID,
        @Amount = @Amount,
        @RequestID = @RequestID,
        @Description = @Description;
END;
GO