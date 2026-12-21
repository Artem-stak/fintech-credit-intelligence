-- HMDA staging layer
-- Normalize numeric fields and missing values.
-- Preserve source interest rate for data quality checks.

CREATE SCHEMA IF NOT EXISTS staging;

CREATE OR REPLACE VIEW staging.hmda_applications_clean AS
SELECT
    activity_year,
    lei,
    state_code,
    loan_purpose,
    action_taken,
    CAST(loan_amount AS NUMERIC) AS loan_amount_usd,
    CAST(NULLIF(NULLIF(TRIM(income), 'NA'), '') AS NUMERIC)
        * 1000 AS income_usd,
    CAST(NULLIF(NULLIF(NULLIF(TRIM(interest_rate), 'NA'),
        'Exempt'), '') AS NUMERIC) AS interest_rate_pct,
    interest_rate AS interest_rate_raw
FROM raw.hmda_applications;