-- 02_sample_data.sql
SET search_path TO banking_demo;

INSERT INTO customers (customer_id, full_name, email, phone, city) VALUES
(1,'Aarav Sharma','aarav@example.test','9000000001','Hyderabad'),
(2,'Diya Reddy','diya@example.test','9000000002','Warangal'),
(3,'Kabir Rao','kabir@example.test','9000000003','Vijayawada'),
(4,'Meera Iyer','meera@example.test','9000000004','Chennai'),
(5,'Ishaan Khan','ishaan@example.test','9000000005','Bengaluru');

INSERT INTO branches (branch_id, branch_name, city) VALUES
(1,'Central Branch','Hyderabad'),
(2,'North Branch','Warangal'),
(3,'Metro Branch','Chennai');

INSERT INTO accounts (account_id, customer_id, branch_id, account_number, account_type, balance) VALUES
(1001,1,1,'DEMO1001','SAVINGS',25000.00),
(1002,2,2,'DEMO1002','SAVINGS',12000.00),
(1003,3,1,'DEMO1003','CURRENT',85000.00),
(1004,4,3,'DEMO1004','SAVINGS',42000.00),
(1005,5,2,'DEMO1005','CURRENT',150000.00);

INSERT INTO transactions
(transaction_id, from_account_id, to_account_id, transaction_type, amount, description, created_at)
VALUES
(1,NULL,1001,'DEPOSIT',30000,'Opening deposit',NOW() - INTERVAL '5 days'),
(2,1001,1002,'TRANSFER',1200,'Rent share',NOW() - INTERVAL '2 days'),
(3,1003,1001,'TRANSFER',5000,'Invoice payment',NOW() - INTERVAL '1 day'),
(4,1005,1004,'TRANSFER',2500,'Vendor payment',NOW() - INTERVAL '18 hours'),
(5,1001,1002,'TRANSFER',950,'Utility split',NOW() - INTERVAL '30 minutes'),
(6,1001,1002,'TRANSFER',980,'Repeated payment',NOW() - INTERVAL '20 minutes'),
(7,1003,NULL,'WITHDRAWAL',4000,'Cash withdrawal',NOW() - INTERVAL '10 minutes');

SELECT setval(pg_get_serial_sequence('banking_demo.customers','customer_id'),
              (SELECT MAX(customer_id) FROM banking_demo.customers));
SELECT setval(pg_get_serial_sequence('banking_demo.branches','branch_id'),
              (SELECT MAX(branch_id) FROM banking_demo.branches));
SELECT setval(pg_get_serial_sequence('banking_demo.accounts','account_id'),
              (SELECT MAX(account_id) FROM banking_demo.accounts));
SELECT setval(pg_get_serial_sequence('banking_demo.transactions','transaction_id'),
              (SELECT MAX(transaction_id) FROM banking_demo.transactions));
