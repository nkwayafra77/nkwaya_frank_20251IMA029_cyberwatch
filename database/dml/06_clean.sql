-- ============================================================
-- Name        : Nkwaya Frank
-- Student ID  : 20251IMA029
-- Group       : I
-- Project     : CyberWatch (Cyber Incident Classification, Risk Prioritization and Response Tracking)
-- Course      : INSY 8311 Database Development with PL/SQL
-- ============================================================
-- Script  : 06_clean.sql
-- Purpose : Task 8 - helper functions, then clean the staging table and record how many rows each step changed
-- Run as  : frank_admin connected to the PDB, after 05_staging_load.sql
-- Run it ONCE. A second run changes 0 rows in every step.
-- Rules found in the raw data (counts are written to the table stg_clean_log):
--   * 'Not available', 'NA' and '#N/A' are placeholders, not values: they become NULL.
--     (Exception: NA is the real country code of Namibia, so codes are only cleaned for '#N/A'.)
--   * Dates are text in two formats; start_date and end_date are rewritten as YYYY-MM-DD.
--   * Two incidents end before they start: their end_date is set to NULL.
--   * economic_impact_value is 0 when the value is unknown: 0 becomes NULL unless the source says 'None'.
--   * Web addresses must not contain spaces or line breaks.
--   * Spelling variants of initiator names (Near2tlg / near2tlg) are counted here and merged in 07_load_tables.sql.

CONNECT frank_admin/<your_password>@localhost:1521/i_20251ima029_frank_cyber_db
SET SQLBLANKLINES ON
SET FEEDBACK ON
SET LINESIZE 160 PAGESIZE 100

-- ---------- Helper functions used by this script and by 07_load_tables.sql ----------
CREATE OR REPLACE FUNCTION fn_token_count (p_text IN CLOB) RETURN PLS_INTEGER DETERMINISTIC IS
BEGIN
  IF p_text IS NULL THEN
    RETURN 0;
  END IF;
  RETURN REGEXP_COUNT(p_text, ';') + 1;
END fn_token_count;
/
CREATE OR REPLACE FUNCTION fn_split_token (p_text IN CLOB, p_pos IN PLS_INTEGER) RETURN VARCHAR2 DETERMINISTIC IS
  v_tok CLOB;
BEGIN
  IF p_text IS NULL THEN
    RETURN NULL;
  END IF;
  v_tok := REGEXP_SUBSTR(p_text, '([^;]*)(;|$)', 1, p_pos, NULL, 1);
  RETURN TRIM(DBMS_LOB.SUBSTR(v_tok, 4000, 1));
END fn_split_token;
/
CREATE OR REPLACE FUNCTION fn_na (p_text IN VARCHAR2) RETURN VARCHAR2 DETERMINISTIC IS
BEGIN
  IF p_text IS NULL OR p_text IN ('Not available', 'NA', 'N/A', '#N/A', 'nan') THEN
    RETURN NULL;
  END IF;
  RETURN p_text;
END fn_na;
/
CREATE OR REPLACE FUNCTION fn_code (p_text IN VARCHAR2) RETURN VARCHAR2 DETERMINISTIC IS
BEGIN
  IF p_text IS NULL OR p_text IN ('Not available', 'N/A', '#N/A') THEN
    RETURN NULL;
  END IF;
  RETURN p_text;
END fn_code;
/
SELECT object_name, object_type, status FROM user_objects WHERE object_name LIKE 'FN\_%' ESCAPE '\' ORDER BY object_name;

-- ---------- Cleaning log table (staging helper, not part of the 21-table ERD) ----------
BEGIN
  EXECUTE IMMEDIATE 'DROP TABLE stg_clean_log PURGE';
EXCEPTION
  WHEN OTHERS THEN
    NULL;
END;
/
CREATE TABLE stg_clean_log (
  step_no      NUMBER(3),
  step_name    VARCHAR2(200),
  rows_changed NUMBER(10),
  logged_at    DATE DEFAULT SYSDATE
) TABLESPACE cyberwatch_data;

-- ---------- Cleaning steps ----------
DECLARE
  v_step PLS_INTEGER := 0;
  v_n    NUMBER;
  PROCEDURE log_step (p_name IN VARCHAR2, p_rows IN NUMBER) IS
  BEGIN
    v_step := v_step + 1;
    INSERT INTO stg_clean_log (step_no, step_name, rows_changed) VALUES (v_step, p_name, p_rows);
  END log_step;
BEGIN
  -- 1. Trim spaces around incident names
  UPDATE stg_eurepoc SET name = TRIM(name) WHERE name <> TRIM(name);
  log_step('Trim spaces around incident name', SQL%ROWCOUNT);

  -- 2. Remove spaces and line breaks inside web addresses
  UPDATE stg_eurepoc SET source_url = REGEXP_REPLACE(source_url, '[[:space:]]', '') WHERE REGEXP_LIKE(source_url, '[[:space:]]');
  log_step('Remove spaces/line breaks in source_url', SQL%ROWCOUNT);
  UPDATE stg_eurepoc SET attribution_source_url = REGEXP_REPLACE(attribution_source_url, '[[:space:]]', '') WHERE REGEXP_LIKE(attribution_source_url, '[[:space:]]');
  log_step('Remove spaces/line breaks in attribution_source_url', SQL%ROWCOUNT);
  -- The two updates above also joined the words of the placeholder 'Not available'; put the space back
  UPDATE stg_eurepoc SET source_url = REPLACE(source_url, 'Notavailable', 'Not available') WHERE source_url LIKE '%Notavailable%';
  log_step('Restore placeholder Not available in source_url', SQL%ROWCOUNT);
  UPDATE stg_eurepoc SET attribution_source_url = REPLACE(attribution_source_url, 'Notavailable', 'Not available') WHERE attribution_source_url LIKE '%Notavailable%';
  log_step('Restore placeholder Not available in attribution_source_url', SQL%ROWCOUNT);

  -- 3. Placeholder text becomes NULL in the single-value columns
  FOR c IN (SELECT column_name FROM user_tab_columns
            WHERE table_name = 'STG_EUREPOC'
              AND column_name IN ('START_DATE','END_DATE','FUNCTIONAL_IMPACT','DATA_THEFT','AFFECTED_ENTITIES','ECONOMIC_IMPACT_CURRENCY')
            ORDER BY column_id) LOOP
    EXECUTE IMMEDIATE 'UPDATE stg_eurepoc SET ' || c.column_name || ' = NULL WHERE ' || c.column_name || ' IN (''Not available'', ''NA'', ''#N/A'')';
    log_step('Placeholder text to NULL in ' || LOWER(c.column_name), SQL%ROWCOUNT);
  END LOOP;

  -- 4. Dates dd.mm.yyyy become yyyy-mm-dd text
  UPDATE stg_eurepoc SET start_date = TO_CHAR(TO_DATE(start_date, 'DD.MM.YYYY'), 'YYYY-MM-DD') WHERE REGEXP_LIKE(start_date, '^[0-9]{2}\.[0-9]{2}\.[0-9]{4}$');
  log_step('Convert start_date to YYYY-MM-DD', SQL%ROWCOUNT);
  UPDATE stg_eurepoc SET end_date = TO_CHAR(TO_DATE(end_date, 'DD.MM.YYYY'), 'YYYY-MM-DD') WHERE REGEXP_LIKE(end_date, '^[0-9]{2}\.[0-9]{2}\.[0-9]{4}$');
  log_step('Convert end_date to YYYY-MM-DD', SQL%ROWCOUNT);

  -- 5. End date before start date (breaks ck_incident_end_date)
  UPDATE stg_eurepoc SET end_date = NULL WHERE start_date IS NOT NULL AND end_date IS NOT NULL AND end_date < start_date;
  log_step('End date before start date set to NULL', SQL%ROWCOUNT);

  -- 6. Unknown economic value stored as 0 becomes NULL (0 is kept only when the source says None)
  UPDATE stg_eurepoc SET economic_impact_value = NULL WHERE economic_impact_value = '0' AND NVL(economic_impact, 'x') <> 'None';
  log_step('Unknown economic_impact_value 0 to NULL', SQL%ROWCOUNT);

  -- 7. Duplicate incidents (same incident_id)
  DELETE FROM stg_eurepoc WHERE ROWID NOT IN (SELECT MIN(ROWID) FROM stg_eurepoc GROUP BY incident_id);
  log_step('Duplicate incident rows removed', SQL%ROWCOUNT);

  -- 8. Spelling variants of initiator names (same name, different capital letters)
  SELECT COUNT(*) INTO v_n FROM (
    SELECT UPPER(t.tok) FROM (
      SELECT DISTINCT fn_split_token(s.initiator_name, n.n) AS tok
      FROM (SELECT /*+ NO_MERGE */ initiator_name, fn_token_count(initiator_name) AS cnt FROM stg_eurepoc) s
      JOIN (SELECT LEVEL AS n FROM dual CONNECT BY LEVEL <= 1100) n ON n.n <= s.cnt
    ) t GROUP BY UPPER(t.tok) HAVING COUNT(*) > 1);
  log_step('Initiator spelling variants found (merged when loading INITIATOR)', v_n);

  COMMIT;
END;
/

COLUMN step_name FORMAT A70
SELECT step_no, step_name, rows_changed FROM stg_clean_log ORDER BY step_no;
