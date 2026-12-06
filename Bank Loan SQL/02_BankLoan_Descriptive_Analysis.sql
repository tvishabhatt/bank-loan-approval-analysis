-- =====================================================================
-- Descriptive_Analysis.sql  |  "What happened?"
-- loan_status: 1 = approved, 0 = rejected.
-- =====================================================================
USE BankLoanAnalysis
GO

-- 1.Total Application
SELECT COUNT(*) AS Total_Applications
FROM Loan_Data;

-- 2.Total Loan Amount
SELECT SUM(loan_amnt) AS Total_Loan_Amount
FROM Loan_Data;

-- 3.Average Loan Amount
SELECT AVG(loan_amnt) AS Average_Loan_Amount
FROM Loan_Data;

-- 4.Average Applicant Income
SELECT AVG(person_income) AS Average_Applicant_Income
FROM Loan_Data;

-- 5.Average Credit Score
SELECT AVG(credit_score) AS Average_Credit_Score
FROM Loan_Data;

-- 6.Average Interest Rate
SELECT AVG(loan_int_rate) AS Average_Interest_Rate
FROM Loan_Data;

-- 7.Average Loan % of Income
SELECT AVG(loan_percent_income) AS loan_percent_income
FROM Loan_Data;

-- Categorical analysis
-- Applications by gender:
SELECT 
    person_gender,
    COUNT(*) AS Application_Count
FROM Loan_Data
GROUP BY person_gender
ORDER BY Application_Count DESC;

-- Applications by education:
SELECT 
    person_education,
    COUNT(*) AS Application_Count
FROM Loan_Data
GROUP BY person_education
ORDER BY Application_Count DESC;

-- Applications by loan intent:
SELECT 
    loan_intent,
    COUNT(*) AS Application_Count
FROM Loan_Data
GROUP BY loan_intent
ORDER BY Application_Count DESC;

-- Applications by home ownership:
SELECT 
    person_home_ownership,
    COUNT(*) AS Application_Count
FROM Loan_Data
GROUP BY person_home_ownership
ORDER BY Application_Count DESC;