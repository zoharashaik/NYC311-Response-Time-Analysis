SET GLOBAL local_infile = 1;

CREATE DATABASE nyc311;
USE nyc311;

CREATE TABLE requests_311 (
  unique_key              BIGINT PRIMARY KEY,
  created_date            DATETIME,
  closed_date             DATETIME NULL,
  agency                  VARCHAR(50),
  agency_name             VARCHAR(255),
  complaint_type          VARCHAR(255),
  descriptor              VARCHAR(255),
  location_type           VARCHAR(255),
  incident_zip            VARCHAR(20),
  borough                 VARCHAR(50),
  status                  VARCHAR(50),
  resolution_description  TEXT,
  open_data_channel_type  VARCHAR(50)
);

LOAD DATA LOCAL INFILE 'C:/Users/shaik/OneDrive/Desktop/nyc311-project/data/311_2024_01.csv.csv'
INTO TABLE requests_311
FIELDS TERMINATED BY ',' OPTIONALLY ENCLOSED BY '"' ESCAPED BY ''
LINES TERMINATED BY '\n'
IGNORE 1 LINES
(unique_key, @created, @closed, agency, agency_name, complaint_type,
 descriptor, location_type, incident_zip, borough, status,
 resolution_description, @channel)
SET created_date = NULLIF(@created, ''),
    closed_date  = NULLIF(@closed, ''),
    open_data_channel_type = TRIM(TRAILING '\r' FROM @channel);
    
SELECT COUNT(*) AS total_rows,
       MIN(created_date) AS first_request,
       MAX(created_date) AS last_request
FROM requests_311;

SELECT * FROM requests_311 LIMIT 5;

SELECT DISTINCT open_data_channel_type FROM requests_311;

-- 3.1 How many requests are closed, open, or something else?
SELECT status, COUNT(*) AS requests
FROM requests_311
GROUP BY status
ORDER BY requests DESC;

-- 3.2 How many values are missing?
SELECT
  SUM(closed_date IS NULL)        AS missing_closed_date,
  SUM(borough IS NULL OR borough = '' OR borough = 'Unspecified') AS missing_borough,
  SUM(incident_zip IS NULL OR incident_zip = '') AS missing_zip,
  SUM(complaint_type IS NULL OR complaint_type = '') AS missing_complaint
FROM requests_311;

-- 3.3 Impossible dates (closed before it was created)
SELECT COUNT(*) AS bad_dates
FROM requests_311
WHERE closed_date < created_date;

-- 3.4 Requests that have only a date, no real time (exactly midnight)
SELECT agency, COUNT(*) AS midnight_requests
FROM requests_311
WHERE TIME(created_date) = '00:00:00'
GROUP BY agency
ORDER BY midnight_requests DESC
LIMIT 10;

-- 3.5 Extreme values (very slow closures)
SELECT COUNT(*) AS closed_after_30_days
FROM requests_311
WHERE closed_date IS NOT NULL
  AND TIMESTAMPDIFF(DAY, created_date, closed_date) > 30;
  
USE nyc311;

LOAD DATA LOCAL INFILE 'C:/Users/shaik/OneDrive/Desktop/nyc311-project/data/311_2024_02.csv'
INTO TABLE requests_311
FIELDS TERMINATED BY ',' OPTIONALLY ENCLOSED BY '"' ESCAPED BY ''
LINES TERMINATED BY '\n' IGNORE 1 LINES
(unique_key, @created, @closed, agency, agency_name, complaint_type, descriptor, location_type, incident_zip, borough, status, resolution_description, @channel)
SET created_date = NULLIF(@created, ''), closed_date = NULLIF(@closed, ''), open_data_channel_type = TRIM(TRAILING '\r' FROM @channel);

LOAD DATA LOCAL INFILE 'C:/Users/shaik/OneDrive/Desktop/nyc311-project/data/311_2024_03.csv'
INTO TABLE requests_311
FIELDS TERMINATED BY ',' OPTIONALLY ENCLOSED BY '"' ESCAPED BY ''
LINES TERMINATED BY '\n' IGNORE 1 LINES
(unique_key, @created, @closed, agency, agency_name, complaint_type, descriptor, location_type, incident_zip, borough, status, resolution_description, @channel)
SET created_date = NULLIF(@created, ''), closed_date = NULLIF(@closed, ''), open_data_channel_type = TRIM(TRAILING '\r' FROM @channel);

LOAD DATA LOCAL INFILE 'C:/Users/shaik/OneDrive/Desktop/nyc311-project/data/311_2024_04.csv'
INTO TABLE requests_311
FIELDS TERMINATED BY ',' OPTIONALLY ENCLOSED BY '"' ESCAPED BY ''
LINES TERMINATED BY '\n' IGNORE 1 LINES
(unique_key, @created, @closed, agency, agency_name, complaint_type, descriptor, location_type, incident_zip, borough, status, resolution_description, @channel)
SET created_date = NULLIF(@created, ''), closed_date = NULLIF(@closed, ''), open_data_channel_type = TRIM(TRAILING '\r' FROM @channel);

LOAD DATA LOCAL INFILE 'C:/Users/shaik/OneDrive/Desktop/nyc311-project/data/311_2024_05.csv'
INTO TABLE requests_311
FIELDS TERMINATED BY ',' OPTIONALLY ENCLOSED BY '"' ESCAPED BY ''
LINES TERMINATED BY '\n' IGNORE 1 LINES
(unique_key, @created, @closed, agency, agency_name, complaint_type, descriptor, location_type, incident_zip, borough, status, resolution_description, @channel)
SET created_date = NULLIF(@created, ''), closed_date = NULLIF(@closed, ''), open_data_channel_type = TRIM(TRAILING '\r' FROM @channel);

LOAD DATA LOCAL INFILE 'C:/Users/shaik/OneDrive/Desktop/nyc311-project/data/311_2024_06.csv'
INTO TABLE requests_311
FIELDS TERMINATED BY ',' OPTIONALLY ENCLOSED BY '"' ESCAPED BY ''
LINES TERMINATED BY '\n' IGNORE 1 LINES
(unique_key, @created, @closed, agency, agency_name, complaint_type, descriptor, location_type, incident_zip, borough, status, resolution_description, @channel)
SET created_date = NULLIF(@created, ''), closed_date = NULLIF(@closed, ''), open_data_channel_type = TRIM(TRAILING '\r' FROM @channel);

LOAD DATA LOCAL INFILE 'C:/Users/shaik/OneDrive/Desktop/nyc311-project/data/311_2024_07.csv'
INTO TABLE requests_311
FIELDS TERMINATED BY ',' OPTIONALLY ENCLOSED BY '"' ESCAPED BY ''
LINES TERMINATED BY '\n' IGNORE 1 LINES
(unique_key, @created, @closed, agency, agency_name, complaint_type, descriptor, location_type, incident_zip, borough, status, resolution_description, @channel)
SET created_date = NULLIF(@created, ''), closed_date = NULLIF(@closed, ''), open_data_channel_type = TRIM(TRAILING '\r' FROM @channel);

LOAD DATA LOCAL INFILE 'C:/Users/shaik/OneDrive/Desktop/nyc311-project/data/311_2024_08.csv'
INTO TABLE requests_311
FIELDS TERMINATED BY ',' OPTIONALLY ENCLOSED BY '"' ESCAPED BY ''
LINES TERMINATED BY '\n' IGNORE 1 LINES
(unique_key, @created, @closed, agency, agency_name, complaint_type, descriptor, location_type, incident_zip, borough, status, resolution_description, @channel)
SET created_date = NULLIF(@created, ''), closed_date = NULLIF(@closed, ''), open_data_channel_type = TRIM(TRAILING '\r' FROM @channel);

LOAD DATA LOCAL INFILE 'C:/Users/shaik/OneDrive/Desktop/nyc311-project/data/311_2024_09.csv'
INTO TABLE requests_311
FIELDS TERMINATED BY ',' OPTIONALLY ENCLOSED BY '"' ESCAPED BY ''
LINES TERMINATED BY '\n' IGNORE 1 LINES
(unique_key, @created, @closed, agency, agency_name, complaint_type, descriptor, location_type, incident_zip, borough, status, resolution_description, @channel)
SET created_date = NULLIF(@created, ''), closed_date = NULLIF(@closed, ''), open_data_channel_type = TRIM(TRAILING '\r' FROM @channel);

LOAD DATA LOCAL INFILE 'C:/Users/shaik/OneDrive/Desktop/nyc311-project/data/311_2024_10.csv'
INTO TABLE requests_311
FIELDS TERMINATED BY ',' OPTIONALLY ENCLOSED BY '"' ESCAPED BY ''
LINES TERMINATED BY '\n' IGNORE 1 LINES
(unique_key, @created, @closed, agency, agency_name, complaint_type, descriptor, location_type, incident_zip, borough, status, resolution_description, @channel)
SET created_date = NULLIF(@created, ''), closed_date = NULLIF(@closed, ''), open_data_channel_type = TRIM(TRAILING '\r' FROM @channel);

LOAD DATA LOCAL INFILE 'C:/Users/shaik/OneDrive/Desktop/nyc311-project/data/311_2024_11.csv'
INTO TABLE requests_311
FIELDS TERMINATED BY ',' OPTIONALLY ENCLOSED BY '"' ESCAPED BY ''
LINES TERMINATED BY '\n' IGNORE 1 LINES
(unique_key, @created, @closed, agency, agency_name, complaint_type, descriptor, location_type, incident_zip, borough, status, resolution_description, @channel)
SET created_date = NULLIF(@created, ''), closed_date = NULLIF(@closed, ''), open_data_channel_type = TRIM(TRAILING '\r' FROM @channel);

LOAD DATA LOCAL INFILE 'C:/Users/shaik/OneDrive/Desktop/nyc311-project/data/311_2024_12.csv'
INTO TABLE requests_311
FIELDS TERMINATED BY ',' OPTIONALLY ENCLOSED BY '"' ESCAPED BY ''
LINES TERMINATED BY '\n' IGNORE 1 LINES
(unique_key, @created, @closed, agency, agency_name, complaint_type, descriptor, location_type, incident_zip, borough, status, resolution_description, @channel)
SET created_date = NULLIF(@created, ''), closed_date = NULLIF(@closed, ''), open_data_channel_type = TRIM(TRAILING '\r' FROM @channel);

SELECT DATE_FORMAT(created_date, '%Y-%m') AS month, COUNT(*) AS requests
FROM requests_311
GROUP BY month
ORDER BY month;

-- 5.1 to speed up the table setting index
CREATE INDEX idx_created ON requests_311(created_date);
CREATE INDEX idx_agency ON requests_311(agency);
CREATE INDEX idx_complaint ON requests_311(complaint_type);
CREATE INDEX idx_borough ON requests_311(borough);

-- 5.2 Making a clean view
CREATE OR REPLACE VIEW clean_requests AS
SELECT unique_key, created_date, closed_date, agency, complaint_type,
       descriptor, borough, status, open_data_channel_type,
       TIMESTAMPDIFF(MINUTE, created_date, closed_date) / 60 AS response_hours
FROM requests_311
WHERE closed_date IS NOT NULL
  AND closed_date >= created_date;
 
 -- 5.3 Check how many rows are kept
SELECT
(SELECT COUNT(*) FROM requests_311)  AS all_requests,
(SELECT COUNT(*) FROM clean_requests) AS usable_requests;

-- 5.4 Which agencies get the most requests?
SELECT agency, COUNT(*) AS requests,
       ROUND(100 * COUNT(*) / (SELECT COUNT(*) FROM requests_311), 1) AS pct_of_all
FROM requests_311
GROUP BY agency
ORDER BY requests DESC
LIMIT 10;

-- 5.5 How fast does each agency close requests?
SELECT agency,
       COUNT(*) AS closed_requests,
       ROUND(AVG(response_hours), 1) AS avg_hours,
       ROUND(100 * SUM(response_hours <= 24) / COUNT(*), 1) AS pct_within_24h,
       ROUND(100 * SUM(response_hours > 168) / COUNT(*), 1) AS pct_over_7_days
FROM clean_requests
GROUP BY agency
HAVING COUNT(*) > 5000
ORDER BY avg_hours DESC;

-- 5.6 The median (the typical request)
WITH ranked AS (
  SELECT agency, response_hours,
         ROW_NUMBER() OVER (PARTITION BY agency ORDER BY response_hours) AS rn,
         COUNT(*)     OVER (PARTITION BY agency) AS cnt
  FROM clean_requests
)
SELECT agency, ROUND(AVG(response_hours), 1) AS median_hours, MAX(cnt) AS requests
FROM ranked
WHERE rn IN (FLOOR((cnt + 1) / 2), CEIL((cnt + 1) / 2))
GROUP BY agency
HAVING MAX(cnt) > 5000
ORDER BY median_hours DESC;


USE nyc311;

DROP TABLE IF EXISTS req_slim;
CREATE TABLE req_slim (
  unique_key     BIGINT PRIMARY KEY,
  created_date   DATETIME,
  closed_date    DATETIME,
  agency         VARCHAR(50),
  complaint_type VARCHAR(255),
  borough        VARCHAR(50),
  status         VARCHAR(50),
  channel        VARCHAR(50),
  response_hours DECIMAL(10,2)
);

CREATE TABLE req_slim (
  unique_key     BIGINT PRIMARY KEY,
  created_date   DATETIME,
  closed_date    DATETIME,
  agency         VARCHAR(50),
  complaint_type VARCHAR(255),
  borough        VARCHAR(50),
  status         VARCHAR(50),
  channel        VARCHAR(50),
  response_hours DECIMAL(10,2)
);
INSERT INTO req_slim SELECT unique_key, created_date, closed_date, agency, complaint_type, borough, status, open_data_channel_type, TIMESTAMPDIFF(MINUTE, created_date, closed_date)/60 FROM requests_311 WHERE created_date >= '2024-01-01' AND created_date < '2024-02-01' AND closed_date IS NOT NULL AND closed_date >= created_date;
INSERT INTO req_slim SELECT unique_key, created_date, closed_date, agency, complaint_type, borough, status, open_data_channel_type, TIMESTAMPDIFF(MINUTE, created_date, closed_date)/60 FROM requests_311 WHERE created_date >= '2024-02-01' AND created_date < '2024-03-01' AND closed_date IS NOT NULL AND closed_date >= created_date;
INSERT INTO req_slim SELECT unique_key, created_date, closed_date, agency, complaint_type, borough, status, open_data_channel_type, TIMESTAMPDIFF(MINUTE, created_date, closed_date)/60 FROM requests_311 WHERE created_date >= '2024-03-01' AND created_date < '2024-04-01' AND closed_date IS NOT NULL AND closed_date >= created_date;
INSERT INTO req_slim SELECT unique_key, created_date, closed_date, agency, complaint_type, borough, status, open_data_channel_type, TIMESTAMPDIFF(MINUTE, created_date, closed_date)/60 FROM requests_311 WHERE created_date >= '2024-04-01' AND created_date < '2024-05-01' AND closed_date IS NOT NULL AND closed_date >= created_date;
INSERT INTO req_slim SELECT unique_key, created_date, closed_date, agency, complaint_type, borough, status, open_data_channel_type, TIMESTAMPDIFF(MINUTE, created_date, closed_date)/60 FROM requests_311 WHERE created_date >= '2024-05-01' AND created_date < '2024-06-01' AND closed_date IS NOT NULL AND closed_date >= created_date;
INSERT INTO req_slim SELECT unique_key, created_date, closed_date, agency, complaint_type, borough, status, open_data_channel_type, TIMESTAMPDIFF(MINUTE, created_date, closed_date)/60 FROM requests_311 WHERE created_date >= '2024-06-01' AND created_date < '2024-07-01' AND closed_date IS NOT NULL AND closed_date >= created_date;
INSERT INTO req_slim SELECT unique_key, created_date, closed_date, agency, complaint_type, borough, status, open_data_channel_type, TIMESTAMPDIFF(MINUTE, created_date, closed_date)/60 FROM requests_311 WHERE created_date >= '2024-07-01' AND created_date < '2024-08-01' AND closed_date IS NOT NULL AND closed_date >= created_date;
INSERT INTO req_slim SELECT unique_key, created_date, closed_date, agency, complaint_type, borough, status, open_data_channel_type, TIMESTAMPDIFF(MINUTE, created_date, closed_date)/60 FROM requests_311 WHERE created_date >= '2024-08-01' AND created_date < '2024-09-01' AND closed_date IS NOT NULL AND closed_date >= created_date;
INSERT INTO req_slim SELECT unique_key, created_date, closed_date, agency, complaint_type, borough, status, open_data_channel_type, TIMESTAMPDIFF(MINUTE, created_date, closed_date)/60 FROM requests_311 WHERE created_date >= '2024-09-01' AND created_date < '2024-10-01' AND closed_date IS NOT NULL AND closed_date >= created_date;
INSERT INTO req_slim SELECT unique_key, created_date, closed_date, agency, complaint_type, borough, status, open_data_channel_type, TIMESTAMPDIFF(MINUTE, created_date, closed_date)/60 FROM requests_311 WHERE created_date >= '2024-10-01' AND created_date < '2024-11-01' AND closed_date IS NOT NULL AND closed_date >= created_date;
INSERT INTO req_slim SELECT unique_key, created_date, closed_date, agency, complaint_type, borough, status, open_data_channel_type, TIMESTAMPDIFF(MINUTE, created_date, closed_date)/60 FROM requests_311 WHERE created_date >= '2024-11-01' AND created_date < '2024-12-01' AND closed_date IS NOT NULL AND closed_date >= created_date;
INSERT INTO req_slim SELECT unique_key, created_date, closed_date, agency, complaint_type, borough, status, open_data_channel_type, TIMESTAMPDIFF(MINUTE, created_date, closed_date)/60 FROM requests_311 WHERE created_date >= '2024-12-01' AND created_date < '2025-01-01' AND closed_date IS NOT NULL AND closed_date >= created_date;

CREATE INDEX idx_s_agency ON req_slim(agency);
CREATE INDEX idx_s_complaint ON req_slim(complaint_type);
CREATE INDEX idx_s_borough ON req_slim(borough);
CREATE INDEX idx_s_created ON req_slim(created_date);

SELECT COUNT(*) FROM req_slim;














