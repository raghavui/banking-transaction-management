CREATE OR ALTER PROCEDURE dbo.usp_GetCustomerAccounts
    @CustomerID INT
AS
BEGIN
    SET NOCOUNT ON;

    SELECT
        c.full_name,
        a.account_id,
        a.account_number,
        a.account_type,
        a.balance,
        a.status
    FROM dbo.Customers c
    INNER JOIN dbo.Accounts a
        ON c.customer_id = a.customer_id
    WHERE c.customer_id = @CustomerID;
END;
GO