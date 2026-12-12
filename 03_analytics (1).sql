-- 03_analytics.sql
SET search_path TO banking_demo;

-- 1. Customer portfolio: customer, account count, and total balance.
SELECT c.customer_id, c.full_name, COUNT(a.account_id) AS account_count,
       COALESCE(SUM(a.balance),0) AS total_balance
FROM customers c
LEFT JOIN accounts a ON a.customer_id = c.customer_id
GROUP BY c.customer_id, c.full_name
ORDER BY total_balance DESC;

-- 2. Branch-level deposits and account totals.
SELECT b.branch_name, COUNT(a.account_id) AS accounts,
       SUM(a.balance) AS total_deposits
FROM branches b
JOIN accounts a ON a.branch_id = b.branch_id
GROUP BY b.branch_id, b.branch_name
ORDER BY total_deposits DESC;

-- 3. Rank customers by total account balance (window function).
WITH customer_totals AS (
  SELECT c.customer_id, c.full_name, SUM(a.balance) AS total_balance
  FROM customers c JOIN accounts a USING (customer_id)
  GROUP BY c.customer_id, c.full_name
)
SELECT *, DENSE_RANK() OVER (ORDER BY total_balance DESC) AS balance_rank
FROM customer_totals;

-- 4. Running outgoing transfer total per account.
SELECT from_account_id, transaction_id, amount, created_at,
       SUM(amount) OVER (
         PARTITION BY from_account_id ORDER BY created_at, transaction_id
         ROWS BETWEEN UNBOUNDED PRECEDING AND CURRENT ROW
       ) AS running_outgoing
FROM transactions
WHERE transaction_type = 'TRANSFER' AND transaction_status = 'SUCCESS';

-- 5. Compare each transfer with the previous transfer from the same account.
SELECT from_account_id, transaction_id, amount, created_at,
       LAG(amount) OVER (PARTITION BY from_account_id ORDER BY created_at) AS previous_amount
FROM transactions
WHERE transaction_type = 'TRANSFER';

-- 6. Create a reusable customer account summary view.
CREATE OR REPLACE VIEW customer_account_summary AS
SELECT c.customer_id, c.full_name, c.city,
       COUNT(a.account_id) AS account_count,
       COALESCE(SUM(a.balance),0) AS total_balance
FROM customers c LEFT JOIN accounts a USING (customer_id)
GROUP BY c.customer_id, c.full_name, c.city;
