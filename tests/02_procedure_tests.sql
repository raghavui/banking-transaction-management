-- Test 1: Create customer
EXEC dbo.usp_CreateCustomer
    @FullName = 'Vikram Singh',
    @Email = 'vikram@example.com',
    @Phone = '9000000006',
    @DateOfBirth = '2000-04-15',
    @Address = 'Lucknow';

-- Get newly created customer ID
DECLARE @NewCustomerID INT;

SELECT @NewCustomerID = customer_id
FROM dbo.Customers
WHERE email = 'vikram@example.com';

-- Test 2: Create account
EXEC dbo.usp_CreateAccount
    @AccountNumber = 'BANK100007',
    @CustomerID = @NewCustomerID,
    @BranchID = 1,
    @AccountType = 'SAVINGS';

-- Test 3: Get account details
EXEC dbo.usp_GetAccountDetails
    @AccountID = 1;

-- Test 4: Get customer accounts
EXEC dbo.usp_GetCustomerAccounts
    @CustomerID = 1;