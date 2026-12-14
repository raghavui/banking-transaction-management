CREATE OR ALTER PROCEDURE dbo.usp_CreateCustomer
    @FullName NVARCHAR(100),
    @Email VARCHAR(150),
    @Phone VARCHAR(15),
    @DateOfBirth DATE,
    @Address NVARCHAR(255) = NULL
AS
BEGIN
    SET NOCOUNT ON;

    IF @FullName IS NULL OR TRIM(@FullName) = ''
        THROW 50001, 'Customer name is required.', 1;

    IF @DateOfBirth IS NULL
       OR @DateOfBirth > CAST(GETUTCDATE() AS DATE)
        THROW 50002, 'Invalid date of birth.', 1;

    IF EXISTS (
        SELECT 1 FROM dbo.Customers
        WHERE email = @Email
    )
        THROW 50003, 'Email already registered.', 1;

    IF EXISTS (
        SELECT 1 FROM dbo.Customers
        WHERE phone = @Phone
    )
        THROW 50004, 'Phone already registered.', 1;

    INSERT INTO dbo.Customers
        (full_name, email, phone, date_of_birth, address)
    VALUES
        (@FullName, @Email, @Phone, @DateOfBirth, @Address);

    SELECT CAST(SCOPE_IDENTITY() AS INT) AS CustomerID,
           'Customer created successfully' AS Message;
END;
GO