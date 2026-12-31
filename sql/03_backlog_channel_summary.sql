-- 7.1 Requests still open (the backlog)
USE nyc311;
SELECT agency, COUNT(*) AS open_requests
FROM requests_311
WHERE closed_date IS NULL
GROUP BY agency
ORDER BY open_requests DESC
LIMIT 10;

-- 7.2 Does the way people contact the city change the speed?
SELECT channel,
       COUNT(*) AS requests,
       ROUND(AVG(response_hours), 1) AS avg_hours,
       ROUND(100 * SUM(response_hours <= 24) / COUNT(*), 1) AS pct_within_24h
FROM req_slim
GROUP BY channel
ORDER BY requests DESC;

-- 7.3 Build a summary table for the dashboard
CREATE TABLE summary_monthly AS
SELECT DATE_FORMAT(created_date, '%Y-%m') AS month,
       agency, complaint_type, borough,
       COUNT(*) AS requests,
       ROUND(SUM(response_hours), 1) AS total_hours,
       SUM(response_hours <= 24) AS within_24h,
       SUM(response_hours > 168) AS over_7_days
FROM req_slim
WHERE borough NOT IN ('Unspecified', '')
GROUP BY month, agency, complaint_type, borough;

SELECT COUNT(*) FROM summary_monthly;