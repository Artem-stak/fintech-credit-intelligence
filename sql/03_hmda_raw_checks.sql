-- Validate HMDA dataset scope and record counts.
-- Expected: 482615 records, 2019, TX, loan_purpose = 1.
-- Expected action_taken values: 1 and 3.

SELECT
    activity_year,
    state_code,
    loan_purpose,
    action_taken,
    COUNT(*) AS total_applications
FROM raw.hmda_applications
GROUP BY activity_year, state_code, loan_purpose, action_taken;