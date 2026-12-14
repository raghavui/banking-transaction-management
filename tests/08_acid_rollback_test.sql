DECLARE @RequestID UNIQUEIDENTIFIER = NEWID();

SELECT balance AS BalanceBefore
FROM dbo.Accounts
WHERE account_id = 1;

BEGIN TRY

    EXEC dbo.usp_TransferFunds
        @SourceAccountID = 1,
        @TargetAccountID = 999,
        @Amount = 2000,
        @RequestID = @RequestID;

END TRY
BEGIN CATCH

    SELECT ERROR_MESSAGE() AS ErrorMessage;

END CATCH;

SELECT balance AS BalanceAfter
FROM dbo.Accounts
WHERE account_id = 1;

SELECT COUNT(*) AS FailedTransferRecords
FROM dbo.Transactions
WHERE request_id = @RequestID;
GO
-- Phase 6 only: force a ledger UNIQUE violation after both balance updates.
DECLARE @ExistingRequest UNIQUEIDENTIFIER;
SELECT TOP (1) @ExistingRequest = request_id FROM dbo.Transactions WHERE transaction_type = 'DEPOSIT' ORDER BY transaction_id;
SELECT account_id, balance AS BalanceBefore FROM dbo.Accounts WHERE account_id IN (1,2);
BEGIN TRY
    EXEC dbo.usp_TransferFunds @SourceAccountID=1, @TargetAccountID=2, @Amount=100, @RequestID=@ExistingRequest;
END TRY
BEGIN CATCH
    SELECT ERROR_NUMBER() AS ErrorNumber, ERROR_MESSAGE() AS ErrorMessage;
END CATCH;
SELECT account_id, balance AS BalanceAfter FROM dbo.Accounts WHERE account_id IN (1,2);
