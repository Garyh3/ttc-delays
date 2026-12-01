USE ROLE ACCOUNTADMIN;
USE WAREHOUSE COMPUTE_WH;

CREATE SCHEMA IF NOT EXISTS TTC.STAGING;
USE SCHEMA TTC.STAGING;

CREATE OR REPLACE VIEW stg_subway_delays AS
WITH latest AS (
  SELECT
    *,
    REPLACE(UPPER(TRIM(line)), ' ', '') AS line_norm
  FROM TTC.RAW.subway_delays
  WHERE source_file = (SELECT MAX(source_file) FROM TTC.RAW.subway_delays)
)
SELECT
  TRY_TO_NUMBER(source_row_id) AS source_row_id,
  TRY_TO_DATE(incident_date) AS incident_date,
  TRY_TO_TIMESTAMP_NTZ(incident_date || ' ' || incident_time, 'YYYY-MM-DD HH24:MI') AS incident_at,
  day_of_week,
  TRIM(station) AS station,
  TRIM(code) AS code,
  TRY_TO_NUMBER(min_delay) AS min_delay,
  TRY_TO_NUMBER(min_gap) AS min_gap,
  bound,
  TRIM(line) AS line_raw,
  CASE
    WHEN line_norm IS NULL THEN 'UNKNOWN'
    WHEN line_norm IN ('YU', 'YUS') THEN 'YU'
    WHEN line_norm IN ('BD', 'SHP', 'SRT') THEN line_norm
    WHEN line_norm LIKE '%/%' THEN 'MULTI'
    ELSE 'OTHER'
  END AS line_group,
  NULLIF(vehicle, '0') AS vehicle,
  source_file
FROM latest;

CREATE OR REPLACE VIEW stg_delay_codes AS
SELECT
  TRIM(code) AS code,
  REGEXP_REPLACE(TRIM(description), 'â[^A-Z0-9]*', '- ') AS description
FROM TTC.RAW.delay_codes
WHERE source_file = (SELECT MAX(source_file) FROM TTC.RAW.delay_codes);

SELECT 'rows in staging' AS check_name, COUNT(*) AS value FROM stg_subway_delays
UNION ALL SELECT 'incident_at failed to parse', COUNT(*) - COUNT(incident_at) FROM stg_subway_delays
UNION ALL SELECT 'min_delay missing or not a number', COUNT(*) - COUNT(min_delay) FROM stg_subway_delays
UNION ALL SELECT 'zero-minute delays', COUNT_IF(min_delay = 0) FROM stg_subway_delays
UNION ALL SELECT 'delays whose code is not in the lookup', COUNT(*) FROM stg_subway_delays d LEFT JOIN stg_delay_codes c ON d.code = c.code WHERE c.code IS NULL
UNION ALL SELECT 'duplicate codes in the lookup', COUNT(*) - COUNT(DISTINCT code) FROM stg_delay_codes
UNION ALL SELECT 'descriptions with non-ASCII characters', COUNT(*) FROM stg_delay_codes WHERE REGEXP_LIKE(description, '.*[^ -~].*');

SELECT line_group, COUNT(*) AS incidents
FROM stg_subway_delays
GROUP BY line_group
ORDER BY incidents DESC;