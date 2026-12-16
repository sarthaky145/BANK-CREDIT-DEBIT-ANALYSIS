create database bank_data;
USE bank_data;
CREATE TABLE IF NOT EXISTS bank_transaction_clean (
    `Customer ID` VARCHAR(50),
    `Customer Name` VARCHAR(100),
    `Account Number` VARCHAR(50),
    `Transaction Date` DATE,
    `Transaction Type` VARCHAR(20),
    `Amount` DECIMAL(15,2),
    `Balance` DECIMAL(15,2),
    `Description` VARCHAR(255),
    `Branch` VARCHAR(100),
    `Transaction Method` VARCHAR(50),
    `Currency` VARCHAR(10),
    `Bank Name` VARCHAR(100)
);

LOAD DATA INFILE 'C:/ProgramData/MySQL/MySQL Server 8.0/Uploads/C&D FOR SQL.csv'
INTO TABLE bank_transaction_clean
FIELDS TERMINATED BY ',' 
ENCLOSED BY '"'
LINES TERMINATED BY '\r\n'
IGNORE 1 ROWS
(
    `Customer ID`, 
    `Customer Name`, 
    `Account Number`, 
    @transaction_date, 
    `Transaction Type`, 
    `Amount`, 
    `Balance`, 
    `Description`, 
    `Branch`, 
    `Transaction Method`, 
    `Currency`, 
    `Bank Name`
)
SET `Transaction Date` = STR_TO_DATE(@transaction_date, '%d-%m-%Y');
SHOW tables;
describe bank_transaction_clean;

-- KPI (KEY PERFORMANCE INDIACTOR - A measure used to evaluate the performance of an organization or project).

-- KPI 1: TOTAL Amount (representing the overall transaction amount in our dataset.)
SELECT 
    CONCAT('Rs. ', FORMAT(SUM(Amount) /1000000,2),' M') AS Total_Amount 
FROM bank_transaction_clean;

-- KPI 2: Total Credit Amount (Total amount received or credited through the transactions.)
SELECT 
    CONCAT('Rs. ', FORMAT(SUM(Amount)/1000000,2),' M') AS Total_Credit_Amount
FROM bank_transaction_clean
WHERE `Transaction Type` = 'Credit';

-- KPI 3: Total Debit Amount (Represents the total amount debited from the accounts.)
SELECT 
    CONCAT('Rs. ', FORMAT(SUM(Amount), 2)) AS Total_Debit_Amount
FROM bank_transaction_clean
WHERE `Transaction Type` = 'Debit';
-- KPI 4: Credit to Debit Ratio (Calculated by dividing the total credit amount by the total debit amount.)
SELECT 
    ROUND(
        SUM(CASE WHEN `Transaction Type` = 'Credit' THEN amount ELSE 0 END) /
        NULLIF(SUM(CASE WHEN `Transaction Type` = 'Debit' THEN amount ELSE 0 END), 0), 
        2
    ) AS Credit_to_Debit_Ratio
FROM bank_transaction_clean;

-- KPI 5: Net Transaction Amount (Calculated by subtracting the total debit amount from the total credit amount.)
SELECT 
    SUM(CASE 
        WHEN `Transaction Type` = 'Credit' THEN amount
        WHEN `Transaction Type` = 'Debit' THEN -amount
        ELSE 0
    END) AS Net_Transaction_Amount
FROM bank_transaction_clean;

-- KPI 6: Account Activity Ratio (The level of transaction activity compared with the account balance.)
SELECT 
    ROUND(
        COUNT(*) * 1.0 / COUNT(DISTINCT `Account Number`), 
        2
    ) AS Account_Activity_Ratio
FROM bank_transaction_clean;

-- Transaction Method Wise Count (Shows the distribution of transactions based on the transaction method.)
SELECT 
    `Transaction Method`,
    COUNT(*) AS transaction_count,
    CONCAT('Rs. ', FORMAT(SUM(Amount)/1000000,2),' M') AS total_amount
FROM bank_transaction_clean
GROUP BY `Transaction Method`
ORDER BY transaction_count DESC;

-- Visual 3: Monthly Transaction Amount (Shows the Month-wise Transactions Amounts by Banks) // JAN - HIGHEST // DECEMBER - LOWEST 
SELECT 
    YEAR(`Transaction Date`) AS Year,
    MONTHNAME(`Transaction Date`) AS Month,
    CONCAT('Rs. ', FORMAT(SUM(Amount) ,2)) AS Total_Amount
FROM bank_transaction_clean
GROUP BY YEAR(`Transaction Date`), MONTH(`Transaction Date`), MONTHNAME(`Transaction Date`)
ORDER BY YEAR(`Transaction Date`), MONTH(`Transaction Date`);

-- Visual 4: Branch-wise Transaction Amount (transaction amount across different Branches.)
SELECT branch,
 CONCAT('Rs. ', FORMAT(SUM(Amount) ,2)) AS Total_Transaction_Amount
FROM bank_transaction_clean
GROUP BY branch
ORDER BY Total_Transaction_Amount DESC;

-- Visual 5: Bank-wise Transaction Count (transaction amount across different Banks.) // 50k + Txn counts except 'PNB & HDFC'
SELECT 
    `Bank Name`, 
    COUNT(*) AS Transaction_Count,
    CONCAT('Rs. ', FORMAT(SUM(Amount), 2)) AS Total_Amount
FROM bank_transaction_clean
GROUP BY `Bank Name`
ORDER BY Transaction_Count DESC;

-- Visual 6: Daily Transaction Trend
SELECT 
    `Transaction Date`,
    COUNT(*) AS Total_Transactions,
    CONCAT('Rs. ', FORMAT(SUM(Amount), 2)) AS Total_Amount
FROM bank_transaction_clean
GROUP BY `Transaction Date`
ORDER BY `Transaction Date` ASC;

-- Visual 7: Risk Flag-wise Transaction Count
SELECT 
    CASE 
        WHEN Amount > 3500 THEN 'High Risk'
        ELSE 'Low Risk'
    END AS risk_flag,
    COUNT(*) AS Transaction_Count,
    CONCAT('Rs. ', FORMAT(SUM(Amount), 2)) AS Total_Amount
FROM bank_transaction_clean
GROUP BY 
    CASE 
        WHEN Amount > 3500 THEN 'High Risk'
        ELSE 'Low Risk'
    END
ORDER BY Transaction_Count DESC;