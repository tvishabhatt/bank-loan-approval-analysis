-- =====================================================================
-- Predictive_Analysis.sql  |  "Can applicant data predict loan approval?"
-- loan_status: 1 = approved, 0 = rejected.   Baseline to beat: 77.8% of
-- applications are rejected, so "reject everyone" is already 77.8% accurate.
--
-- This file is a transparent SQL BASELINE RULE. The real model is the
-- logistic regression in notebook/Loan_Approval_Model.ipynb.
-- ==========================================
USE BankLoanAnalysis;
GO

CREATE OR ALTER VIEW dbo.vw_Baseline_Prediction AS
SELECT
    loan_status AS Actual_Status,
    previous_loan_defaults_on_file,
    loan_percent_income,
    CASE
        WHEN previous_loan_defaults_on_file = 'Yes' THEN 0     -- 0% approved historically
        WHEN loan_percent_income >= 0.15           THEN 1
        ELSE 0
    END AS Predicted_Status
FROM Loan_Data;


-- 1. Confusion matrix
SELECT Predicted_Status, Actual_Status, COUNT(*) AS Application_Count
FROM dbo.vw_Baseline_Prediction
GROUP BY Predicted_Status, Actual_Status
ORDER BY Predicted_Status, Actual_Status;

-- 2. Accuracy, precision, recall, F1
WITH m AS
(
    SELECT
        SUM(CASE WHEN Predicted_Status = 1 AND Actual_Status = 1 THEN 1 ELSE 0 END) AS TP,
        SUM(CASE WHEN Predicted_Status = 1 AND Actual_Status = 0 THEN 1 ELSE 0 END) AS FP,
        SUM(CASE WHEN Predicted_Status = 0 AND Actual_Status = 1 THEN 1 ELSE 0 END) AS FN,
        SUM(CASE WHEN Predicted_Status = 0 AND Actual_Status = 0 THEN 1 ELSE 0 END) AS TN
    FROM dbo.vw_Baseline_Prediction
)
SELECT
    TP, FP, FN, TN,
    CAST(100.0 * (TP + TN) / (TP + FP + FN + TN)            AS DECIMAL(5,2)) AS Accuracy_pct,
    CAST(100.0 * TP / NULLIF(TP + FP, 0)                    AS DECIMAL(5,2)) AS Precision_pct,
    CAST(100.0 * TP / NULLIF(TP + FN, 0)                    AS DECIMAL(5,2)) AS Recall_pct,
    CAST(100.0 * 2 * TP / NULLIF(2 * TP + FP + FN, 0)       AS DECIMAL(5,2)) AS F1_pct
FROM m;
-- Ans: The rule "no previous default AND loan-to-income >= 15%" reaches about
-- 83.5% accuracy, 62.5% precision, 64.8% recall and F1 63.6% on all 44,993 rows.
-- It beats the 77.8% "reject everyone" baseline using only two columns.
-- The logistic regression in Python (ROC-AUC 0.93, recall 91% without interest
-- rate) finds many more of the real approvals; the SQL rule is more precise.
-- Both are compared in the notebook and the README.