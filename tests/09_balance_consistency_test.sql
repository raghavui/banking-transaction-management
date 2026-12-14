SELECT
    a.account_id,
    a.balance AS ActualBalance,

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
    ), 0) AS CalculatedBalance

FROM dbo.Accounts a
ORDER BY a.account_id;