USE ROLE ACCOUNTADMIN;
USE WAREHOUSE COMPUTE_WH;

CREATE SCHEMA IF NOT EXISTS TTC.MARTS;
USE SCHEMA TTC.MARTS;

CREATE OR REPLACE TABLE delays_by_line_month AS
SELECT
  DATE_TRUNC('month', incident_date) AS month_start,
  line_group,
  COUNT_IF(min_delay > 0) AS delay_incidents,
  SUM(min_delay) AS delay_minutes,
  ROUND(AVG(NULLIF(min_delay, 0)), 1) AS avg_minutes_per_delay
FROM TTC.STAGING.stg_subway_delays
GROUP BY month_start, line_group;

CREATE OR REPLACE TABLE delay_causes AS
SELECT
  d.code,
  COALESCE(c.description, 'UNKNOWN CODE (not in lookup)') AS cause,
  COUNT_IF(d.min_delay > 0) AS delay_incidents,
  SUM(d.min_delay) AS delay_minutes
FROM TTC.STAGING.stg_subway_delays d
LEFT JOIN TTC.STAGING.stg_delay_codes c ON d.code = c.code
GROUP BY d.code, cause;

SELECT
  (SELECT SUM(min_delay) FROM TTC.STAGING.stg_subway_delays) AS staging_minutes,
  (SELECT SUM(delay_minutes) FROM delays_by_line_month) AS line_mart_minutes,
  (SELECT SUM(delay_minutes) FROM delay_causes) AS cause_mart_minutes;

SELECT line_group, SUM(delay_minutes) AS delay_minutes, SUM(delay_incidents) AS delay_incidents
FROM delays_by_line_month
GROUP BY line_group
ORDER BY delay_minutes DESC;

SELECT code, cause, delay_minutes, delay_incidents
FROM delay_causes
ORDER BY delay_minutes DESC
LIMIT 10;