-- HMDA 2019: Texas, home purchase loans.
-- Dataset includes only action_taken 1 and 3:
-- 1 = originated, 3 = denied.
-- Top 10 lenders by originated loan count.
-- Minimum 1000 applications per lender.
-- Rates apply only to the selected dataset.

SELECT lei,
	count(*) AS total_applications,
	count(
		CASE 
			WHEN action_taken = '1' THEN 1
		END
		) AS originated_loans, 
	count(
		CASE 
			WHEN action_taken = '3' THEN 1
		END
		) AS denied_applications,
	ROUND(
		count(CASE
			WHEN action_taken = '1' THEN 1
		END
	) * 100.0 / count(*), 2) AS origination_rate,
	ROUND( 
		count(CASE 
			WHEN action_taken ='3' THEN 1
		END
		) * 100.0 / count(*), 2) AS denial_rate
FROM raw.hmda_applications
GROUP BY lei
HAVING count(action_taken) >= 1000
ORDER BY originated_loans desc 
LIMIT 10;

