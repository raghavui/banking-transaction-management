-- Total bank balance
SELECT SUM(balance) AS TotalBankBalance
FROM dbo.Accounts;

-- Transaction summary
SELECT
    transaction_type,
    COUNT(*) AS TotalTransactions,
    SUM(amount) AS TotalAmount
FROM dbo.Transactions
GROUP BY transaction_type;

-- Duplicate requests
SELECT request_id, COUNT(*) AS DuplicateCount
FROM dbo.Transactions
GROUP BY request_id
HAVING COUNT(*) > 1;

-- Negative balances
SELECT COUNT(*) AS NegativeBalanceAccounts
FROM dbo.Accounts
WHERE balance < 0;

-- Ledger mismatches
SELECT a.account_id, a.balance
FROM dbo.Accounts a
WHERE a.balance <>
    COALESCE((
        SELECT SUM(t.amount)
        FROM dbo.Transactions t
        WHERE t.target_account_id = a.account_id
          AND t.status = 'SUCCESS'
    ), 0)
    -
    COALESCE((
        SELECT SUM(t.amount)
        FROM dbo.Transactions t
        WHERE t.source_account_id = a.account_id
          AND t.status = 'SUCCESS'
    ), 0);