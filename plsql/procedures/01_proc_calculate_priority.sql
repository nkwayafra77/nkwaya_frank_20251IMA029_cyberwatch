-- ============================================================
-- Name       : Nkwaya Frank
-- Student ID : 20251IMA029
-- Group      : I
-- Project    : CyberWatch (cyber incident classification, risk prioritization and response tracking)
-- Script     : 01_proc_calculate_priority.sql
-- Purpose    : Phase V procedure (IN, OUT) - calculates and saves score and level of one incident
-- Run as     : frank_admin, already connected to the PDB
-- Needs      : fn_risk_score and fn_priority_level (plsql/functions)
-- ============================================================
SET SQLBLANKLINES ON
SET DEFINE OFF
SET LINESIZE 150 PAGESIZE 50
SET SERVEROUTPUT ON
SPOOL C:\capstone\plsql\procedures\01_proc_calculate_priority_output.txt
SELECT 'USER: ' || USER || ' | PDB: ' || SYS_CONTEXT('USERENV','CON_NAME') || ' | TIME: ' || TO_CHAR(SYSDATE,'YYYY-MM-DD HH24:MI:SS') AS evidence FROM dual;

CREATE OR REPLACE PROCEDURE proc_calculate_priority (
  p_incident_id IN  incident.incident_id%TYPE,
  p_score       OUT incident_priority.risk_score%TYPE,
  p_level       OUT incident_priority.priority_level%TYPE
)
IS
  e_missing_input      EXCEPTION;
  PRAGMA EXCEPTION_INIT(e_missing_input, -20007);
  e_incident_not_found EXCEPTION;
  PRAGMA EXCEPTION_INIT(e_incident_not_found, -20001);
  e_out_of_range       EXCEPTION;
  PRAGMA EXCEPTION_INIT(e_out_of_range, -20008);
BEGIN
  -- the procedure can undo its own work only (design answer 5)
  SAVEPOINT sp_calc_priority;

  IF p_incident_id IS NULL THEN
    RAISE_APPLICATION_ERROR(-20007, 'Incident id is missing');
  END IF;

  -- fn_risk_score raises ORA-20001 when the incident does not exist
  p_score := fn_risk_score(p_incident_id);
  p_level := fn_priority_level(p_score);

  MERGE INTO incident_priority ip
  USING (SELECT p_incident_id AS incident_id FROM dual) src
     ON (ip.incident_id = src.incident_id)
   WHEN MATCHED THEN
     UPDATE SET ip.risk_score = p_score,
                ip.priority_level = p_level,
                ip.calculated_at = SYSDATE
   WHEN NOT MATCHED THEN
     INSERT (incident_id, risk_score, priority_level, calculated_at)
     VALUES (src.incident_id, p_score, p_level, SYSDATE);
EXCEPTION
  WHEN e_missing_input OR e_incident_not_found OR e_out_of_range THEN
    ROLLBACK TO sp_calc_priority;
    p_score := NULL;
    p_level := NULL;
    RAISE;
  WHEN OTHERS THEN
    ROLLBACK TO sp_calc_priority;
    p_score := NULL;
    p_level := NULL;
    RAISE_APPLICATION_ERROR(-20009, 'proc_calculate_priority failed: ' || SQLERRM);
END proc_calculate_priority;
/
SHOW ERRORS

PROMPT === Test 1 normal: incident 179 (expected score 5.45, level Low)
DECLARE
  v_score incident_priority.risk_score%TYPE;
  v_level incident_priority.priority_level%TYPE;
BEGIN
  proc_calculate_priority(179, v_score, v_level);
  DBMS_OUTPUT.PUT_LINE('incident 179 -> score ' || v_score || ' level ' || v_level);
END;
/
SELECT incident_id, risk_score, priority_level FROM incident_priority;

PROMPT === Test 2 normal: run the same incident again (expected: still 1 row, updated not duplicated)
DECLARE
  v_score incident_priority.risk_score%TYPE;
  v_level incident_priority.priority_level%TYPE;
BEGIN
  proc_calculate_priority(179, v_score, v_level);
  DBMS_OUTPUT.PUT_LINE('incident 179 -> score ' || v_score || ' level ' || v_level);
END;
/
SELECT COUNT(*) AS rows_in_priority FROM incident_priority;

PROMPT === Test 3 edge: the incident with the highest score, and the one with the lowest score
DECLARE
  v_id    incident.incident_id%TYPE;
  v_score incident_priority.risk_score%TYPE;
  v_level incident_priority.priority_level%TYPE;
BEGIN
  SELECT incident_id INTO v_id FROM (SELECT incident_id FROM incident ORDER BY fn_risk_score(incident_id) DESC, incident_id) WHERE ROWNUM = 1;
  proc_calculate_priority(v_id, v_score, v_level);
  DBMS_OUTPUT.PUT_LINE('highest: incident ' || v_id || ' -> score ' || v_score || ' level ' || v_level);
  SELECT incident_id INTO v_id FROM (SELECT incident_id FROM incident ORDER BY fn_risk_score(incident_id) ASC, incident_id) WHERE ROWNUM = 1;
  proc_calculate_priority(v_id, v_score, v_level);
  DBMS_OUTPUT.PUT_LINE('lowest : incident ' || v_id || ' -> score ' || v_score || ' level ' || v_level);
END;
/

PROMPT === Test 4 invalid: an incident that does not exist, and a NULL incident (nothing must be saved)
SELECT COUNT(*) AS rows_before FROM incident_priority;
DECLARE
  v_score incident_priority.risk_score%TYPE;
  v_level incident_priority.priority_level%TYPE;
  PROCEDURE t (p_id IN NUMBER) IS
  BEGIN
    proc_calculate_priority(p_id, v_score, v_level);
    DBMS_OUTPUT.PUT_LINE('incident ' || NVL(TO_CHAR(p_id), 'NULL') || ' -> score ' || v_score || ' level ' || v_level);
  EXCEPTION
    WHEN OTHERS THEN
      DBMS_OUTPUT.PUT_LINE('incident ' || NVL(TO_CHAR(p_id), 'NULL') || ' -> ERROR ' || SQLERRM || ' | OUT score is ' || NVL(TO_CHAR(v_score), 'NULL'));
  END t;
BEGIN
  t(99999);
  t(NULL);
END;
/
SELECT COUNT(*) AS rows_after FROM incident_priority;

PROMPT === Undo all test data (the table must be empty again)
ROLLBACK;
SELECT COUNT(*) AS rows_left FROM incident_priority;
SPOOL OFF