CREATE OR ALTER PROCEDURE dbo.usp_Deposit
    @AccountID INT,
    @Amount DECIMAL(18,2),
    @RequestID UNIQUEIDENTIFIER,
    @Description NVARCHAR(255) = NULL
AS
BEGIN
    SET NOCOUNT ON;
    SET XACT_ABORT ON;

    IF @Amount IS NULL OR @Amount <= 0
        THROW 50010, 'Invalid deposit amount.', 1;

    IF @RequestID IS NULL
        THROW 50011, 'Request ID is required.', 1;

    BEGIN TRY
        BEGIN TRANSACTION;

        UPDATE dbo.Accounts
        SET balance = balance + @Amount
        WHERE account_id = @AccountID
          AND status = 'ACTIVE';

        IF @@ROWCOUNT = 0
            THROW 50012, 'Account not found or inactive.', 1;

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
            NULL,
            @AccountID,
            'DEPOSIT',
            @Amount,
            'SUCCESS',
            @Description
        );

        COMMIT TRANSACTION;

        SELECT
            'Deposit successful' AS Message,
            @Amount AS DepositedAmount,
            balance AS CurrentBalance
        FROM dbo.Accounts
        WHERE account_id = @AccountID;

    END TRY
    BEGIN CATCH
        IF XACT_STATE() <> 0
            ROLLBACK TRANSACTION;

        THROW;
    END CATCH;
END;
GO