USE nyc311;

-- 8.1 Creating the tables
CREATE TABLE agency_median AS
WITH ranked AS (
  SELECT agency, response_hours,
         ROW_NUMBER() OVER (PARTITION BY agency ORDER BY response_hours) AS rn,
         COUNT(*)     OVER (PARTITION BY agency) AS cnt
  FROM req_slim
)
SELECT agency, ROUND(AVG(response_hours), 1) AS median_hours, MAX(cnt) AS closed_requests
FROM ranked
WHERE rn IN (FLOOR((cnt + 1) / 2), CEIL((cnt + 1) / 2))
GROUP BY agency;

CREATE TABLE agency_open AS
SELECT agency,
       COUNT(*) AS total_requests,
       SUM(closed_date IS NULL) AS open_requests
FROM requests_311
GROUP BY agency;

CREATE TABLE channel_summary AS
SELECT channel,
       COUNT(*) AS requests,
       ROUND(SUM(response_hours), 1) AS total_hours,
       SUM(response_hours <= 24) AS within_24h
FROM req_slim
GROUP BY channel;

SELECT (SELECT COUNT(*) FROM agency_median)   AS median_rows,
       (SELECT COUNT(*) FROM agency_open)     AS open_rows,
       (SELECT COUNT(*) FROM channel_summary) AS channel_rows;

CREATE TABLE dim_agency AS
SELECT agency, MAX(agency_name) AS agency_name
FROM requests_311
GROUP BY agency;

SELECT * FROM dim_agency;