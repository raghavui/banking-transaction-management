CREATE TABLE dbo.Transactions (
    transaction_id BIGINT IDENTITY(1,1) PRIMARY KEY,

    request_id UNIQUEIDENTIFIER NOT NULL UNIQUE,

    source_account_id INT NULL,

    target_account_id INT NULL,

    transaction_type VARCHAR(20) NOT NULL,

    amount DECIMAL(18,2) NOT NULL,

    status VARCHAR(20) NOT NULL DEFAULT 'SUCCESS',

    description NVARCHAR(255),

    transaction_date DATETIME2 NOT NULL
        DEFAULT SYSUTCDATETIME(),

    CONSTRAINT FK_Transactions_Source
        FOREIGN KEY (source_account_id)
        REFERENCES dbo.Accounts(account_id),

    CONSTRAINT FK_Transactions_Target
        FOREIGN KEY (target_account_id)
        REFERENCES dbo.Accounts(account_id),

    CONSTRAINT CHK_Transaction_Amount
        CHECK (amount > 0),

    CONSTRAINT CHK_Transaction_Type
        CHECK (transaction_type IN
            ('DEPOSIT', 'WITHDRAWAL', 'TRANSFER')),

    CONSTRAINT CHK_Transaction_Status
        CHECK (status IN ('SUCCESS', 'FAILED')),

    CONSTRAINT CHK_Transaction_Accounts
        CHECK (
            (transaction_type = 'DEPOSIT'
                AND source_account_id IS NULL
                AND target_account_id IS NOT NULL)
            OR
            (transaction_type = 'WITHDRAWAL'
                AND source_account_id IS NOT NULL
                AND target_account_id IS NULL)
            OR
            (transaction_type = 'TRANSFER'
                AND source_account_id IS NOT NULL
                AND target_account_id IS NOT NULL
                AND source_account_id <> target_account_id)
        )
);


CREATE TABLE dbo.Beneficiaries (
    beneficiary_id INT IDENTITY(1,1) PRIMARY KEY,

    owner_account_id INT NOT NULL,

    target_account_id INT NOT NULL,

    nickname NVARCHAR(100),

    created_at DATETIME2 NOT NULL
        DEFAULT SYSUTCDATETIME(),

    CONSTRAINT FK_Beneficiaries_Owner
        FOREIGN KEY (owner_account_id)
        REFERENCES dbo.Accounts(account_id),

    CONSTRAINT FK_Beneficiaries_Target
        FOREIGN KEY (target_account_id)
        REFERENCES dbo.Accounts(account_id),

    CONSTRAINT UQ_Beneficiary
        UNIQUE (owner_account_id, target_account_id),

    CONSTRAINT CHK_Beneficiary_Accounts
        CHECK (owner_account_id <> target_account_id)
);

CREATE TABLE dbo.Audit_Logs (
    audit_id BIGINT IDENTITY(1,1) PRIMARY KEY,

    account_id INT NOT NULL,

    action_type VARCHAR(30) NOT NULL,

    old_balance DECIMAL(18,2),

    new_balance DECIMAL(18,2),

    old_status VARCHAR(20),

    new_status VARCHAR(20),

    performed_by NVARCHAR(128) NOT NULL
        DEFAULT SUSER_SNAME(),

    performed_at DATETIME2 NOT NULL
        DEFAULT SYSUTCDATETIME(),

    CONSTRAINT FK_Audit_Accounts
        FOREIGN KEY (account_id)
        REFERENCES dbo.Accounts(account_id),

    CONSTRAINT CHK_Audit_Action
        CHECK (action_type IN (
            'ACCOUNT_CREATED',
            'BALANCE_UPDATED',
            'STATUS_UPDATED'
        ))
);

SELECT
    TABLE_NAME,
    TABLE_TYPE
FROM INFORMATION_SCHEMA.TABLES
WHERE TABLE_TYPE = 'BASE TABLE'
ORDER BY TABLE_NAME;

SELECT
    fk.name AS ForeignKey,
    OBJECT_NAME(fk.parent_object_id)
        AS ChildTable,
    OBJECT_NAME(fk.referenced_object_id)
        AS ParentTable
FROM sys.foreign_keys fk
ORDER BY ChildTable, ForeignKey;