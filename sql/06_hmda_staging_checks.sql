-- 1. Data completeness and numeric ranges

SELECT
    COUNT(*) AS total_applications,
    COUNT(*) - COUNT(loan_amount_usd) AS missing_amount,
    COUNT(*) - COUNT(income_usd) AS missing_income,
    COUNT(*) - COUNT(interest_rate_pct) AS missing_rate,
    MIN(loan_amount_usd) AS min_loan_amount,
    MAX(loan_amount_usd) AS max_loan_amount,
    MIN(income_usd) AS min_income,
    MAX(income_usd) AS max_income,
    MIN(interest_rate_pct) AS min_rate,
    MAX(interest_rate_pct) AS max_rate
FROM staging.hmda_applications_clean;


-- 2. Potential data anomalies

SELECT
    COUNT(CASE WHEN income_usd < 0 THEN 1 END)
        AS negative_income,
    COUNT(CASE WHEN interest_rate_pct = 0 THEN 1 END)
        AS zero_rate,
    COUNT(CASE WHEN interest_rate_pct > 100 THEN 1 END)
        AS suspicious_rate
FROM staging.hmda_applications_clean;


-- 3. Investigation of suspicious interest rates

SELECT
    lei,
    action_taken,
    loan_amount_usd,
    income_usd,
    interest_rate_raw,
    interest_rate_pct
FROM staging.hmda_applications_clean
WHERE interest_rate_pct > 100
ORDER BY interest_rate_pct DESC;


-- 4. Interest rate statistics including anomalies

SELECT
    COUNT(*) AS total_loans,
    COUNT(interest_rate_pct) AS known_rates,
    ROUND(AVG(interest_rate_pct), 4) AS avg_rate,
    ROUND(CAST(PERCENTILE_CONT(0.5)
        WITHIN GROUP (ORDER BY interest_rate_pct)
        AS NUMERIC), 4) AS median_rate
FROM staging.hmda_applications_clean
WHERE action_taken = '1';


-- 5. Interest rate statistics excluding suspicious rates
-- Missing rates are retained in the total loan count.
-- Source values are not modified.

SELECT
    COUNT(*) AS total_loans,
    COUNT(interest_rate_pct) AS known_rates,
    ROUND(AVG(interest_rate_pct), 4) AS avg_rate,
    ROUND(CAST(PERCENTILE_CONT(0.5)
        WITHIN GROUP (ORDER BY interest_rate_pct)
        AS NUMERIC), 4) AS median_rate
FROM staging.hmda_applications_clean
WHERE action_taken = '1'
    AND (interest_rate_pct <= 100
         OR interest_rate_pct IS NULL);