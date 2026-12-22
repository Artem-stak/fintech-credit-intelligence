-- HMDA lender-level interest rate quality report.
-- Analyze missing and anomalous interest rates.
-- Include lenders with at least 100 originated loans.
-- Rates above 100% are excluded from the adjusted
-- average but preserved for data quality analysis.

SELECT lei,
	count(*) AS total_loans,
	count(interest_rate_pct) AS known_rates,
	count(*) FILTER (WHERE interest_rate_pct IS NULL) AS unknown_rates,
	count(interest_rate_pct) FILTER(WHERE interest_rate_pct > 100.0) AS anomaly_rates,
	round(avg(interest_rate_pct)FILTER (WHERE interest_rate_pct <= 100),4) AS avg_valid_rate,
	round(count(*) FILTER(WHERE interest_rate_pct IS NULL) * 100.0 / nullif(count(*),0),2)
	AS unknown_rate_pct,
	round(count(*) FILTER(WHERE interest_rate_pct > 100.0) * 100.0 / nullif(count(interest_rate_pct),0),2)
	AS anomaly_rate_pct,
	round(avg(interest_rate_pct),4)
	AS avg_rate_all
FROM staging.hmda_applications_clean
WHERE action_taken = '1'
GROUP BY lei
HAVING count(*) >= 100
ORDER BY anomaly_rates DESC;