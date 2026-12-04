-- ============================================================
-- Name       : Nkwaya Frank
-- Student ID : 20251IMA029
-- Group      : I
-- Project    : CyberWatch (cyber incident classification, risk prioritization and response tracking)
-- Script     : 91_test_close_null_end_date.sql
-- Purpose    : Phase V test of proc_close_incident on an incident whose end_date IS NULL
-- Expected   : end_date is filled with today, and it is never before start_date; at the end ROLLBACK restores the data
-- Run as     : frank_admin, already connected to the PDB
-- ============================================================
SET SQLBLANKLINES ON
SET DEFINE OFF
SET SERVEROUTPUT ON SIZE UNLIMITED
SET LINESIZE 150 PAGESIZE 60
SPOOL C:\capstone\tests\91_test_close_null_end_date_output.txt
SELECT 'USER: ' || USER || ' | PDB: ' || SYS_CONTEXT('USERENV','CON_NAME') || ' | TIME: ' || TO_CHAR(SYSDATE,'YYYY-MM-DD HH24:MI:SS') AS evidence FROM dual;

PROMPT === Before the test: incident 2 (expected status OPEN, end_date empty)
SELECT incident_id, TO_CHAR(start_date,'YYYY-MM-DD') AS start_date, TO_CHAR(end_date,'YYYY-MM-DD') AS end_date, status FROM incident WHERE incident_id = 2;

PROMPT === Test: assign (OPEN to ASSIGNED), log (to IN_PROGRESS), close (to CLOSED)
DECLARE
  v_assignment_id NUMBER;
  v_status        VARCHAR2(20);
  v_end           DATE;
  v_start         DATE;
  v_final_status  VARCHAR2(20);
BEGIN
  proc_assign_incident(2, 13, 15, v_assignment_id);
  DBMS_OUTPUT.PUT_LINE('Step 1 assign OK, assignment id = ' || v_assignment_id);

  v_status := 'IN_PROGRESS';
  proc_log_response_action(2, 13, 'Analysis started (test)', v_status);
  DBMS_OUTPUT.PUT_LINE('Step 2 log OK, status = ' || v_status);

  proc_close_incident(2, 13, 'Closing test', v_end);
  DBMS_OUTPUT.PUT_LINE('Step 3 close OK, end_date returned = ' || TO_CHAR(v_end,'YYYY-MM-DD'));

  SELECT start_date, status INTO v_start, v_final_status FROM incident WHERE incident_id = 2;
  DBMS_OUTPUT.PUT_LINE('start_date = ' || TO_CHAR(v_start,'YYYY-MM-DD') || ' | status = ' || v_final_status);

  IF v_end IS NOT NULL AND v_end >= v_start AND v_end = TRUNC(SYSDATE) AND v_final_status = 'CLOSED' THEN
    DBMS_OUTPUT.PUT_LINE('RESULT: PASS (end_date filled with today, not before start_date, status CLOSED)');
  ELSE
    DBMS_OUTPUT.PUT_LINE('RESULT: FAIL');
  END IF;

  ROLLBACK;
  DBMS_OUTPUT.PUT_LINE('ROLLBACK done');
EXCEPTION
  WHEN OTHERS THEN
    DBMS_OUTPUT.PUT_LINE('RESULT: FAIL with error ' || SQLERRM);
    ROLLBACK;
END;
/

PROMPT === After ROLLBACK: incident 2 must be back to OPEN with an empty end_date
SELECT incident_id, TO_CHAR(start_date,'YYYY-MM-DD') AS start_date, TO_CHAR(end_date,'YYYY-MM-DD') AS end_date, status FROM incident WHERE incident_id = 2;

PROMPT === After ROLLBACK: no assignment and no log for incident 2 (expected 0 and 0)
SELECT (SELECT COUNT(*) FROM incident_assignment WHERE incident_id = 2) AS assignments,
       (SELECT COUNT(*) FROM response_log WHERE incident_id = 2) AS logs
  FROM dual;
SPOOL OFF