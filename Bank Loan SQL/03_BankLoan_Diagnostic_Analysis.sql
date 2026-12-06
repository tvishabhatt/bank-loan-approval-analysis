-- =====================================================================
-- Diagnostic_Analysis.sql  |  "Why / which factors relate to approval?"
-- loan_status: 1 = loan APPROVED, 0 = loan REJECTED (overall approval 22.23%)
-- All numeric groups use equal-sized quintiles (NTILE) so every group has
-- ~9,000 rows and the approval rates are comparable.
-- =====================================================================

USE BankLoanAnalysis;


-- 1.Does previous loan default affect loan approval?
SELECT  previous_loan_defaults_on_file AS Previous_Default,
        COUNT(*) AS Total_Applications,
        SUM(CASE WHEN loan_status = 1 THEN 1 ELSE 0 END) AS Approved_Application,
        CAST(100.0* AVG(CAST (loan_status AS FLOAT)) AS DECIMAL(5,2)) AS Approval_Rate
FROM Loan_Data
GROUP BY previous_loan_defaults_on_file;

-- Ans: Applicants with no previous loan default had a 45.17% approval rate,
-- while applicants with a previous default had a 0% approval rate. 
-- This indicates that previous default history is strongly associated with
-- loan approval outcomes in this dataset.


-- 2. Does applicant income affect approval?  (income quintiles)
WITH income_quintile AS
(
    SELECT *, NTILE(5) OVER (ORDER BY person_income) AS Income_quintile
    FROM Loan_Data
)
SELECT
    Income_quintile,
    MIN(person_income) AS Min_Income,
    MAX(person_income) AS Max_Income,
    COUNT(*)           AS Applications,
    CAST(100.0 * AVG(CAST(loan_status AS FLOAT)) AS DECIMAL(5,2)) AS Approval_rate
FROM income_quintile
GROUP BY Income_quintile
ORDER BY Income_quintile;
-- Ans: Approval falls steadily as income rises: about 44% in the lowest-income
-- fifth (up to ~43k) to about 9% in the highest-income fifth (above ~104k).
-- Median income is ~67k, so fixed 5k-30k bands (used earlier) put 94% of rows
-- in one group and were replaced with quintiles.


-- 3.Does the size of the requested loan relate to approval?
WITH loan_quintile AS
(
    SELECT *, NTILE(5) OVER (ORDER BY loan_amnt) AS Loan_quintile
    FROM dbo.Loan_Data
)
SELECT
    Loan_quintile,
    MIN(loan_amnt) AS Min_Loan,
    MAX(loan_amnt) AS Max_Loan,
    COUNT(*)       AS Applications,
    CAST(100.0 * AVG(CAST(loan_status AS FLOAT)) AS DECIMAL(5,2)) AS Approval_rate
FROM loan_quintile
GROUP BY Loan_quintile
ORDER BY Loan_quintile;
-- Ans: Approval is 18-22% for the four smaller-loan fifths and jumps to about 32% in the
-- largest-loan fifth (above ~14.5k). The relationship is not a straight line.


-- 4. Does Loan Intent Affect Approval?
SELECT loan_intent,
       COUNT(*) AS Application_Count,
       SUM(CASE WHEN loan_status = 1 THEN 1 ELSE 0 END)     AS Approved_Applications,
       CAST(100.0 * AVG(CAST(loan_status AS FLOAT)) AS DECIMAL(5,2)) AS Approval_Rate
FROM Loan_Data
GROUP BY loan_intent
ORDER BY Approval_Rate DESC;

-- Ans:Loan intent shows a noticeable association with loan approval.
-- Debt Consolidation has the highest approval rate at 30.27%,
-- while Venture has the lowest approval rate at 14.43%.
-- This suggests that approval outcomes vary depending on the
-- stated purpose of the loan. However, loan intent alone does not
-- necessarily determine approval, as other applicant and loan
-- characteristics may also influence the decision.

-- 5.Does an applicant's home ownership status affect loan approval?
SELECT 
       person_home_ownership,
       COUNT(*) AS Application_Count,
       SUM(CASE WHEN loan_status = 1 THEN 1 ELSE 0 END)     AS Approved_Applications,
       CAST(100.0 * AVG(CAST(loan_status AS FLOAT)) AS DECIMAL(5,2)) AS Approval_Rate
FROM Loan_Data
GROUP BY person_home_ownership
ORDER BY Approval_Rate DESC;
-- Ans: Home ownership shows a noticeable association with loan approval.
-- Rent applicants had a 32.40% approval rate, while Mortgage and Own
-- applicants had lower approval rates of 11.60% and 7.52%, respectively.
-- The Other category had a 33.33% approval rate, but it contains only
-- 117 applications, so this result should be interpreted cautiously.
-- Home ownership alone does not determine loan approval, as other factors
-- may also influence the outcome.

-- 6.Does credit score affect loan approval?
WITH credit_quintile AS
(
    SELECT *, NTILE(5) OVER (ORDER BY credit_score) AS Credit_quintile
    FROM Loan_Data
)
SELECT
    Credit_quintile,
    MIN(credit_score) AS Min_score,
    MAX(credit_score) AS Max_score,
    COUNT(*)          AS Applications,
    CAST(100.0 * AVG(CAST(loan_status AS FLOAT)) AS DECIMAL(5,2)) AS Approval_rate
FROM credit_quintile
GROUP BY Credit_quintile
ORDER BY Credit_quintile;
-- Ans: Approval is ~22% in every credit-score quintile, so credit score carries
-- almost no signal here. The highest score is 784, so the usual "Excellent"
-- (800+) band is empty. Real approval data would not behave like this, which is
-- one reason this dataset is treated as synthetic (see README).

-- 7. Does loan-to-income ratio affect approval?
SELECT
    CASE
        WHEN loan_percent_income <  0.10 THEN '1) under 10%'
        WHEN loan_percent_income <  0.20 THEN '2) 10-20%'
        WHEN loan_percent_income <  0.30 THEN '3) 20-30%'
        ELSE                                  '4) 30% and above'
    END AS Loan_to_Income_Band,
    COUNT(*) AS Applications,
    CAST(100.0 * AVG(CAST(loan_status AS FLOAT)) AS DECIMAL(5,2)) AS Approval_rate
FROM Loan_Data
GROUP BY
    CASE
        WHEN loan_percent_income <  0.10 THEN '1) under 10%'
        WHEN loan_percent_income <  0.20 THEN '2) 10-20%'
        WHEN loan_percent_income <  0.30 THEN '3) 20-30%'
        ELSE                                  '4) 30% and above'
    END
ORDER BY Loan_to_Income_Band;
-- Ans: Approval RISES with loan-to-income (about 12% under 10%, about 73% at 30%+).
-- That is the opposite of how real lenders behave, which is another sign of synthetic data.