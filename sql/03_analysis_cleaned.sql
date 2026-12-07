-- Kiểm tra dữ liệu trong bảng đã làm sạch
SELECT
    COUNT(*) AS total_rows,
    COUNT(DISTINCT customer_id) AS unique_customers
FROM bank.customers_cleaned;

-- Xem 5 dòng đầu tiên
SELECT *
FROM bank.customers_cleaned
ORDER BY row_number
LIMIT 5;


-- Gom khách hàng thành hai nhóm: rời đi và ở lại
SELECT
    exited,
    CASE
        WHEN exited = 1 THEN 'Churned'
        ELSE 'Stayed'
    END AS customer_status,
    COUNT(*) AS customer_count,
    ROUND(
        COUNT(*) * 100.0 /
        (SELECT COUNT(*) FROM bank.customers_cleaned),
        2
    ) AS customer_pct
FROM bank.customers_cleaned
GROUP BY exited
ORDER BY exited;


-- Churn theo quốc gia
SELECT
    geography,
    COUNT(*) AS total_customers,
    SUM(CASE WHEN exited = 1 THEN 1 ELSE 0 END) AS churned_customers,
    ROUND(
        SUM(CASE WHEN exited = 1 THEN 1 ELSE 0 END) * 100.0 / COUNT(*),
        2
    ) AS churn_rate_pct
FROM bank.customers_cleaned
GROUP BY geography
ORDER BY churn_rate_pct DESC;


-- Churn theo nhóm tuổi
SELECT
    CASE
        WHEN age < 30 THEN '18-29'
        WHEN age < 40 THEN '30-39'
        WHEN age < 50 THEN '40-49'
        ELSE '50+'
    END AS age_group,
    COUNT(*) AS total_customers,
    SUM(CASE WHEN exited = 1 THEN 1 ELSE 0 END) AS churned_customers,
    ROUND(
        SUM(CASE WHEN exited = 1 THEN 1 ELSE 0 END) * 100.0 / COUNT(*),
        2
    ) AS churn_rate_pct
FROM bank.customers_cleaned
GROUP BY age_group
ORDER BY age_group;