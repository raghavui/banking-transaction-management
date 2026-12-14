-- Negative balance 
UPDATE dbo.Accounts
SET balance = -5000
WHERE account_id = 1;
GO

-- Invalid account type
UPDATE dbo.Accounts
SET account_type = 'INVALID'
WHERE account_id = 1;
GO

-- Non-existing customer
INSERT INTO dbo.Accounts
    (account_number, customer_id, branch_id, account_type)
VALUES
    ('BANK999999', 999, 1, 'SAVINGS');
GO

-- Duplicate email
UPDATE dbo.Customers
SET email = 'aarav@example.com'
WHERE customer_id = 2;
GO

-- Duplicate beneficiary
INSERT INTO dbo.Beneficiaries
    (owner_account_id, target_account_id, nickname)
VALUES
    (1, 2, 'Duplicate');
GO

--  Self beneficiary
INSERT INTO dbo.Beneficiaries
    (owner_account_id, target_account_id, nickname)
VALUES
    (1, 1, 'Myself');
