use nyc311;

-- 6.1 Which complaint types have the most slow requests?
SELECT complaint_type, agency,
       COUNT(*) AS requests,
       ROUND(AVG(response_hours), 1) AS avg_hours,
       SUM(response_hours > 168) AS over_7_days,
       ROUND(100 * SUM(response_hours > 168) / COUNT(*), 1) AS pct_over_7_days
FROM req_slim
GROUP BY complaint_type, agency
HAVING COUNT(*) >= 5000
ORDER BY over_7_days DESC
LIMIT 15;

-- 6.2 Which boroughs are slowest?
SELECT borough,
       COUNT(*) AS requests,
       ROUND(AVG(response_hours), 1) AS avg_hours,
       ROUND(100 * SUM(response_hours <= 24) / COUNT(*), 1) AS pct_within_24h,
       ROUND(100 * SUM(response_hours > 168) / COUNT(*), 1) AS pct_over_7_days
FROM req_slim
WHERE borough NOT IN ('Unspecified', '')
GROUP BY borough
ORDER BY pct_over_7_days DESC;

-- 6.3 Does speed change over the months?
SELECT DATE_FORMAT(created_date, '%Y-%m') AS month,
       COUNT(*) AS requests,
       ROUND(AVG(response_hours), 1) AS avg_hours,
       ROUND(100 * SUM(response_hours > 168) / COUNT(*), 1) AS pct_over_7_days
FROM req_slim
GROUP BY month
ORDER BY month;

-- 6.4 Which weekdays are busiest?
SELECT DAYNAME(created_date) AS weekday,
       COUNT(*) AS requests,
       ROUND(AVG(response_hours), 1) AS avg_hours
FROM req_slim
GROUP BY DAYOFWEEK(created_date), DAYNAME(created_date)
ORDER BY DAYOFWEEK(created_date);
