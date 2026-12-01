USE ROLE ACCOUNTADMIN;
USE WAREHOUSE COMPUTE_WH;
USE SCHEMA TTC.RAW;

CREATE TABLE IF NOT EXISTS subway_delays (
  source_row_id STRING,
  incident_date STRING,
  incident_time STRING,
  day_of_week STRING,
  station STRING,
  code STRING,
  min_delay STRING,
  min_gap STRING,
  bound STRING,
  line STRING,
  vehicle STRING,
  source_file STRING,
  loaded_at TIMESTAMP_LTZ DEFAULT CURRENT_TIMESTAMP()
);

CREATE TABLE IF NOT EXISTS delay_codes (
  source_row_id STRING,
  code STRING,
  description STRING,
  source_file STRING,
  loaded_at TIMESTAMP_LTZ DEFAULT CURRENT_TIMESTAMP()
);

COPY INTO subway_delays (source_row_id, incident_date, incident_time, day_of_week, station, code, min_delay, min_gap, bound, line, vehicle, source_file)
FROM (
  SELECT $1, $2, $3, $4, $5, $6, $7, $8, $9, $10, $11, METADATA$FILENAME
  FROM @ttc_stage/subway_delays/
);

COPY INTO delay_codes (source_row_id, code, description, source_file)
FROM (
  SELECT $1, $2, $3, METADATA$FILENAME
  FROM @ttc_stage/delay_codes/
);

SELECT 'subway_delays' AS table_name, COUNT(*) AS row_count FROM subway_delays
UNION ALL
SELECT 'delay_codes', COUNT(*) FROM delay_codes;