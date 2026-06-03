-- ================================================================
-- PROJECT  : Bank Customer Churn Analysis
-- DATABASE : MySQL
-- AUTHOR   : Himanshi Dhawan
-- DATE     : June 2026
-- DATASET  : 10,000 bank customers (bank_churn dataset)
-- ================================================================

-- ================================================================
-- SECTION 1: DATABASE SETUP
-- ================================================================

USE bank_churn;
SHOW TABLES;

-- Check row counts in both tables
SELECT 'bank1' AS table_name, COUNT(*) AS total_rows FROM bank1
UNION ALL
SELECT 'copy of bank_churn_messy', COUNT(*) FROM `copy of bank_churn_messy`;

-- Preview the messy raw data
SELECT * FROM `copy of bank_churn_messy` LIMIT 3;

-- ================================================================
-- SECTION 2: DATA CLEANING
-- ================================================================

-- Step 1: Rename messy table to a clean name
ALTER TABLE `copy of bank_churn_messy` RENAME TO customer_info;

-- Step 2: Fix CustomerID column name (had encoding issue)
ALTER TABLE customer_info
    CHANGE COLUMN `i»¿CustomerID` CustomerID BIGINT;

-- Step 3: Drop unknown/irrelevant columns
ALTER TABLE customer_info
    DROP COLUMN MyUnknownColumn,
    DROP COLUMN `MyUnknownColumn_[0]`;

-- Step 4: Clean Balance column (remove non-numeric characters)
UPDATE customer_info
    SET Balance = REGEXP_REPLACE(Balance, '[^0-9.]', '');

-- Step 5: Fix data types
ALTER TABLE customer_info
    MODIFY COLUMN Balance DECIMAL(15,2);

ALTER TABLE customer_info
    MODIFY COLUMN HasCrCard TINYINT(1),
    MODIFY COLUMN IsActiveMember TINYINT(1);

-- Step 6: Standardize IsActiveMember (convert YES/NO to 1/0)
UPDATE customer_info
    SET IsActiveMember = CASE WHEN UPPER(IsActiveMember) = 'YES' THEN '1' ELSE '0' END;

-- ================================================================
-- SECTION 3: HANDLING DUPLICATES
-- ================================================================

-- Find duplicate CustomerIDs
SELECT CustomerID, COUNT(*) AS cnt
FROM customer_info
GROUP BY CustomerID
HAVING cnt > 1;
-- Result: CustomerID 15634602 and 15628319 have duplicates

-- Verify the duplicate rows
SELECT * FROM customer_info
WHERE CustomerID IN (15634602, 15628319);

-- Remove one duplicate per CustomerID
DELETE FROM customer_info
    WHERE CustomerID = 15634602
    LIMIT 1;

DELETE FROM customer_info
    WHERE CustomerID = 15628319
    LIMIT 1;

-- Confirm final row count after cleaning
SELECT COUNT(*) FROM customer_info;
-- Result: 10,000 clean rows ✓

-- ================================================================
-- SECTION 4: RELATIONAL DATABASE SETUP (FOREIGN KEY)
-- ================================================================

-- Add Primary Key to main table
ALTER TABLE bank1
    ADD PRIMARY KEY (CustomerID);

-- Add Foreign Key constraint to customer_info
ALTER TABLE customer_info
    ADD CONSTRAINT fk_customer
    FOREIGN KEY (CustomerID) REFERENCES bank1(CustomerID)
    ON DELETE CASCADE ON UPDATE CASCADE;

-- Preview cleaned data
SELECT * FROM bank1 LIMIT 3;

-- ================================================================
-- SECTION 5: EXPLORATORY DATA ANALYSIS (EDA)
-- ================================================================

-- -------------------------------------------
-- 5.1 Overall Churn Rate
-- -------------------------------------------
SELECT
    COUNT(*) AS total_customers,
    SUM(Exited) AS churned,
    ROUND(SUM(Exited) * 100.0 / COUNT(*), 2) AS churn_rate_pct
FROM bank1;
-- Result: 10,000 customers | 2,037 churned | 20.37% churn rate

-- -------------------------------------------
-- 5.2 Churn by Gender
-- -------------------------------------------
SELECT
    Gender,
    COUNT(*) AS total,
    SUM(Exited) AS churned,
    ROUND(SUM(Exited) * 100.0 / COUNT(*), 2) AS churn_rate_pct
FROM bank1
GROUP BY Gender
ORDER BY churn_rate_pct DESC;
-- Insight: Female 25.07% vs Male 16.46%

-- -------------------------------------------
-- 5.3 Churn by Geography
-- -------------------------------------------
SELECT
    Geography,
    COUNT(*) AS total,
    SUM(Exited) AS churned,
    ROUND(SUM(Exited) * 100.0 / COUNT(*), 2) AS churn_rate_pct
FROM bank1
GROUP BY Geography
ORDER BY churn_rate_pct DESC;
-- Insight: Germany 32.44% | Spain 16.67% | France 16.15%

-- -------------------------------------------
-- 5.4 Churn by Age Group
-- -------------------------------------------
SELECT
    CASE
        WHEN Age BETWEEN 18 AND 30 THEN '18-30'
        WHEN Age BETWEEN 31 AND 45 THEN '31-45'
        WHEN Age BETWEEN 46 AND 60 THEN '46-60'
        ELSE '60+'
    END AS age_group,
    COUNT(*) AS total,
    SUM(Exited) AS churned,
    ROUND(SUM(Exited) * 100.0 / COUNT(*), 2) AS churn_rate_pct
FROM bank1
GROUP BY age_group
ORDER BY churn_rate_pct DESC;
-- Insight: Age 46-60 has HIGHEST churn at 51.12%!

-- -------------------------------------------
-- 5.5 Churn by Tenure
-- -------------------------------------------
SELECT
    Tenure,
    COUNT(*) AS total,
    ROUND(SUM(Exited) * 100.0 / COUNT(*), 2) AS churn_rate_pct
FROM bank1
GROUP BY Tenure
ORDER BY Tenure;
-- Insight: Churn is fairly consistent across all tenure years (~17-23%)

-- -------------------------------------------
-- 5.6 Churn by Number of Products
-- -------------------------------------------
SELECT
    NumOfProducts,
    COUNT(*) AS total,
    ROUND(SUM(Exited) * 100.0 / COUNT(*), 2) AS churn_rate_pct
FROM bank1
GROUP BY NumOfProducts
ORDER BY NumOfProducts;
-- Insight: 3 products = 82.71% churn! 4 products = 100% churn (alarming)

-- -------------------------------------------
-- 5.7 Churn by Active Membership Status
-- -------------------------------------------
SELECT
    IsActiveMember,
    COUNT(*) AS total,
    ROUND(SUM(Exited) * 100.0 / COUNT(*), 2) AS churn_rate_pct
FROM bank1
GROUP BY IsActiveMember;
-- Insight: Inactive members churn at 26.85% vs Active at 14.27%

-- -------------------------------------------
-- 5.8 Churn by Credit Card Ownership
-- -------------------------------------------
SELECT
    HasCrCard,
    COUNT(*) AS total,
    ROUND(SUM(Exited) * 100.0 / COUNT(*), 2) AS churn_rate_pct
FROM bank1
GROUP BY HasCrCard;
-- Insight: Almost no difference (20.81% vs 20.18%) — credit card not a churn driver

-- -------------------------------------------
-- 5.9 Churn by Balance Segment
-- -------------------------------------------
SELECT
    CASE
        WHEN Balance = 0 THEN 'Zero Balance'
        WHEN Balance < 50000 THEN 'Low (< 50K)'
        WHEN Balance < 100000 THEN 'Medium (50K-100K)'
        ELSE 'High (100K+)'
    END AS balance_segment,
    COUNT(*) AS total,
    ROUND(SUM(Exited) * 100.0 / COUNT(*), 2) AS churn_rate_pct
FROM bank1
GROUP BY balance_segment
ORDER BY churn_rate_pct DESC;
-- Insight: Low balance customers churn the most (34.67%)

-- -------------------------------------------
-- 5.10 Churn by Credit Score Category
-- -------------------------------------------
SELECT
    CASE
        WHEN CreditScore < 580 THEN 'Poor (< 580)'
        WHEN CreditScore < 670 THEN 'Fair (580-669)'
        WHEN CreditScore < 740 THEN 'Good (670-739)'
        ELSE 'Excellent (740+)'
    END AS credit_category,
    COUNT(*) AS total,
    ROUND(SUM(Exited) * 100.0 / COUNT(*), 2) AS churn_rate_pct
FROM bank1
GROUP BY credit_category
ORDER BY churn_rate_pct DESC;
-- Insight: Poor credit score = highest churn (22.02%)

-- -------------------------------------------
-- 5.11 Churn by Estimated Salary Bracket
-- -------------------------------------------
SELECT
    CASE
        WHEN EstimatedSalary < 50000 THEN 'Low Income'
        WHEN EstimatedSalary < 100000 THEN 'Mid Income'
        ELSE 'High Income'
    END AS income_bracket,
    COUNT(*) AS total,
    ROUND(SUM(Exited) * 100.0 / COUNT(*), 2) AS churn_rate_pct
FROM bank1
GROUP BY income_bracket;
-- Insight: Salary has minimal impact on churn (~20% across all brackets)

-- -------------------------------------------
-- 5.12 High-Risk Segment: Geography x Gender
-- -------------------------------------------
SELECT
    Geography,
    Gender,
    ROUND(SUM(Exited) * 100.0 / COUNT(*), 2) AS churn_rate_pct,
    COUNT(*) AS total_customers
FROM bank1
GROUP BY Geography, Gender
ORDER BY churn_rate_pct DESC;
-- Insight: Germany Female = 37.55% (highest risk segment!)

-- -------------------------------------------
-- 5.13 High-Risk Segment: Germany + Age 46-60
-- -------------------------------------------
SELECT
    Geography,
    Gender,
    CASE WHEN Age BETWEEN 46 AND 60 THEN '46-60' ELSE 'Other' END AS age_group,
    COUNT(*) AS total,
    ROUND(SUM(Exited) * 100.0 / COUNT(*), 2) AS churn_rate_pct
FROM bank1
WHERE Geography = 'Germany'
GROUP BY Geography, Gender, age_group;
-- Insight: Germany Female 46-60 = 69.17% churn — CRITICAL segment!

-- ================================================================
-- END OF PROJECT
-- ================================================================
