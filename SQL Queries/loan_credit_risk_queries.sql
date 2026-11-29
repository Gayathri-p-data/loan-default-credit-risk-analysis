USE credit_risk_db;


-- 1. Default rate by employment length
-- Say: "Does a short job history raise the risk of default?"
SELECT CASE
           WHEN person_emp_length <= 1 THEN '0-1 years'
           WHEN person_emp_length <= 5 THEN '2-5 years'
           ELSE 'Above 5 years'
       END AS employment_group,
       COUNT(*) AS total_loans,
       ROUND(AVG(loan_status) * 100, 2) AS default_rate_pct
FROM loan_data_clean
GROUP BY employment_group
ORDER BY default_rate_pct DESC;

-- 2. Default rate by interest rate band
-- Say: "Do loans with a higher interest rate default more?"
SELECT CASE
           WHEN loan_int_rate < 8  THEN 'Under 8%'
           WHEN loan_int_rate < 12 THEN '8%-12%'
           WHEN loan_int_rate < 16 THEN '12%-16%'
           ELSE '16% and above'
       END AS rate_band,
       COUNT(*) AS total_loans,
       ROUND(AVG(loan_status) * 100, 2) AS default_rate_pct
FROM loan_data_clean
GROUP BY rate_band
ORDER BY default_rate_pct;

-- 3. Default rate of the highest-risk profile
-- Say: "How risky are customers who rent, earn under 30k and have grade D or worse, compared with everyone else?"
SELECT CASE
           WHEN person_home_ownership = 'RENT'
            AND person_income < 30000
            AND loan_grade IN ('D','E','F','G') THEN 'Rent + low income + grade D to G'
           ELSE 'All other customers'
       END AS customer_profile,
       COUNT(*) AS total_loans,
       ROUND(AVG(loan_status) * 100, 2) AS default_rate_pct
FROM loan_data_clean
GROUP BY customer_profile
ORDER BY default_rate_pct DESC;

-- 4. Portfolio summary 
-- Say: Size of the data, number of defaults, default rate, and the average loan, income and interest rate.
SELECT COUNT(*)                          AS total_loans,
       SUM(loan_status)                  AS total_defaults,
       ROUND(AVG(loan_status) * 100, 2)  AS default_rate_pct,
       ROUND(AVG(loan_amnt), 0)          AS avg_loan,
       ROUND(AVG(person_income), 0)      AS avg_income,
       ROUND(AVG(loan_int_rate), 2)      AS avg_rate
FROM loan_data_clean;

-- 5. Default rate by loan-to-income level
-- Say: "Do loans that take a bigger share of income default more?"
SELECT CASE
           WHEN loan_percent_income < 0.10 THEN 'Low (under 10%)'
           WHEN loan_percent_income < 0.20 THEN 'Medium (10%-20%)'
           WHEN loan_percent_income < 0.30 THEN 'High (20%-30%)'
           ELSE 'Very high (30%+)'
       END AS loan_to_income_level,
       COUNT(*) AS total_loans,
       ROUND(AVG(loan_status) * 100, 2) AS default_rate_pct
FROM loan_data_clean
GROUP BY loan_to_income_level
ORDER BY default_rate_pct;

-- 6. Find wrong values (impossible age or job length)
SELECT * FROM loan_data_clean
WHERE person_age > 100 OR person_emp_length > 60;

-- 7. Riskiest combinations of loan purpose and home ownership
-- Say: "Which purpose and home ownership combinations are riskiest? Small groups are ignored."
SELECT loan_intent,
       person_home_ownership,
       COUNT(*) AS total_loans,
       ROUND(AVG(loan_status) * 100, 2) AS default_rate_pct
FROM loan_data_clean
GROUP BY loan_intent, person_home_ownership
HAVING COUNT(*) >= 50
ORDER BY default_rate_pct DESC
LIMIT 5;

-- 8. Average interest rate and loan-to-income by loan grade
-- Say: "Does a worse grade mean a higher interest rate?"
SELECT loan_grade,
       COUNT(*) AS total_loans,
       ROUND(AVG(loan_int_rate), 2)            AS avg_interest_rate,
       ROUND(AVG(loan_percent_income) * 100, 1) AS avg_loan_to_income_pct
FROM loan_data_clean
GROUP BY loan_grade
ORDER BY loan_grade;

-- 9. Default rate by loan purpose
-- Say: "Which loan purpose is the riskiest?"
SELECT loan_intent,
       COUNT(*) AS total_loans,
       ROUND(AVG(loan_status) * 100, 2) AS default_rate_pct
FROM loan_data_clean
GROUP BY loan_intent
ORDER BY default_rate_pct DESC;

-- 10. Default rate by loan grade
-- Say: "Does the default rate rise as the grade gets worse?"
SELECT loan_grade,
       COUNT(*) AS total_loans,
       ROUND(AVG(loan_status) * 100, 2) AS default_rate_pct
FROM loan_data_clean
GROUP BY loan_grade
ORDER BY loan_grade;

-- 11. Default rate by home ownership
-- Say: Do renters default more than owners?
SELECT person_home_ownership,
       COUNT(*) AS total_loans,
       ROUND(AVG(loan_status) * 100, 2) AS default_rate_pct
FROM loan_data_clean
GROUP BY person_home_ownership
ORDER BY default_rate_pct DESC;

-- 12. Default rate by past default (Y or N)
-- Say: Do people who defaulted before default again?
SELECT cb_person_default_on_file,
       COUNT(*) AS total_loans,
       ROUND(AVG(loan_status) * 100, 2) AS default_rate_pct
FROM loan_data_clean
GROUP BY cb_person_default_on_file;

-- 13. DISTINCT: the different values in a column
-- Say: How many different loan purposes and grades exist?
SELECT DISTINCT loan_intent FROM loan_data_clean;

SELECT COUNT(DISTINCT loan_intent) AS purposes,
       COUNT(DISTINCT loan_grade)  AS grades
FROM loan_data_clean;

-- 14. Defaulters vs non-defaulters (many averages together)
-- Say: Do defaulters have lower income and higher interest?
SELECT loan_status,
       ROUND(AVG(loan_amnt), 0)     AS avg_loan,
       ROUND(AVG(person_income), 0) AS avg_income,
       ROUND(AVG(loan_int_rate), 2) AS avg_rate
FROM loan_data_clean
GROUP BY loan_status;

-- 15. WHERE + ORDER BY + LIMIT: top 5 purposes by number of defaults
-- Say: Where do most defaults come from?
SELECT loan_intent, COUNT(*) AS total_defaults
FROM loan_data_clean
WHERE loan_status = 1
GROUP BY loan_intent
ORDER BY total_defaults DESC
LIMIT 5;

-- 16. HAVING: filter after grouping
-- Say: Which grades have more than 50% default?
SELECT loan_grade,
       ROUND(AVG(loan_status) * 100, 2) AS default_rate_pct
FROM loan_data_clean
GROUP BY loan_grade
HAVING AVG(loan_status) > 0.5;

-- 17. Default rate by age group
-- Say: I made age groups and compared their risk.
SELECT CASE
           WHEN person_age < 25 THEN 'Under 25'
           WHEN person_age BETWEEN 25 AND 34 THEN '25-34'
           WHEN person_age BETWEEN 35 AND 44 THEN '35-44'
           WHEN person_age BETWEEN 45 AND 100 THEN '45+'
           ELSE 'Invalid age'
       END AS age_group,
       COUNT(*) AS total_loans,
       ROUND(AVG(loan_status) * 100, 2) AS default_rate_pct
FROM loan_data_clean
GROUP BY age_group
ORDER BY default_rate_pct DESC;

-- 18. Default rate by income group
-- Say: I made income groups and compared their risk.
SELECT CASE
           WHEN person_income < 30000 THEN 'Low (under 30k)'
           WHEN person_income < 60000 THEN 'Medium (30k-60k)'
           WHEN person_income < 100000 THEN 'High (60k-100k)'
           ELSE 'Very high (100k+)'
       END AS income_group,
       COUNT(*) AS total_loans,
       ROUND(AVG(loan_status) * 100, 2) AS default_rate_pct
FROM loan_data_clean
GROUP BY income_group
ORDER BY default_rate_pct DESC;

-- 19. BETWEEN + AND: medium loans with a high interest rate
-- Say: How risky are loans of 5,000-10,000 with interest above 12%?
SELECT COUNT(*) AS total_loans,
       ROUND(AVG(loan_status) * 100, 2) AS default_rate_pct
FROM loan_data_clean
WHERE loan_amnt BETWEEN 5000 AND 10000
  AND loan_int_rate > 12;

-- 20. IN + LIKE: pick some loan purposes
-- Say: I compared only the purposes starting with HOME, plus MEDICAL and EDUCATION.
SELECT loan_intent,
       COUNT(*) AS total_loans,
       ROUND(AVG(loan_status) * 100, 2) AS default_rate_pct
FROM loan_data_clean
WHERE loan_intent LIKE 'HOME%'
   OR loan_intent IN ('MEDICAL', 'EDUCATION')
GROUP BY loan_intent;

-- 21. MIN, MAX, SUM for each grade
-- Say: Smallest, biggest and total money lent for each grade.
SELECT loan_grade,
       MIN(loan_amnt) AS smallest_loan,
       MAX(loan_amnt) AS biggest_loan,
       SUM(loan_amnt) AS total_lent
FROM loan_data_clean
GROUP BY loan_grade
ORDER BY loan_grade;

-- 22. IS NULL: check for missing values
-- Say: "I checked that no values are missing." (Result should be 0)
SELECT COUNT(*) AS missing_values
FROM loan_data_clean
WHERE loan_int_rate IS NULL
   OR person_emp_length IS NULL;


-- 23. SUBQUERY: defaulted loans bigger than the average loan
-- Say: "First it finds the average loan, then counts bigger defaulted loans."
SELECT COUNT(*) AS big_defaulted_loans
FROM loan_data_clean
WHERE loan_status = 1
  AND loan_amnt > (SELECT AVG(loan_amnt) FROM loan_data);

-- 24. SUBQUERY: default rate of below-average income customers
-- Say: "Do people earning less than average default more?"
SELECT COUNT(*) AS total_loans,
       ROUND(AVG(loan_status) * 100, 2) AS default_rate_pct
FROM loan_data
WHERE person_income < (SELECT AVG(person_income) FROM loan_data);

-- 25. CTE (WITH): purposes above 50% default
-- Say: "I first made a small temporary table, then filtered it."
WITH purpose_rate AS (
    SELECT loan_intent,
           ROUND(AVG(loan_status) * 100, 2) AS default_rate_pct
    FROM loan_data_clean
    GROUP BY loan_intent
)
SELECT *
FROM purpose_rate
WHERE default_rate_pct > 50
ORDER BY default_rate_pct DESC;

-- 26. WINDOW FUNCTION RANK: rank the purposes by risk
-- Say: "Rank 1 is the riskiest purpose."
SELECT loan_intent,
       ROUND(AVG(loan_status) * 100, 2) AS default_rate_pct,
       RANK() OVER (ORDER BY AVG(loan_status) DESC) AS risk_rank
FROM loan_data_clean
GROUP BY loan_intent;

-- 27. WINDOW FUNCTION ROW_NUMBER: 3 biggest loans in each grade
-- Say: "I numbered the loans inside each grade and kept the top 3."
WITH ranked AS (
    SELECT loan_grade, loan_amnt, loan_status,
           ROW_NUMBER() OVER (PARTITION BY loan_grade
                              ORDER BY loan_amnt DESC) AS rn
    FROM loan_data_clean
)
SELECT loan_grade, loan_amnt, loan_status
FROM ranked
WHERE rn <= 3
ORDER BY loan_grade, rn;


-- 28. JOIN: connect two tables
-- Say: "I made a small table with the meaning of each grade and joined it."
CREATE TABLE grade_info (
    loan_grade CHAR(1) PRIMARY KEY,
    grade_meaning VARCHAR(30)
);

INSERT INTO grade_info VALUES
('A','Excellent'), ('B','Good'), ('C','Average'),
('D','Below average'), ('E','Poor'), ('F','Very poor'), ('G','Worst');

SELECT g.loan_grade, g.grade_meaning,
       COUNT(*) AS total_loans,
       ROUND(AVG(l.loan_status) * 100, 2) AS default_rate_pct
FROM loan_data l
JOIN grade_info g ON l.loan_grade = g.loan_grade
GROUP BY g.loan_grade, g.grade_meaning
ORDER BY g.loan_grade;

-- 29. VIEW: save a query as a virtual table
-- Say: "I saved the high-risk customers (grade D or worse) as a view."
DROP VIEW IF EXISTS high_risk_customers;

CREATE VIEW high_risk_customers AS
SELECT *
FROM loan_data
WHERE loan_grade IN ('D','E','F','G');

SELECT COUNT(*) AS customers,
       ROUND(AVG(loan_status) * 100, 2) AS default_rate_pct
FROM high_risk_customers;

-- 30. CREATE TABLE AS, UPDATE, DELETE: clean a COPY of the data
-- Say: "I cleaned a copy, so the original data stays safe."
CREATE TABLE loan_data_clean AS
SELECT * FROM loan_data;

SET SQL_SAFE_UPDATES = 0;

UPDATE loan_data_clean
SET loan_intent = 'DEBT CONSOLIDATION'
WHERE loan_intent = 'DEBTCONSOLIDATION';

DELETE FROM loan_data_clean
WHERE person_age > 100 OR person_emp_length > 60;

SET SQL_SAFE_UPDATES = 1;

SELECT COUNT(*) AS rows_after_cleaning FROM loan_data_clean;

SELECT COUNT(*) FROM information_schema.columns WHERE table_name = 'loan_data';

   
   




