DESCRIBE req_slim;

-- Query 1: top 3 complaint types in each agency (RANK)
WITH counts AS (
    SELECT agency, complaint_type, COUNT(*) AS requests
    FROM req_slim
    GROUP BY agency, complaint_type
),
ranked AS (
    SELECT agency, complaint_type, requests,
           RANK() OVER (PARTITION BY agency ORDER BY requests DESC) AS rank_in_agency
    FROM counts
)
SELECT agency, rank_in_agency, complaint_type, requests
FROM ranked
WHERE rank_in_agency <= 3
ORDER BY agency, rank_in_agency;

-- Query 2: 3 slowest complaint types in each agency (ROW_NUMBER)
WITH stats AS (
    SELECT agency, complaint_type,
           COUNT(*) AS requests,
           ROUND(AVG(response_hours), 1) AS avg_hours
    FROM req_slim
    GROUP BY agency, complaint_type
    HAVING COUNT(*) >= 1000
),
ranked AS (
    SELECT agency, complaint_type, requests, avg_hours,
           ROW_NUMBER() OVER (PARTITION BY agency ORDER BY avg_hours DESC) AS slowest_no
    FROM stats
)
SELECT agency, slowest_no, complaint_type, requests, avg_hours
FROM ranked
WHERE slowest_no <= 3
ORDER BY agency, slowest_no;

-- Query 3: how far above (or below) the city average is each agency's slow rate? (CTE + comparison)
WITH agency_rates AS (
    SELECT agency,
           COUNT(*) AS requests,
           SUM(response_hours > 168) AS slow_requests
    FROM req_slim
    GROUP BY agency
    HAVING COUNT(*) >= 5000
),
city AS (
    SELECT SUM(response_hours > 168) / COUNT(*) * 100 AS city_slow_pct
    FROM req_slim
)
SELECT a.agency,
       a.requests,
       a.slow_requests,
       ROUND(a.slow_requests / a.requests * 100, 1) AS agency_slow_pct,
       ROUND(c.city_slow_pct, 1) AS city_slow_pct,
       ROUND(a.slow_requests / a.requests * 100 - c.city_slow_pct, 1) AS points_above_city
FROM agency_rates a
CROSS JOIN city c
ORDER BY points_above_city DESC;

-- Query 4: month-over-month change in requests (LAG)
WITH monthly AS (
    SELECT DATE_FORMAT(created_date, '%Y-%m') AS month,
           COUNT(*) AS requests
    FROM req_slim
    GROUP BY DATE_FORMAT(created_date, '%Y-%m')
)
SELECT month,
       requests,
       LAG(requests) OVER (ORDER BY month) AS previous_month,
       requests - LAG(requests) OVER (ORDER BY month) AS change_requests,
       ROUND((requests - LAG(requests) OVER (ORDER BY month))
             / LAG(requests) OVER (ORDER BY month) * 100, 1) AS change_pct
FROM monthly
ORDER BY month;

-- Query 5: running total of requests through the year (SUM OVER)
WITH monthly AS (
    SELECT DATE_FORMAT(created_date, '%Y-%m') AS month,
           COUNT(*) AS requests
    FROM req_slim
    GROUP BY DATE_FORMAT(created_date, '%Y-%m')
)
SELECT month,
       requests,
       SUM(requests) OVER (ORDER BY month) AS running_total,
       ROUND(SUM(requests) OVER (ORDER BY month)
             / SUM(requests) OVER () * 100, 1) AS running_pct_of_year
FROM monthly
ORDER BY month;

SELECT SUM(response_hours > 168) AS slow_requests FROM req_slim;