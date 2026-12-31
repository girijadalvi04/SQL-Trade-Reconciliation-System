CREATE DATABASE trade_recon;
USE trade_recon; 

CREATE TABLE stg_internal (
    trade_id   VARCHAR(20),
    fund       VARCHAR(50),
    security   VARCHAR(50),
    side       VARCHAR(10),
    quantity   VARCHAR(20),
    price      VARCHAR(20),
    trade_date VARCHAR(20)
);

CREATE TABLE stg_custodian (
    trade_id   VARCHAR(20),
    fund       VARCHAR(50),
    security   VARCHAR(50),
    side       VARCHAR(10),
    quantity   VARCHAR(20),
    price      VARCHAR(20),
    trade_date VARCHAR(20)
); 

SELECT COUNT(*) FROM stg_internal;
SELECT COUNT(*) FROM stg_custodian;

-- duplicate trade IDs
SELECT trade_id, COUNT(*) AS times
FROM stg_internal GROUP BY trade_id HAVING COUNT(*) > 1;

SELECT trade_id, COUNT(*) AS times
FROM stg_custodian GROUP BY trade_id HAVING COUNT(*) > 1;

-- blank values
SELECT * FROM stg_internal
WHERE NULLIF(TRIM(quantity),'') IS NULL OR NULLIF(TRIM(price),'') IS NULL;

SELECT * FROM stg_custodian
WHERE NULLIF(TRIM(quantity),'') IS NULL OR NULLIF(TRIM(price),'') IS NULL;


CREATE TABLE internal_trades (
    trade_id   VARCHAR(20) PRIMARY KEY,
    fund       VARCHAR(50) NOT NULL,
    security   VARCHAR(50) NOT NULL,
    side       VARCHAR(10) NOT NULL,
    quantity   INT NOT NULL,
    price      DECIMAL(12,2) NOT NULL,
    trade_date DATE NOT NULL
);

CREATE TABLE custodian_trades LIKE internal_trades;

INSERT INTO internal_trades
SELECT DISTINCT trade_id, fund, security, side,
       CAST(quantity AS UNSIGNED), CAST(price AS DECIMAL(12,2)),
       STR_TO_DATE(TRIM(trade_date), '%Y-%m-%d')
FROM stg_internal
WHERE NULLIF(TRIM(quantity),'') IS NOT NULL
  AND NULLIF(TRIM(price),'') IS NOT NULL;

INSERT INTO custodian_trades
SELECT DISTINCT trade_id, fund, security, side,
       CAST(quantity AS UNSIGNED), CAST(price AS DECIMAL(12,2)),
       STR_TO_DATE(TRIM(trade_date), '%Y-%m-%d')
FROM stg_custodian
WHERE NULLIF(TRIM(quantity),'') IS NOT NULL
  AND NULLIF(TRIM(price),'') IS NOT NULL;

SELECT COUNT(*) FROM internal_trades;
SELECT COUNT(*) FROM custodian_trades;

CREATE VIEW recon_breaks AS
SELECT i.trade_id, i.fund, i.security, i.trade_date,
       i.quantity AS internal_qty, c.quantity AS custodian_qty,
       i.price AS internal_price, c.price AS custodian_price,
       CASE
         WHEN c.trade_id IS NULL THEN 'Missing in custodian'
         WHEN i.quantity <> c.quantity THEN 'Quantity mismatch'
         WHEN i.price <> c.price THEN 'Price mismatch'
       END AS break_type
FROM internal_trades i
LEFT JOIN custodian_trades c ON i.trade_id = c.trade_id
WHERE c.trade_id IS NULL
   OR i.quantity <> c.quantity
   OR i.price <> c.price

UNION ALL

SELECT c.trade_id, c.fund, c.security, c.trade_date,
       NULL, c.quantity, NULL, c.price,
       'Missing in internal'
FROM custodian_trades c
LEFT JOIN internal_trades i ON i.trade_id = c.trade_id
WHERE i.trade_id IS NULL;

SELECT break_type, COUNT(*) AS breaks
FROM recon_breaks
GROUP BY break_type;

SELECT * FROM recon_breaks ORDER BY break_type, trade_id;

DELIMITER //

CREATE PROCEDURE sp_run_reconciliation(IN p_as_of DATE)
BEGIN
    DROP TABLE IF EXISTS recon_report;

    CREATE TABLE recon_report AS
    SELECT trade_id, fund, security, trade_date,
           internal_qty, custodian_qty,
           internal_price, custodian_price,
           break_type,
           DATEDIFF(p_as_of, trade_date) AS age_days,
           CASE
               WHEN DATEDIFF(p_as_of, trade_date) BETWEEN 0 AND 3 THEN '0-3 days'
               WHEN DATEDIFF(p_as_of, trade_date) BETWEEN 4 AND 7 THEN '4-7 days'
               ELSE '8+ days'
           END AS age_bucket
    FROM recon_breaks;
END //

DELIMITER ;

CALL sp_run_reconciliation('2026-11-09');

SELECT COUNT(*) FROM recon_report;

SELECT age_bucket, COUNT(*) AS breaks
FROM recon_report
GROUP BY age_bucket
ORDER BY age_bucket;

SELECT break_type, age_bucket, COUNT(*) AS breaks
FROM recon_report
GROUP BY break_type, age_bucket
ORDER BY break_type, age_bucket;


SELECT COUNT(*) FROM recon_report;

SELECT age_bucket, COUNT(*) AS breaks
FROM recon_report
GROUP BY age_bucket
ORDER BY age_bucket;

SELECT break_type, age_bucket, COUNT(*) AS breaks
FROM recon_report
GROUP BY break_type, age_bucket
ORDER BY break_type, age_bucket;

