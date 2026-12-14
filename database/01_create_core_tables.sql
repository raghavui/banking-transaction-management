CREATE TABLE dbo.Customers (
    customer_id INT IDENTITY(1,1) PRIMARY KEY,

    full_name NVARCHAR(100) NOT NULL,

    email VARCHAR(150) NOT NULL UNIQUE,

    phone VARCHAR(15) NOT NULL UNIQUE,

    date_of_birth DATE NOT NULL,

    address NVARCHAR(255),

    created_at DATETIME2 NOT NULL
        DEFAULT SYSUTCDATETIME()
);

CREATE TABLE dbo.Branches (
    branch_id INT IDENTITY(1,1) PRIMARY KEY,

    branch_name NVARCHAR(100) NOT NULL,

    branch_code VARCHAR(20) NOT NULL UNIQUE,

    city NVARCHAR(100) NOT NULL,

    address NVARCHAR(255),

    created_at DATETIME2 NOT NULL
        DEFAULT SYSUTCDATETIME()
);

CREATE TABLE dbo.Accounts (
    account_id INT IDENTITY(1,1) PRIMARY KEY,

    account_number VARCHAR(20) NOT NULL UNIQUE,

    customer_id INT NOT NULL,

    branch_id INT NOT NULL,

    account_type VARCHAR(20) NOT NULL,

    balance DECIMAL(18,2) NOT NULL DEFAULT 0,

    status VARCHAR(20) NOT NULL DEFAULT 'ACTIVE',

    created_at DATETIME2 NOT NULL
        DEFAULT SYSUTCDATETIME(),

    CONSTRAINT FK_Accounts_Customers
        FOREIGN KEY (customer_id)
        REFERENCES dbo.Customers(customer_id),

    CONSTRAINT FK_Accounts_Branches
        FOREIGN KEY (branch_id)
        REFERENCES dbo.Branches(branch_id),

    CONSTRAINT CHK_Account_Type
        CHECK (account_type IN ('SAVINGS', 'CURRENT')),

    CONSTRAINT CHK_Account_Balance
        CHECK (balance >= 0),

    CONSTRAINT CHK_Account_Status
        CHECK (status IN ('ACTIVE', 'BLOCKED', 'CLOSED'))
);
