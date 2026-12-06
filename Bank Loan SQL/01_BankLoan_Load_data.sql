-- =====================================================================
-- Load_data.sql  |  Bank Loan Analysis
-- Creates the database/table and loads Loan_Data_Clean.csv (44,993 rows)
-- Run this script first.
-- =====================================================================

IF DB_ID('BankLoanAnalysis') IS NULL
    CREATE DATABASE BankLoanAnalysis;
GO

USE BankLoanAnalysis;
GO 

DROP TABLE IF EXISTS dbo.Loan_Data;
GO


CREATE TABLE Loan_Data
(
    person_age INT,
    person_gender VARCHAR(20),
    person_education VARCHAR(50),
    person_income DECIMAL(18,2),
    person_emp_exp INT,
    person_home_ownership VARCHAR(30),
    loan_amnt DECIMAL(18,2),
    loan_intent VARCHAR(50),
    loan_int_rate DECIMAL(10,2),
    loan_percent_income DECIMAL(10,4),
    cb_person_cred_hist_length INT,
    credit_score INT,
    previous_loan_defaults_on_file VARCHAR(10),
    loan_status INT
);

SELECT * FROM Loan_Data;

--Load data 
-- NOTE: BULK INSERT needs an absolute path that the SQL Server machine can read.
-- Replace D:\PRACTICE OF DA\Excel\Bank Loan Analysis\Loan_Data_Clean.csv below with the folder where you saved the CSV files from this repository.

SELECT COUNT(*) AS CurrentRows
FROM Loan_Data;

BULK INSERT dbo.Loan_Data
FROM 'D:\PRACTICE OF DA\Excel\Bank Loan Analysis\data\Loan_Data_Clean.csv'
WITH
(
    FORMAT = 'CSV',
    FIRSTROW = 2,
    FIELDQUOTE = '"',
    TABLOCK
);

SELECT COUNT(*) AS TotalRows
FROM Loan_Data;


