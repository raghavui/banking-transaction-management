CREATE OR ALTER PROCEDURE dbo.usp_CreateAccount
    @AccountNumber VARCHAR(20),
    @CustomerID INT,
    @BranchID INT,
    @AccountType VARCHAR(20)
AS
BEGIN
    SET NOCOUNT ON;

    IF NOT EXISTS (
        SELECT 1 FROM dbo.Customers
        WHERE customer_id = @CustomerID
    )
        THROW 50005, 'Customer does not exist.', 1;

    IF NOT EXISTS (
        SELECT 1 FROM dbo.Branches
        WHERE branch_id = @BranchID
    )
        THROW 50006, 'Branch does not exist.', 1;

    IF @AccountType IS NULL
       OR @AccountType NOT IN ('SAVINGS', 'CURRENT')
        THROW 50007, 'Invalid account type.', 1;

    IF EXISTS (
        SELECT 1 FROM dbo.Accounts
        WHERE account_number = @AccountNumber
    )
        THROW 50008, 'Account number already exists.', 1;

    INSERT INTO dbo.Accounts
        (account_number, customer_id, branch_id, account_type)
    VALUES
        (@AccountNumber, @CustomerID, @BranchID, @AccountType);

    SELECT CAST(SCOPE_IDENTITY() AS INT) AS AccountID,
           'Account created successfully' AS Message;
END;
GO