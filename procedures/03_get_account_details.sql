CREATE OR ALTER PROCEDURE dbo.usp_GetAccountDetails
    @AccountID INT
AS
BEGIN
    SET NOCOUNT ON;

    SELECT
        a.account_id,
        a.account_number,
        c.full_name,
        a.account_type,
        a.balance,
        a.status,
        b.branch_name,
        a.created_at
    FROM dbo.Accounts a
    INNER JOIN dbo.Customers c
        ON a.customer_id = c.customer_id
    INNER JOIN dbo.Branches b
        ON a.branch_id = b.branch_id
    WHERE a.account_id = @AccountID;
END;
GO
