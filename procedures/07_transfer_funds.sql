CREATE OR ALTER PROCEDURE dbo.usp_TransferFunds
    @SourceAccountID INT,
    @TargetAccountID INT,
    @Amount DECIMAL(18,2),
    @RequestID UNIQUEIDENTIFIER,
    @Description NVARCHAR(255) = NULL
AS
BEGIN
    SET NOCOUNT ON;
    SET XACT_ABORT ON;

    IF @Amount IS NULL OR @Amount <= 0
        THROW 50020, 'Invalid transfer amount.', 1;

    IF @RequestID IS NULL
        THROW 50021, 'Request ID is required.', 1;

    IF @SourceAccountID IS NULL OR @TargetAccountID IS NULL
        THROW 50022, 'Both accounts are required.', 1;

    IF @SourceAccountID = @TargetAccountID
        THROW 50023, 'Cannot transfer to the same account.', 1;

    BEGIN TRY
        BEGIN TRANSACTION;

        -- Deduct money from source account
        UPDATE dbo.Accounts
        SET balance = balance - @Amount
        WHERE account_id = @SourceAccountID
          AND status = 'ACTIVE'
          AND balance >= @Amount;

        IF @@ROWCOUNT = 0
            THROW 50024,
                'Invalid source account or insufficient balance.',
                1;

        -- Credit money to target account
        UPDATE dbo.Accounts
        SET balance = balance + @Amount
        WHERE account_id = @TargetAccountID
          AND status = 'ACTIVE';

        IF @@ROWCOUNT = 0
            THROW 50025,
                'Target account not found or inactive.',
                1;

        -- Record transaction
        INSERT INTO dbo.Transactions (
            request_id,
            source_account_id,
            target_account_id,
            transaction_type,
            amount,
            status,
            description
        )
        VALUES (
            @RequestID,
            @SourceAccountID,
            @TargetAccountID,
            'TRANSFER',
            @Amount,
            'SUCCESS',
            @Description
        );

        COMMIT TRANSACTION;

        SELECT
            'Transfer successful' AS Message,
            @SourceAccountID AS SourceAccount,
            @TargetAccountID AS TargetAccount,
            @Amount AS TransferredAmount;

    END TRY
    BEGIN CATCH
        IF XACT_STATE() <> 0
            ROLLBACK TRANSACTION;

        THROW;
    END CATCH;
END;
GO