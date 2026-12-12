-- 05_fraud_detection.sql
SET search_path TO banking_demo;

-- Rule A: multiple outgoing transfers from one account within a 30-minute window.
WITH transfer_windows AS (
  SELECT t.*,
         COUNT(*) OVER (
           PARTITION BY from_account_id
           ORDER BY created_at
           RANGE BETWEEN INTERVAL '30 minutes' PRECEDING AND CURRENT ROW
         ) AS transfers_in_30m,
         SUM(amount) OVER (
           PARTITION BY from_account_id
           ORDER BY created_at
           RANGE BETWEEN INTERVAL '30 minutes' PRECEDING AND CURRENT ROW
         ) AS amount_in_30m
  FROM transactions t
  WHERE transaction_type = 'TRANSFER'
    AND transaction_status = 'SUCCESS'
)
SELECT from_account_id, transaction_id, amount, created_at,
       transfers_in_30m, amount_in_30m,
       CASE
         WHEN transfers_in_30m >= 3 OR amount_in_30m >= 10000 THEN 'REVIEW'
         ELSE 'NORMAL'
       END AS review_flag
FROM transfer_windows
ORDER BY created_at DESC;

-- Rule B: unusually large transfers compared with the overall transfer distribution.
WITH transfer_stats AS (
  SELECT AVG(amount) AS avg_amount, STDDEV_POP(amount) AS sd_amount
  FROM transactions
  WHERE transaction_type = 'TRANSFER'
)
SELECT t.transaction_id, t.from_account_id, t.amount, t.created_at,
       ROUND(s.avg_amount,2) AS average_transfer,
       CASE WHEN t.amount > s.avg_amount + 2 * COALESCE(s.sd_amount,0)
            THEN 'HIGH_VALUE_REVIEW' ELSE 'NORMAL' END AS review_flag
FROM transactions t CROSS JOIN transfer_stats s
WHERE t.transaction_type = 'TRANSFER'
ORDER BY t.amount DESC;

-- These are illustrative rules only. Tune thresholds using domain expertise and
-- evaluate false positives/false negatives before any real-world use.
