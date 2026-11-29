# Loan Details and Credit Risk Analysis

Finding which borrowers are most likely to default, using MySQL, Python and Power BI.

## Dataset
Kaggle credit risk data: 4,995 loans after cleaning, 12 columns. The target is `loan_status` (1 = default, 0 = paid back).

## What I did
- **MySQL:** 30 queries (GROUP BY, CASE WHEN, subqueries, CTEs, window functions, JOIN). Query 30 creates the cleaned table `loan_data_clean` (4,995 rows)
- **Python:** 10 charts and 3 models. Logistic Regression was the best at 74.4% accuracy
- **Power BI:** 3 dashboards (Overview, Risk Analysis, Customer Profile)
- **Web page:** a loan risk predictor that uses the trained Logistic Regression model

## Key findings
- Default rises from about 33% for grade A to about 93% for grade G
- Loan-to-income ratio is the strongest link with default (0.41)
- Renters default at about 58%, home owners at about 26%
- Age has little effect

## Dashboards
![Overview](Dashboards/overview.png)
![Risk Analysis](Dashboards/risk-analysis.png)
![Customer Profile](Dashboards/customer-profile.png)

## Files
- [SQL queries](https://github.com/Gayathri-p-data/loan-default-credit-risk-analysis/tree/main/SQL%20Queries)
- [Python notebook](https://github.com/Gayathri-p-data/loan-default-credit-risk-analysis/tree/main/Python)
- [Predictor web page (live)](https://gayathri-p-data.github.io/loan-default-credit-risk-analysis/UI/)
