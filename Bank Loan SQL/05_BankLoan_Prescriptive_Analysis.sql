-- =====================================================================
-- Prescriptive_Analysis.sql  |  "What should the lender do?"
-- loan_status: 1 = approved, 0 = rejected.
-- Recommendations are descriptive of this (synthetic) dataset, not real policy.
-- =====================================================================
USE BankLoanAnalysis;
GO

-- 1. Recommendation by previous-default history
SELECT
    previous_loan_defaults_on_file AS Previous_Default,
    COUNT(*) AS Total_Applications,
    SUM(CASE WHEN loan_status = 1 THEN 1 ELSE 0 END) AS Approved_Applications,
    CAST(100.0 * AVG(CAST(loan_status AS FLOAT)) AS DECIMAL(5,2)) AS Approval_Rate,
    CASE
        WHEN previous_loan_defaults_on_file = 'Yes'
        THEN 'Auto-flag: no approvals on record, route to enhanced manual review'
        ELSE 'Standard review'
    END AS Recommended_Action
FROM Loan_Data
GROUP BY previous_loan_defaults_on_file;
-- Ans: 0% of applicants with a previous default were approved, so they should be
-- flagged for enhanced review rather than passed through the standard route.


-- 2. Recommendation by loan-to-income band
SELECT
    CASE
        WHEN loan_percent_income <  0.10 THEN '1) under 10%'
        WHEN loan_percent_income <  0.20 THEN '2) 10-20%'
        WHEN loan_percent_income <  0.30 THEN '3) 20-30%'
        ELSE                                  '4) 30% and above'
    END AS Loan_to_Income_Band,
    COUNT(*) AS Total_Applications,
    CAST(100.0 * AVG(CAST(loan_status AS FLOAT)) AS DECIMAL(5,2)) AS Approval_Rate
FROM dbo.Loan_Data
GROUP BY
    CASE
        WHEN loan_percent_income <  0.10 THEN '1) under 10%'
        WHEN loan_percent_income <  0.20 THEN '2) 10-20%'
        WHEN loan_percent_income <  0.30 THEN '3) 20-30%'
        ELSE                                  '4) 30% and above'
    END
ORDER BY Loan_to_Income_Band;
-- Ans: Approval rises with loan-to-income in this data. Use it together with other
-- factors; do not treat a high ratio as a standalone reject rule.


-- 3. Recommended action from the baseline prediction (Predictive_Analysis.sql)
SELECT
    CASE WHEN Predicted_Status = 1 THEN 'Likely approved' ELSE 'Likely rejected' END AS Baseline_Prediction,
    COUNT(*) AS Application_Count,
    CAST(100.0 * AVG(CAST(Actual_Status AS FLOAT)) AS DECIMAL(5,2)) AS Actual_Approval_Rate,
    CASE
        WHEN Predicted_Status = 1 THEN 'Fast-track to standard approval review'
        ELSE 'Manual review only if applicant has no previous default'
    END AS Recommended_Action
FROM dbo.vw_Baseline_Prediction
GROUP BY Predicted_Status
ORDER BY Predicted_Status DESC;
-- Ans: The group the baseline calls "likely approved" is actually approved 62.47% of the time,
-- versus 10.17% for the "likely rejected" group and 22.23% overall, so it is a sensible fast-track pool. The baseline is a
-- decision aid, not a replacement for human review.
