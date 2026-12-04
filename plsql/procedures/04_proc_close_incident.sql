-- ============================================================
-- Name       : Nkwaya Frank
-- Student ID : 20251IMA029
-- Group      : I
-- Project    : CyberWatch (cyber incident classification, risk prioritization and response tracking)
-- Script     : 04_proc_close_incident.sql
-- Purpose    : Phase V procedure (IN, OUT) - closes an incident, writes the log and sets the end date
-- Run as     : frank_admin, already connected to the PDB
-- Needs      : proc_log_response_action (plsql/procedures), proc_assign_incident (used in the tests)
-- ============================================================
SET SQLBLANKLINES ON
SET DEFINE OFF
SET LINESIZE 150 PAGESIZE 50
SET SERVEROUTPUT ON
SPOOL C:\capstone\plsql\procedures\04_proc_close_incident_output.txt
SELECT 'USER: ' || USER || ' | PDB: ' || SYS_CONTEXT('USERENV','CON_NAME') || ' | TIME: ' || TO_CHAR(SYSDATE,'YYYY-MM-DD HH24:MI:SS') AS evidence FROM dual;

CREATE OR REPLACE PROCEDURE proc_close_incident (
  p_incident_id IN  incident.incident_id%TYPE,
  p_officer_id  IN  response_officer.officer_id%TYPE,
  p_note        IN  response_log.action_taken%TYPE,
  p_end_date    OUT incident.end_date%TYPE
)
IS
  c_status_closed CONSTANT incident.status%TYPE := 'CLOSED';
  c_default_note  CONSTANT response_log.action_taken%TYPE := 'Incident closed';

  v_status incident.status%TYPE := c_status_closed;
  v_note   response_log.action_taken%TYPE;

  e_missing_input      EXCEPTION;
  PRAGMA EXCEPTION_INIT(e_missing_input, -20007);
  e_incident_not_found EXCEPTION;
  PRAGMA EXCEPTION_INIT(e_incident_not_found, -20001);
  e_officer_not_found  EXCEPTION;
  PRAGMA EXCEPTION_INIT(e_officer_not_found, -20002);
  e_officer_inactive   EXCEPTION;
  PRAGMA EXCEPTION_INIT(e_officer_inactive, -20003);
  e_bad_status         EXCEPTION;
  PRAGMA EXCEPTION_INIT(e_bad_status, -20005);
  e_incident_closed    EXCEPTION;
  PRAGMA EXCEPTION_INIT(e_incident_closed, -20006);
  e_not_assigned       EXCEPTION;
  PRAGMA EXCEPTION_INIT(e_not_assigned, -20011);
BEGIN
  -- the procedure can undo its own work only (design answer 5)
  SAVEPOINT sp_close_incident;
  p_end_date := NULL;

  IF p_incident_id IS NULL OR p_officer_id IS NULL THEN
    RAISE_APPLICATION_ERROR(-20007, 'Incident and officer are both required');
  END IF;

  v_note := NVL(TRIM(p_note), c_default_note);

  -- writes the log and moves the status to CLOSED; it checks every rule
  proc_log_response_action(p_incident_id, p_officer_id, v_note, v_status);

  -- the end date is filled only when it is empty, and never before the start date
  UPDATE incident
     SET end_date = GREATEST(NVL(start_date, TRUNC(SYSDATE)), TRUNC(SYSDATE)),
         updated_at = SYSDATE
   WHERE incident_id = p_incident_id
     AND end_date IS NULL;

  SELECT end_date INTO p_end_date FROM incident WHERE incident_id = p_incident_id;
EXCEPTION
  WHEN e_missing_input OR e_incident_not_found OR e_officer_not_found OR e_officer_inactive
       OR e_bad_status OR e_incident_closed OR e_not_assigned THEN
    ROLLBACK TO sp_close_incident;
    p_end_date := NULL;
    RAISE;
  WHEN OTHERS THEN
    ROLLBACK TO sp_close_incident;
    p_end_date := NULL;
    RAISE_APPLICATION_ERROR(-20009, 'proc_close_incident failed: ' || SQLERRM);
END proc_close_incident;
/
SHOW ERRORS

PROMPT === Tests (setup: three incidents are assigned to officer 13 by Team Leader 15)
DECLARE
  v_asg    incident_assignment.assignment_id%TYPE;
  v_a      incident.incident_id%TYPE := 4025;
  v_b      incident.incident_id%TYPE;
  v_c      incident.incident_id%TYPE;
  v_before incident.end_date%TYPE;
  v_after  incident.end_date%TYPE;
  v_n      NUMBER;
  v_st     incident.status%TYPE;
  v_text   response_log.action_taken%TYPE;

  PROCEDURE t (p_label IN VARCHAR2, p_inc IN NUMBER, p_off IN NUMBER, p_note IN VARCHAR2) IS
    v_end incident.end_date%TYPE;
  BEGIN
    proc_close_incident(p_inc, p_off, p_note, v_end);
    DBMS_OUTPUT.PUT_LINE(p_label || ' -> OK, OUT end date = ' || TO_CHAR(v_end, 'YYYY-MM-DD'));
  EXCEPTION
    WHEN OTHERS THEN
      DBMS_OUTPUT.PUT_LINE(p_label || ' -> ERROR ' || SQLERRM);
  END t;

  -- assigns an incident to officer 13 and moves it to IN_PROGRESS
  PROCEDURE go (p_inc IN NUMBER) IS
    v_s incident.status%TYPE := 'IN_PROGRESS';
    v_x incident_assignment.assignment_id%TYPE;
  BEGIN
    proc_assign_incident(p_inc, 13, 15, v_x);
    proc_log_response_action(p_inc, 13, 'Started the analysis', v_s);
  END go;
BEGIN
  SELECT MIN(incident_id) INTO v_c FROM incident WHERE status = 'OPEN' AND incident_id <> 4025;
  SELECT MIN(incident_id) INTO v_b FROM incident WHERE status = 'OPEN' AND end_date IS NOT NULL AND incident_id NOT IN (4025, v_c);
  IF v_b IS NULL THEN
    SELECT MIN(incident_id) INTO v_b FROM incident WHERE status = 'OPEN' AND incident_id NOT IN (4025, v_c);
  END IF;

  go(v_a);
  proc_assign_incident(v_c, 13, 15, v_asg);
  go(v_b);

  DBMS_OUTPUT.PUT_LINE('--- normal cases');
  t('T1 close incident ' || v_a || ' with a note', v_a, 13, 'Threat removed, systems restored');

  SELECT end_date INTO v_before FROM incident WHERE incident_id = v_b;
  t('T2 close incident ' || v_b || ' with a NULL note (default text)', v_b, 13, NULL);
  SELECT end_date INTO v_after FROM incident WHERE incident_id = v_b;
  DBMS_OUTPUT.PUT_LINE('T2 end date before = ' || NVL(TO_CHAR(v_before, 'YYYY-MM-DD'), 'NULL') || ', after = ' || TO_CHAR(v_after, 'YYYY-MM-DD') || ' (a filled end date must not change)');
  SELECT action_taken INTO v_text FROM response_log WHERE incident_id = v_b AND status_after = 'CLOSED';
  DBMS_OUTPUT.PUT_LINE('T2 log text = ' || v_text || ' (expected: Incident closed)');

  DBMS_OUTPUT.PUT_LINE('--- invalid cases (nothing must be saved)');
  t('T3 close the same incident again', v_a, 13, 'Again');
  t('T4 incident ' || v_c || ' is only ASSIGNED', v_c, 13, 'Too early');
  t('T5 officer 16 is not assigned', v_c, 16, 'Not mine');
  t('T6a NULL incident', NULL, 13, 'No incident');
  t('T6b incident does not exist', 99999, 13, 'Ghost incident');
  t('T6c officer does not exist', v_c, 99999, 'Ghost officer');

  DBMS_OUTPUT.PUT_LINE('--- proof');
  SELECT COUNT(*) INTO v_n FROM response_log WHERE incident_id = v_a;
  DBMS_OUTPUT.PUT_LINE('log rows of incident ' || v_a || ' : ' || v_n || ' (expected 3: assigned, started, closed)');
  SELECT status INTO v_st FROM incident WHERE incident_id = v_c;
  SELECT COUNT(*) INTO v_n FROM response_log WHERE incident_id = v_c;
  DBMS_OUTPUT.PUT_LINE('incident ' || v_c || ' status : ' || v_st || ', log rows : ' || v_n || ' (expected ASSIGNED and 1)');
END;
/

PROMPT === Undo all test data (everything must be back to the start)
ROLLBACK;
SELECT (SELECT COUNT(*) FROM incident_assignment) AS assignments_left,
       (SELECT COUNT(*) FROM response_log) AS logs_left,
       (SELECT COUNT(*) FROM incident WHERE status = 'OPEN') AS open_incidents
  FROM dual;
SPOOL OFF