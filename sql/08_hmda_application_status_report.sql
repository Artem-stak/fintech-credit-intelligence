-- HMDA application status report.
-- Enrich applications with action status descriptions.
-- Analyze application counts, loan amounts and data completeness.
-- LEFT JOIN preserves applications without matching status codes.


SELECT h.action_taken,
d.action_name,
    COUNT(*) AS total_applications,
    count(d.action_name)  AS matched_applications, 
    count(*) FILTER (WHERE d.action_code IS NULL) AS  unmatched_applications,
    sum(loan_amount_usd) AS total_loan_amount,
    round(avg(loan_amount_usd),2) AS avg_loan_amount,
    count(loan_amount_usd) AS known_amounts,
    count(*) FILTER (WHERE h.loan_amount_usd is NULL) AS unknown_amounts
FROM staging.hmda_applications_clean AS h
left JOIN (
    VALUES
        ('1', 'Loan originated'),
        ('3', 'Application denied')
) AS d(action_code, action_name)
    ON h.action_taken  = d.action_code 
GROUP BY h.action_taken, d.action_name
ORDER BY total_applications DESC;