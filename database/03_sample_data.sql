INSERT INTO dbo.Branches
    (branch_name, branch_code, city, address)
VALUES
    ('Lucknow Main Branch', 'BNK001',
     'Lucknow', 'Hazratganj'),

    ('Kanpur Main Branch', 'BNK002',
     'Kanpur', 'Civil Lines'),

    ('Delhi Main Branch', 'BNK003',
     'Delhi', 'Connaught Place');

SELECT * FROM dbo.Branches;

INSERT INTO dbo.Customers
    (full_name, email, phone, date_of_birth, address)
VALUES
    ('Aarav Sharma', 'aarav@example.com',
     '9000000001', '2000-05-15', 'Lucknow'),

    ('Priya Singh', 'priya@example.com',
     '9000000002', '1999-08-21', 'Kanpur'),

    ('Rahul Gupta', 'rahul@example.com',
     '9000000003', '1998-03-12', 'Delhi'),

    ('Neha Verma', 'neha@example.com',
     '9000000004', '2001-11-25', 'Lucknow'),

    ('Aditya Kumar', 'aditya@example.com',
     '9000000005', '1997-07-10', 'Kanpur');

SELECT * FROM dbo.Customers;

INSERT INTO dbo.Accounts
    (account_number, customer_id, branch_id, account_type)
VALUES
    ('BANK100001', 1, 1, 'SAVINGS'),
    ('BANK100002', 2, 2, 'SAVINGS'),
    ('BANK100003', 3, 3, 'CURRENT'),
    ('BANK100004', 4, 1, 'SAVINGS'),
    ('BANK100005', 5, 2, 'CURRENT'),
    ('BANK100006', 1, 1, 'CURRENT');

SELECT * FROM dbo.Accounts;

INSERT INTO dbo.Beneficiaries
    (owner_account_id, target_account_id, nickname)
VALUES
    (1, 2, 'Priya'),
    (1, 3, 'Rahul'),
    (2, 4, 'Neha'),
    (3, 5, 'Aditya'),
    (4, 1, 'Aarav');