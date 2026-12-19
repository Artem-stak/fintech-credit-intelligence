SELECT interest_rate ,
	count(*) AS total_applications,
FROM raw.hmda_applications 
WHERE action_taken = '3'
GROUP BY interest_rate
ORDER BY applications DESC
LIMIT 10;


SELECT action_taken,
	count(*) AS total_application,
	count(CASE
		WHEN NULLIF(NULLIF(TRIM(loan_amount),'NA'),'') IS  NULL THEN 1
	END
	) AS missing_loan_amount,
	count(CASE
		WHEN NULLIF(NULLIF(TRIM(income),'NA'),'') IS NULL THEN 1
	END
	) AS missing_income, 
	count(CASE
		WHEN NULLIF(NULLIF(TRIM(interest_rate),'NA'),'') IS NULL THEN 1
	END
	) AS missing_interest_rate,
	count(CASE
		WHEN TRIM(interest_rate) = 'Exempt' THEN 1 
	END
	)  AS exempt_interest_rate,
	count(CASE
		WHEN NULLIF(NULLIF(NULLIF(TRIM(interest_rate),'NA'),'Exempt'),'') IS NULL THEN 1
	END
	) AS unavailable_interest_rate
FROM raw.hmda_applications
GROUP BY action_taken;
