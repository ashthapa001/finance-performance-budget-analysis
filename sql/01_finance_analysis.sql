CREATE TABLE finance_transactions (
    date DATE,
    department VARCHAR(50),
    category VARCHAR(50),
    region VARCHAR(50),
    budget_amount NUMERIC(15,2),
    actual_amount NUMERIC(15,2),
    payment_method VARCHAR(50),
    transaction_id VARCHAR(50),
    variance NUMERIC(15,2),
    variance_pct NUMERIC(10,2),
    budget_utilization_pct NUMERIC(10,2)
);

-- 2. Department-wise Budget vs Actual Performance
SELECT
    department,
    SUM(budget_amount) AS budget,
    SUM(actual_amount) AS actual,
    SUM(variance) AS variance,
    ROUND(
        SUM(variance) / SUM(budget_amount) * 100,
        2
    ) AS variance_pct
FROM finance_transactions
GROUP BY department
ORDER BY variance DESC;

-- 3. Category-wise Budget vs Actual Performance

SELECT
    category,
    SUM(budget_amount) AS budget,
    SUM(actual_amount) AS actual,
    SUM(variance) AS variance,
    ROUND(
        SUM(variance) / SUM(budget_amount) * 100,
        2
    ) AS variance_pct
FROM finance_transactions
GROUP BY category
ORDER BY variance DESC;

-- 4. Region-wise Budget vs Actual Performance

SELECT
    region,
    SUM(budget_amount) AS budget,
    SUM(actual_amount) AS actual,
    SUM(variance) AS variance,
    ROUND(
        SUM(variance) / SUM(budget_amount) * 100,
        2
    ) AS variance_pct
FROM finance_transactions
GROUP BY region
ORDER BY variance DESC;

-- 5. Payment Method-wise Budget vs Actual Performance

SELECT
    payment_method,
    SUM(budget_amount) AS budget,
    SUM(actual_amount) AS actual,
    SUM(variance) AS variance,
    ROUND(
        SUM(variance) / SUM(budget_amount) * 100,
        2
    ) AS variance_pct
FROM finance_transactions
GROUP BY payment_method
ORDER BY variance DESC;

-- 6. Monthly Budget vs Actual Trend

SELECT
    DATE_TRUNC('month', date)::DATE AS month,
    SUM(budget_amount) AS budget,
    SUM(actual_amount) AS actual,
    SUM(variance) AS variance,
    ROUND(
        SUM(variance) / SUM(budget_amount) * 100,
        2
    ) AS variance_pct
FROM finance_transactions
GROUP BY DATE_TRUNC('month', date)
ORDER BY month;

-- 7. Budget Performance Distribution

SELECT
    COUNT(*) AS total_transactions,

    COUNT(*) FILTER (
        WHERE variance > 0
    ) AS over_budget,

    COUNT(*) FILTER (
        WHERE variance < 0
    ) AS under_budget,

    COUNT(*) FILTER (
        WHERE variance = 0
    ) AS exactly_on_budget,

    COUNT(*) FILTER (
        WHERE variance_pct > 25
    ) AS over_25_pct,

    COUNT(*) FILTER (
        WHERE variance_pct > 50
    ) AS over_50_pct,

    COUNT(*) FILTER (
        WHERE variance_pct > 100
    ) AS over_100_pct
FROM finance_transactions;

-- 8. Top 10 Transactions by Absolute Budget Overrun

SELECT
    transaction_id,
    date,
    department,
    category,
    region,
    budget_amount AS budget,
    actual_amount AS actual,
    variance,
    variance_pct,
    budget_utilization_pct
FROM finance_transactions
ORDER BY variance DESC
LIMIT 10;

-- 9. Top 10 Transactions by Variance %

SELECT
    transaction_id,
    date,
    department,
    category,
    region,
    budget_amount AS budget,
    actual_amount AS actual,
    variance,
    variance_pct,
    budget_utilization_pct
FROM finance_transactions
ORDER BY variance_pct DESC
LIMIT 10;

-- 10. Department + Category Budget Performance

SELECT
    department,
    category,
    SUM(budget_amount) AS budget,
    SUM(actual_amount) AS actual,
    SUM(variance) AS variance,
    ROUND(
        SUM(variance) / SUM(budget_amount) * 100,
        2
    ) AS variance_pct
FROM finance_transactions
GROUP BY department, category
ORDER BY variance DESC
LIMIT 15;

-- 11. Year-wise Budget vs Actual Performance

SELECT
    EXTRACT(YEAR FROM date)::INT AS year,
    SUM(budget_amount) AS budget,
    SUM(actual_amount) AS actual,
    SUM(variance) AS variance,
    ROUND(
        SUM(variance) / SUM(budget_amount) * 100,
        2
    ) AS variance_pct
FROM finance_transactions
GROUP BY EXTRACT(YEAR FROM date)
ORDER BY year;

-- 12. Regional + Department Budget Performance

SELECT
    region,
    department,
    SUM(budget_amount) AS budget,
    SUM(actual_amount) AS actual,
    SUM(variance) AS variance,
    ROUND(
        SUM(variance) / SUM(budget_amount) * 100,
        2
    ) AS variance_pct
FROM finance_transactions
GROUP BY region, department
ORDER BY variance DESC
LIMIT 15;

-- 13. Management Financial Summary

SELECT
    COUNT(*) AS total_transactions,
    SUM(budget_amount) AS total_budget,
    SUM(actual_amount) AS total_actual,
    SUM(variance) AS total_variance,
    ROUND(
        SUM(variance) / SUM(budget_amount) * 100,
        2
    ) AS overall_variance_pct,
    COUNT(*) FILTER (WHERE variance > 0) AS over_budget_transactions,
    COUNT(*) FILTER (WHERE variance < 0) AS under_budget_transactions,
    ROUND(
        COUNT(*) FILTER (WHERE variance > 0) * 100.0 / COUNT(*),
        2
    ) AS over_budget_pct,
    COUNT(*) FILTER (WHERE variance_pct > 100) AS over_100_pct
FROM finance_transactions;
