CREATE OR ALTER PROCEDURE dbo.usp_ProcessTransaction
    @TransactionType VARCHAR(20),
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
        THROW 50030, 'Invalid transaction amount.', 1;

    IF @RequestID IS NULL
        THROW 50031, 'Request ID is required.', 1;

    IF @TransactionType IS NULL OR
       @TransactionType NOT IN
       ('DEPOSIT', 'WITHDRAWAL', 'TRANSFER')
        THROW 50032, 'Invalid transaction type.', 1;

    IF @TransactionType = 'DEPOSIT'
       AND (@SourceAccountID IS NOT NULL
            OR @TargetAccountID IS NULL)
        THROW 50033, 'Invalid deposit accounts.', 1;

    IF @TransactionType = 'WITHDRAWAL'
       AND (@SourceAccountID IS NULL
            OR @TargetAccountID IS NOT NULL)
        THROW 50034, 'Invalid withdrawal accounts.', 1;

    IF @TransactionType = 'TRANSFER'
       AND (@SourceAccountID IS NULL
            OR @TargetAccountID IS NULL
            OR @SourceAccountID = @TargetAccountID)
        THROW 50035, 'Invalid transfer accounts.', 1;

    BEGIN TRY
        BEGIN TRANSACTION;

        DECLARE @LockResult INT;
        DECLARE @LockResource NVARCHAR(255);

        SET @LockResource =
            'BANK_REQUEST_' +
            CONVERT(VARCHAR(36), @RequestID);

        EXEC @LockResult = sys.sp_getapplock
            @Resource = @LockResource,
            @LockMode = 'Exclusive',
            @LockOwner = 'Transaction',
            @LockTimeout = 10000;

        IF @LockResult < 0
            THROW 50036, 'Unable to acquire request lock.', 1;

        -- Idempotency check
        IF EXISTS (
            SELECT 1
            FROM dbo.Transactions
            WHERE request_id = @RequestID
        )
        BEGIN
            IF NOT EXISTS (
                SELECT 1
                FROM dbo.Transactions
                WHERE request_id = @RequestID
                  AND transaction_type = @TransactionType
                  AND amount = @Amount
                  AND status = 'SUCCESS'
                  AND ISNULL(source_account_id, -1)
                      = ISNULL(@SourceAccountID, -1)
                  AND ISNULL(target_account_id, -1)
                      = ISNULL(@TargetAccountID, -1)
            )
                THROW 50037,
                    'Request ID reused with different transaction details.',
                    1;

            COMMIT TRANSACTION;

            SELECT
                'Transaction already processed' AS Message,
                transaction_id,
                request_id,
                amount,
                status
            FROM dbo.Transactions
            WHERE request_id = @RequestID;

            RETURN;
        END;

        -- Determine consistent account locking order
        DECLARE @FirstAccount INT;
        DECLARE @SecondAccount INT;
        DECLARE @LockedAccount INT;

        IF @SourceAccountID IS NULL
            SET @FirstAccount = @TargetAccountID;
        ELSE IF @TargetAccountID IS NULL
            SET @FirstAccount = @SourceAccountID;
        ELSE IF @SourceAccountID < @TargetAccountID
        BEGIN
            SET @FirstAccount = @SourceAccountID;
            SET @SecondAccount = @TargetAccountID;
        END;
        ELSE
        BEGIN
            SET @FirstAccount = @TargetAccountID;
            SET @SecondAccount = @SourceAccountID;
        END;

        -- Lock first account
        SELECT @LockedAccount = account_id
        FROM dbo.Accounts WITH (UPDLOCK, HOLDLOCK)
        WHERE account_id = @FirstAccount;

        IF @LockedAccount IS NULL
            THROW 50038, 'Account does not exist.', 1;

        -- Lock second account
        IF @SecondAccount IS NOT NULL
        BEGIN
            SET @LockedAccount = NULL;

            SELECT @LockedAccount = account_id
            FROM dbo.Accounts WITH (UPDLOCK, HOLDLOCK)
            WHERE account_id = @SecondAccount;

            IF @LockedAccount IS NULL
                THROW 50038, 'Account does not exist.', 1;
        END;

        -- Debit source account
        IF @SourceAccountID IS NOT NULL
        BEGIN
            UPDATE dbo.Accounts
            SET balance = balance - @Amount
            WHERE account_id = @SourceAccountID
              AND status = 'ACTIVE'
              AND balance >= @Amount;

            IF @@ROWCOUNT = 0
                THROW 50039,
                    'Inactive account or insufficient balance.',
                    1;
        END;

        -- Credit target account
        IF @TargetAccountID IS NOT NULL
        BEGIN
            UPDATE dbo.Accounts
            SET balance = balance + @Amount
            WHERE account_id = @TargetAccountID
              AND status = 'ACTIVE';

            IF @@ROWCOUNT = 0
                THROW 50040, 'Target account is inactive.', 1;
        END;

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
            @TransactionType,
            @Amount,
            'SUCCESS',
            @Description
        );

        COMMIT TRANSACTION;

        SELECT
            'Transaction successful' AS Message,
            transaction_id,
            request_id,
            amount,
            status
        FROM dbo.Transactions
        WHERE request_id = @RequestID;

    END TRY
    BEGIN CATCH
        IF XACT_STATE() <> 0
            ROLLBACK TRANSACTION;

        THROW;
    END CATCH;
END;
GO