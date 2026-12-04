-- ============================================================
-- Name       : Nkwaya Frank
-- Student ID : 20251IMA029
-- Group      : I
-- Project    : CyberWatch (cyber incident classification, risk prioritization and response tracking)
-- Script     : 02_pkg_cyberwatch_body.sql
-- Purpose    : Phase V package body - explicit cursor, BULK COLLECT, FORALL and a private helper
-- Run as     : frank_admin, already connected to the PDB
-- Needs      : 01_pkg_cyberwatch_spec.sql, fn_risk_score, fn_priority_level, proc_calculate_priority
-- ============================================================
SET SQLBLANKLINES ON
SET DEFINE OFF
SET LINESIZE 150 PAGESIZE 50
SET SERVEROUTPUT ON
SPOOL C:\capstone\plsql\packages\02_pkg_cyberwatch_body_output.txt
SELECT 'USER: ' || USER || ' | PDB: ' || SYS_CONTEXT('USERENV','CON_NAME') || ' | TIME: ' || TO_CHAR(SYSDATE,'YYYY-MM-DD HH24:MI:SS') AS evidence FROM dual;

CREATE OR REPLACE PACKAGE BODY pkg_cyberwatch AS
  -- values that may change: edit them here only (design answer 3)
  c_batch_size   CONSTANT PLS_INTEGER := 500;
  c_min_score    CONSTANT NUMBER := 0;
  c_max_score    CONSTANT NUMBER := 100;
  c_level_low    CONSTANT incident_priority.priority_level%TYPE := 'Low';
  c_level_medium CONSTANT incident_priority.priority_level%TYPE := 'Medium';
  c_level_high   CONSTANT incident_priority.priority_level%TYPE := 'High';
  c_level_crit   CONSTANT incident_priority.priority_level%TYPE := 'Critical';

  TYPE t_id_tab    IS TABLE OF incident.incident_id%TYPE INDEX BY PLS_INTEGER;
  TYPE t_score_tab IS TABLE OF incident_priority.risk_score%TYPE INDEX BY PLS_INTEGER;
  TYPE t_level_tab IS TABLE OF incident_priority.priority_level%TYPE INDEX BY PLS_INTEGER;

  -- PRIVATE helper: it is not in the specification, so only this package can use it
  FUNCTION clamp_score (
    p_value IN NUMBER
  ) RETURN NUMBER
  IS
  BEGIN
    RETURN LEAST(GREATEST(NVL(p_value, c_min_score), c_min_score), c_max_score);
  END clamp_score;

  PROCEDURE recalc_all_priorities (
    p_rows_done OUT NUMBER
  )
  IS
    -- explicit cursor: all incidents with their score
    CURSOR cur_incidents IS
      SELECT incident_id, fn_risk_score(incident_id) AS score
        FROM incident
       ORDER BY incident_id;

    v_ids    t_id_tab;
    v_scores t_score_tab;
    v_levels t_level_tab;
  BEGIN
    -- the procedure can undo its own work only (design answer 5)
    SAVEPOINT sp_recalc_all;
    p_rows_done := 0;

    OPEN cur_incidents;
    LOOP
      FETCH cur_incidents BULK COLLECT INTO v_ids, v_scores LIMIT c_batch_size;
      EXIT WHEN v_ids.COUNT = 0;

      FOR i IN 1 .. v_ids.COUNT LOOP
        v_scores(i) := clamp_score(v_scores(i));
        v_levels(i) := fn_priority_level(v_scores(i));
      END LOOP;

      -- one call to the SQL engine saves the whole batch
      FORALL i IN 1 .. v_ids.COUNT
        MERGE INTO incident_priority ip
        USING (SELECT v_ids(i) AS incident_id,
                      v_scores(i) AS risk_score,
                      v_levels(i) AS priority_level
                 FROM dual) src
           ON (ip.incident_id = src.incident_id)
         WHEN MATCHED THEN
           UPDATE SET ip.risk_score = src.risk_score,
                      ip.priority_level = src.priority_level,
                      ip.calculated_at = SYSDATE
         WHEN NOT MATCHED THEN
           INSERT (incident_id, risk_score, priority_level, calculated_at)
           VALUES (src.incident_id, src.risk_score, src.priority_level, SYSDATE);

      p_rows_done := p_rows_done + v_ids.COUNT;
    END LOOP;
    CLOSE cur_incidents;
  EXCEPTION
    WHEN OTHERS THEN
      IF cur_incidents%ISOPEN THEN
        CLOSE cur_incidents;
      END IF;
      ROLLBACK TO sp_recalc_all;
      p_rows_done := NULL;
      RAISE_APPLICATION_ERROR(-20009, 'recalc_all_priorities failed: ' || SQLERRM);
  END recalc_all_priorities;

  FUNCTION count_by_level (
    p_level IN incident_priority.priority_level%TYPE
  ) RETURN NUMBER
  IS
    v_count NUMBER;
  BEGIN
    IF p_level IS NULL THEN
      RAISE_APPLICATION_ERROR(-20007, 'Priority level is missing');
    END IF;
    IF p_level NOT IN (c_level_low, c_level_medium, c_level_high, c_level_crit) THEN
      RAISE_APPLICATION_ERROR(-20012, 'Unknown priority level: ' || p_level);
    END IF;

    SELECT COUNT(*) INTO v_count FROM incident_priority WHERE priority_level = p_level;
    RETURN v_count;
  EXCEPTION
    WHEN OTHERS THEN
      IF SQLCODE IN (-20007, -20012) THEN
        RAISE;
      END IF;
      RAISE_APPLICATION_ERROR(-20009, 'count_by_level failed: ' || SQLERRM);
  END count_by_level;
END pkg_cyberwatch;
/
SHOW ERRORS

PROMPT === Both parts of the package are valid
SELECT object_name, object_type, status FROM user_objects WHERE object_name = 'PKG_CYBERWATCH' ORDER BY object_type;

PROMPT === Test 1 speed: row by row (proc_calculate_priority in a loop) against bulk (the package), times in hundredths of a second
DECLARE
  v_start NUMBER;
  v_score incident_priority.risk_score%TYPE;
  v_level incident_priority.priority_level%TYPE;
  v_rows  NUMBER;
  v_count NUMBER;
BEGIN
  v_start := DBMS_UTILITY.GET_TIME;
  FOR r IN (SELECT incident_id FROM incident ORDER BY incident_id) LOOP
    proc_calculate_priority(r.incident_id, v_score, v_level);
  END LOOP;
  SELECT COUNT(*) INTO v_count FROM incident_priority;
  DBMS_OUTPUT.PUT_LINE('row by row : ' || v_count || ' rows in ' || (DBMS_UTILITY.GET_TIME - v_start) || ' hundredths of a second');
  ROLLBACK;

  v_start := DBMS_UTILITY.GET_TIME;
  pkg_cyberwatch.recalc_all_priorities(v_rows);
  SELECT COUNT(*) INTO v_count FROM incident_priority;
  DBMS_OUTPUT.PUT_LINE('bulk       : ' || v_count || ' rows in ' || (DBMS_UTILITY.GET_TIME - v_start) || ' hundredths of a second (OUT rows done = ' || v_rows || ')');
  ROLLBACK;
END;
/

PROMPT === Test 2 normal: recalculate all incidents, then count each level (expected 1854, 1230, 329, 1 and a total of 3414)
DECLARE
  v_rows NUMBER;
BEGIN
  pkg_cyberwatch.recalc_all_priorities(v_rows);
  DBMS_OUTPUT.PUT_LINE('rows done : ' || v_rows);
  DBMS_OUTPUT.PUT_LINE('Low       : ' || pkg_cyberwatch.count_by_level('Low'));
  DBMS_OUTPUT.PUT_LINE('Medium    : ' || pkg_cyberwatch.count_by_level('Medium'));
  DBMS_OUTPUT.PUT_LINE('High      : ' || pkg_cyberwatch.count_by_level('High'));
  DBMS_OUTPUT.PUT_LINE('Critical  : ' || pkg_cyberwatch.count_by_level('Critical'));
END;
/
SELECT COUNT(*) AS rows_in_priority, MIN(risk_score) AS min_score, MAX(risk_score) AS max_score FROM incident_priority;

PROMPT === Test 3 edge: run it a second time (expected: still 3414 rows, updated and not duplicated)
DECLARE
  v_rows NUMBER;
BEGIN
  pkg_cyberwatch.recalc_all_priorities(v_rows);
  DBMS_OUTPUT.PUT_LINE('rows done : ' || v_rows);
END;
/
SELECT COUNT(*) AS rows_in_priority FROM incident_priority;

PROMPT === Test 4 invalid: an unknown level and a NULL level
DECLARE
  PROCEDURE t (p_level IN VARCHAR2) IS
  BEGIN
    DBMS_OUTPUT.PUT_LINE('level ' || NVL(p_level, 'NULL') || ' -> ' || pkg_cyberwatch.count_by_level(p_level));
  EXCEPTION
    WHEN OTHERS THEN
      DBMS_OUTPUT.PUT_LINE('level ' || NVL(p_level, 'NULL') || ' -> ERROR ' || SQLERRM);
  END t;
BEGIN
  t('Urgent');
  t(NULL);
END;
/

PROMPT === Test 5 private subprogram: clamp_score must NOT be callable from outside (an error is expected here)
DECLARE
  v_r NUMBER;
BEGIN
  EXECUTE IMMEDIATE 'BEGIN :r := pkg_cyberwatch.clamp_score(150); END;' USING OUT v_r;
  DBMS_OUTPUT.PUT_LINE('PROBLEM: the private helper was callable, result ' || v_r);
EXCEPTION
  WHEN OTHERS THEN
    DBMS_OUTPUT.PUT_LINE('Private helper is hidden: ' || SQLERRM);
END;
/

PROMPT === Undo all test data (the table must be empty again)
ROLLBACK;
SELECT COUNT(*) AS rows_left FROM incident_priority;
SPOOL OFF