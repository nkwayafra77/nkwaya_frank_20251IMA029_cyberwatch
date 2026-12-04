-- ============================================================
-- Name       : Nkwaya Frank
-- Student ID : 20251IMA029
-- Group      : I
-- Project    : CyberWatch (cyber incident classification, risk prioritization and response tracking)
-- Script     : 03_proc_log_response_action.sql
-- Purpose    : Phase V procedure (IN, IN OUT) - records an officer action and moves the incident status
-- Run as     : frank_admin, already connected to the PDB
-- Needs      : fn_valid_status_change (plsql/functions), proc_assign_incident (used in the tests)
-- ============================================================
SET SQLBLANKLINES ON
SET DEFINE OFF
SET LINESIZE 150 PAGESIZE 50
SET SERVEROUTPUT ON
SPOOL C:\capstone\plsql\procedures\03_proc_log_response_action_output.txt
SELECT 'USER: ' || USER || ' | PDB: ' || SYS_CONTEXT('USERENV','CON_NAME') || ' | TIME: ' || TO_CHAR(SYSDATE,'YYYY-MM-DD HH24:MI:SS') AS evidence FROM dual;

CREATE OR REPLACE PROCEDURE proc_log_response_action (
  p_incident_id IN     incident.incident_id%TYPE,
  p_officer_id  IN     response_officer.officer_id%TYPE,
  p_action      IN     response_log.action_taken%TYPE,
  p_status      IN OUT incident.status%TYPE
)
IS
  -- p_status IN : the new status wanted, NULL means keep the current status
  -- p_status OUT: the status really saved
  c_status_closed   CONSTANT incident.status%TYPE := 'CLOSED';
  c_status_archived CONSTANT incident.status%TYPE := 'ARCHIVED';
  c_yes             CONSTANT CHAR(1) := 'Y';
  c_allowed         CONSTANT CHAR(1) := 'Y';

  v_status   incident.status%TYPE;
  v_new      incident.status%TYPE;
  v_active   response_officer.is_active%TYPE;
  v_assigned NUMBER;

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
  SAVEPOINT sp_log_action;

  IF p_incident_id IS NULL OR p_officer_id IS NULL OR TRIM(p_action) IS NULL THEN
    RAISE_APPLICATION_ERROR(-20007, 'Incident, officer and action text are all required');
  END IF;

  -- 1. the incident must exist, and its row is locked until the caller commits or rolls back
  BEGIN
    SELECT status INTO v_status FROM incident WHERE incident_id = p_incident_id FOR UPDATE;
  EXCEPTION
    WHEN NO_DATA_FOUND THEN
      RAISE_APPLICATION_ERROR(-20001, 'Incident not found: ' || p_incident_id);
  END;

  IF v_status IN (c_status_closed, c_status_archived) THEN
    RAISE_APPLICATION_ERROR(-20006, 'Incident ' || p_incident_id || ' is already ' || v_status);
  END IF;

  -- 2. the officer must exist, be active and be assigned to this incident
  BEGIN
    SELECT is_active INTO v_active FROM response_officer WHERE officer_id = p_officer_id;
  EXCEPTION
    WHEN NO_DATA_FOUND THEN
      RAISE_APPLICATION_ERROR(-20002, 'Officer not found: ' || p_officer_id);
  END;
  IF v_active <> c_yes THEN
    RAISE_APPLICATION_ERROR(-20003, 'Officer ' || p_officer_id || ' is not active');
  END IF;

  SELECT COUNT(*) INTO v_assigned
    FROM incident_assignment
   WHERE incident_id = p_incident_id AND officer_id = p_officer_id;
  IF v_assigned = 0 THEN
    RAISE_APPLICATION_ERROR(-20011, 'Officer ' || p_officer_id || ' is not assigned to incident ' || p_incident_id);
  END IF;

  -- 3. the status change must follow the allowed order
  v_new := NVL(UPPER(TRIM(p_status)), v_status);
  IF fn_valid_status_change(v_status, v_new) <> c_allowed THEN
    RAISE_APPLICATION_ERROR(-20005, 'Status change not allowed: ' || v_status || ' to ' || v_new);
  END IF;

  -- 4. the two changes below succeed or fail as one unit
  INSERT INTO response_log (log_id, incident_id, officer_id, action_taken, action_date, status_after)
  VALUES (seq_response_log.NEXTVAL, p_incident_id, p_officer_id, p_action, SYSDATE, v_new);

  IF v_new <> v_status THEN
    UPDATE incident
       SET status = v_new,
           updated_at = SYSDATE
     WHERE incident_id = p_incident_id;
  END IF;

  p_status := v_new;
EXCEPTION
  WHEN e_missing_input OR e_incident_not_found OR e_officer_not_found OR e_officer_inactive
       OR e_bad_status OR e_incident_closed OR e_not_assigned THEN
    ROLLBACK TO sp_log_action;
    RAISE;
  WHEN OTHERS THEN
    ROLLBACK TO sp_log_action;
    RAISE_APPLICATION_ERROR(-20009, 'proc_log_response_action failed: ' || SQLERRM);
END proc_log_response_action;
/
SHOW ERRORS

PROMPT === Tests (setup: Team Leader 15 assigns incident 4025 to officer 13 with proc_assign_incident)
DECLARE
  v_asg incident_assignment.assignment_id%TYPE;
  v_n   NUMBER;
  v_st  incident.status%TYPE;

  PROCEDURE t (p_label IN VARCHAR2, p_inc IN NUMBER, p_off IN NUMBER, p_action IN VARCHAR2, p_new IN VARCHAR2) IS
    v_status incident.status%TYPE := p_new;
  BEGIN
    proc_log_response_action(p_inc, p_off, p_action, v_status);
    DBMS_OUTPUT.PUT_LINE(p_label || ' -> OK, OUT status = ' || v_status);
  EXCEPTION
    WHEN OTHERS THEN
      DBMS_OUTPUT.PUT_LINE(p_label || ' -> ERROR ' || SQLERRM || ' | status variable is ' || NVL(v_status, 'NULL'));
  END t;
BEGIN
  proc_assign_incident(4025, 13, 15, v_asg);

  DBMS_OUTPUT.PUT_LINE('--- normal cases');
  t('T1 move to IN_PROGRESS', 4025, 13, 'Started the analysis', 'IN_PROGRESS');
  t('T2 keep status (NULL in)', 4025, 13, 'Added a note', NULL);

  DBMS_OUTPUT.PUT_LINE('--- invalid cases (nothing must be saved)');
  t('T3 jump to ARCHIVED', 4025, 13, 'Try to archive', 'ARCHIVED');
  t('T4 step back to OPEN', 4025, 13, 'Try to reopen', 'OPEN');
  t('T5 status that does not exist', 4025, 13, 'Bad status', 'DELETED');
  t('T6 officer 16 is not assigned', 4025, 16, 'Not my incident', NULL);

  UPDATE response_officer SET is_active = 'N' WHERE officer_id = 14;
  t('T7 officer 14 is not active', 4025, 14, 'Inactive officer', NULL);

  t('T8 incident does not exist', 99999, 13, 'Ghost incident', NULL);
  t('T9 officer does not exist', 4025, 99999, 'Ghost officer', NULL);
  t('T10 NULL incident', NULL, 13, 'No incident', NULL);
  t('T11 empty action text', 4025, 13, '   ', NULL);
  t('T12 action text too long (OTHERS branch)', 4025, 13, RPAD('x', 1001, 'x'), NULL);

  DBMS_OUTPUT.PUT_LINE('--- proof: only T1 and T2 saved something');
  SELECT COUNT(*) INTO v_n FROM response_log WHERE incident_id = 4025;
  DBMS_OUTPUT.PUT_LINE('log rows of incident 4025 : ' || v_n || ' (expected 3: the assignment, T1 and T2)');
  SELECT status INTO v_st FROM incident WHERE incident_id = 4025;
  DBMS_OUTPUT.PUT_LINE('status of incident 4025   : ' || v_st || ' (expected IN_PROGRESS)');

  DBMS_OUTPUT.PUT_LINE('--- edge case: a closed incident accepts no more actions');
  UPDATE incident SET status = 'CLOSED' WHERE incident_id = 4025;
  t('T13 incident is CLOSED', 4025, 13, 'Late note', NULL);
END;
/
PROMPT The log lines of incident 4025 (before the rollback):
SELECT log_id, officer_id, action_taken, status_after FROM response_log WHERE incident_id = 4025 ORDER BY log_id;

PROMPT === Undo all test data (everything must be back to the start)
ROLLBACK;
SELECT (SELECT COUNT(*) FROM incident_assignment) AS assignments_left,
       (SELECT COUNT(*) FROM response_log) AS logs_left,
       (SELECT COUNT(*) FROM incident WHERE status = 'OPEN') AS open_incidents,
       (SELECT is_active FROM response_officer WHERE officer_id = 14) AS officer_14_active
  FROM dual;
SPOOL OFF