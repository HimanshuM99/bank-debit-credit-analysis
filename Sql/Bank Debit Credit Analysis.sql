--                DEBIT AND CREDIT BANK ANALYSIS DASHBOARD              --

CREATE DATABASE bank_db;
USE bank_db;

CREATE TABLE bank_data (
  customer_id VARCHAR(50),
  customer_name VARCHAR(100),
  account_number BIGINT,
  transaction_date DATE,
  transaction_type VARCHAR(10),
  amount DECIMAL(12,2),
  balance DECIMAL(12,2),
  description VARCHAR(100),
  branch VARCHAR(50),
  transaction_method VARCHAR(30),
  currency VARCHAR(5),
  bank_name VARCHAR(50)
);


USE bank_db;
TRUNCATE TABLE bank_data;

LOAD DATA INFILE 'C:/ProgramData/MySQL/MySQL Server 8.0/Uploads/bank_data.csv'
INTO TABLE bank_data
FIELDS TERMINATED BY ','
ENCLOSED BY '"'
LINES TERMINATED BY '\r\n'
IGNORE 1 LINES;

SELECT COUNT(*) FROM bank_data;


--        KPI CARDS      --

SELECT
  SUM(CASE WHEN transaction_type='Credit' THEN amount END) AS total_credit,
  SUM(CASE WHEN transaction_type='Debit' THEN amount END) AS total_debit,
  ROUND(SUM(CASE WHEN transaction_type='Credit' THEN amount END)
   / SUM(CASE WHEN transaction_type='Debit' THEN amount END), 4) AS credit_debit_ratio,
  SUM(CASE WHEN transaction_type='Credit' THEN amount ELSE -amount END) AS net_amount,
  COUNT(*) AS total_transactions
FROM bank_data;


--       KPI 1 : Transaction Per Month     --

SELECT MONTH(transaction_date) AS month_no,
       MONTHNAME(transaction_date) AS month_name,
       COUNT(*) AS total_transactions
FROM bank_data
GROUP BY month_no, month_name
ORDER BY month_no;

--       KPI 2 : Amount by Branch        --

SELECT branch, ROUND(SUM(amount),2) AS total_amount
FROM bank_data
GROUP BY branch
ORDER BY total_amount DESC;

--       KPI 3 : Amount by bank        --

SELECT bank_name, ROUND(SUM(amount),2) AS total_amount
FROM bank_data
GROUP BY bank_name
ORDER BY total_amount DESC;

--       KPI 4 : Transaction method Distributation    --

SELECT transaction_method,
       COUNT(*) AS total_transactions,
       ROUND(COUNT(*) * 100.0 / SUM(COUNT(*)) OVER (), 2) AS pct
FROM bank_data
GROUP BY transaction_method;

--       KPI 5 : Growth % by Month     --

WITH monthly AS (
  SELECT branch,
         MONTH(transaction_date) AS month_no,
         SUM(amount) AS total_amount
  FROM bank_data
  WHERE MONTH(transaction_date) < 12   -- Dec has 1 day of data
  GROUP BY branch, month_no
)
SELECT branch, month_no, ROUND(total_amount,2) AS total_amount,
  ROUND((total_amount - LAG(total_amount) OVER (PARTITION BY branch ORDER BY month_no))
   / LAG(total_amount) OVER (PARTITION BY branch ORDER BY month_no) * 100, 2) AS growth_pct
FROM monthly
ORDER BY branch, month_no;