-- ============================================================
-- Name       : Nkwaya Frank
-- Student ID : 20251IMA029
-- Group      : I
-- Project    : CyberWatch (cyber incident classification, risk prioritization and response tracking)
-- Script     : 02_proc_assign_incident.sql
-- Purpose    : Phase V procedure (IN, OUT) - gives an incident to an officer, Team Leader only
-- Run as     : frank_admin, already connected to the PDB
-- Needs      : fn_officer_workload (plsql/functions)
-- ============================================================
SET SQLBLANKLINES ON
SET DEFINE OFF
SET LINESIZE 150 PAGESIZE 50
SET SERVEROUTPUT ON
SPOOL C:\capstone\plsql\procedures\02_proc_assign_incident_output.txt
SELECT 'USER: ' || USER || ' | PDB: ' || SYS_CONTEXT('USERENV','CON_NAME') || ' | TIME: ' || TO_CHAR(SYSDATE,'YYYY-MM-DD HH24:MI:SS') AS evidence FROM dual;

CREATE OR REPLACE PROCEDURE proc_assign_incident (
  p_incident_id   IN  incident.incident_id%TYPE,
  p_officer_id    IN  response_officer.officer_id%TYPE,
  p_assigned_by   IN  response_officer.officer_id%TYPE,
  p_assignment_id OUT incident_assignment.assignment_id%TYPE
)
IS
  -- values that may change: edit them here only (design answer 3)
  c_role_leader     CONSTANT response_officer.role%TYPE := 'Team Leader';
  c_status_open     CONSTANT incident.status%TYPE := 'OPEN';
  c_status_assigned CONSTANT incident.status%TYPE := 'ASSIGNED';
  c_status_closed   CONSTANT incident.status%TYPE := 'CLOSED';
  c_status_archived CONSTANT incident.status%TYPE := 'ARCHIVED';
  c_yes             CONSTANT CHAR(1) := 'Y';
  c_max_active      CONSTANT NUMBER := 5;

  v_status          incident.status%TYPE;
  v_officer_name    response_officer.officer_name%TYPE;
  v_officer_active  response_officer.is_active%TYPE;
  v_assigner_role   response_officer.role%TYPE;
  v_assigner_active response_officer.is_active%TYPE;

  e_missing_input      EXCEPTION;
  PRAGMA EXCEPTION_INIT(e_missing_input, -20007);
  e_incident_not_found EXCEPTION;
  PRAGMA EXCEPTION_INIT(e_incident_not_found, -20001);
  e_officer_not_found  EXCEPTION;
  PRAGMA EXCEPTION_INIT(e_officer_not_found, -20002);
  e_officer_inactive   EXCEPTION;
  PRAGMA EXCEPTION_INIT(e_officer_inactive, -20003);
  e_not_team_leader    EXCEPTION;
  PRAGMA EXCEPTION_INIT(e_not_team_leader, -20004);
  e_bad_status         EXCEPTION;
  PRAGMA EXCEPTION_INIT(e_bad_status, -20005);
  e_incident_closed    EXCEPTION;
  PRAGMA EXCEPTION_INIT(e_incident_closed, -20006);
  e_too_many_active    EXCEPTION;
  PRAGMA EXCEPTION_INIT(e_too_many_active, -20010);
BEGIN
  -- the procedure can undo its own work only (design answer 5)
  SAVEPOINT sp_assign_incident;

  IF p_incident_id IS NULL OR p_officer_id IS NULL OR p_assigned_by IS NULL THEN
    RAISE_APPLICATION_ERROR(-20007, 'Incident, officer and assigned_by are all required');
  END IF;

  -- 1. the incident must exist, and its row is locked until the caller commits or rolls back
  BEGIN
    SELECT status INTO v_status FROM incident WHERE incident_id = p_incident_id FOR UPDATE;
  EXCEPTION
    WHEN NO_DATA_FOUND THEN
      RAISE_APPLICATION_ERROR(-20001, 'Incident not found: ' || p_incident_id);
  END;

  -- 2. only an OPEN incident can be assigned
  IF v_status IN (c_status_closed, c_status_archived) THEN
    RAISE_APPLICATION_ERROR(-20006, 'Incident ' || p_incident_id || ' is already ' || v_status);
  ELSIF v_status <> c_status_open THEN
    RAISE_APPLICATION_ERROR(-20005, 'Only an OPEN incident can be assigned, this one is ' || v_status);
  END IF;

  -- 3. the officer must exist and be active
  BEGIN
    SELECT officer_name, is_active INTO v_officer_name, v_officer_active
      FROM response_officer WHERE officer_id = p_officer_id;
  EXCEPTION
    WHEN NO_DATA_FOUND THEN
      RAISE_APPLICATION_ERROR(-20002, 'Officer not found: ' || p_officer_id);
  END;
  IF v_officer_active <> c_yes THEN
    RAISE_APPLICATION_ERROR(-20003, 'Officer ' || p_officer_id || ' is not active');
  END IF;

  -- 4. the person who assigns must exist, be active and be a Team Leader
  BEGIN
    SELECT role, is_active INTO v_assigner_role, v_assigner_active
      FROM response_officer WHERE officer_id = p_assigned_by;
  EXCEPTION
    WHEN NO_DATA_FOUND THEN
      RAISE_APPLICATION_ERROR(-20002, 'Officer not found: ' || p_assigned_by);
  END;
  IF v_assigner_role <> c_role_leader OR v_assigner_active <> c_yes THEN
    RAISE_APPLICATION_ERROR(-20004, 'Only an active Team Leader can assign incidents');
  END IF;

  -- 5. the three changes below succeed or fail as one unit
  INSERT INTO incident_assignment (assignment_id, incident_id, officer_id, assigned_by, assigned_date)
  VALUES (seq_incident_assignment.NEXTVAL, p_incident_id, p_officer_id, p_assigned_by, SYSDATE)
  RETURNING assignment_id INTO p_assignment_id;

  UPDATE incident
     SET status = c_status_assigned,
         updated_at = SYSDATE
   WHERE incident_id = p_incident_id;

  INSERT INTO response_log (log_id, incident_id, officer_id, action_taken, action_date, status_after)
  VALUES (seq_response_log.NEXTVAL, p_incident_id, p_assigned_by, 'Assigned to ' || v_officer_name, SYSDATE, c_status_assigned);

  -- 6. workload rule, checked after the changes so that the new assignment is counted
  IF fn_officer_workload(p_officer_id) > c_max_active THEN
    RAISE_APPLICATION_ERROR(-20010, 'Officer ' || p_officer_id || ' already has ' || c_max_active || ' active incidents');
  END IF;
EXCEPTION
  WHEN e_missing_input OR e_incident_not_found OR e_officer_not_found OR e_officer_inactive
       OR e_not_team_leader OR e_bad_status OR e_incident_closed OR e_too_many_active THEN
    ROLLBACK TO sp_assign_incident;
    p_assignment_id := NULL;
    RAISE;
  WHEN OTHERS THEN
    ROLLBACK TO sp_assign_incident;
    p_assignment_id := NULL;
    RAISE_APPLICATION_ERROR(-20009, 'proc_assign_incident failed: ' || SQLERRM);
END proc_assign_incident;
/
SHOW ERRORS

PROMPT === Test 1 normal: Team Leader 15 assigns incident 4025 to officer 13
DECLARE
  v_asg incident_assignment.assignment_id%TYPE;
BEGIN
  proc_assign_incident(4025, 13, 15, v_asg);
  DBMS_OUTPUT.PUT_LINE('T1 OK, OUT assignment id = ' || v_asg);
END;
/
PROMPT The three changes made by test 1 (assignment row, new status, log row):
SELECT assignment_id, incident_id, officer_id, assigned_by FROM incident_assignment;
SELECT incident_id, status FROM incident WHERE incident_id = 4025;
SELECT log_id, incident_id, officer_id, action_taken, status_after FROM response_log;

PROMPT === Tests 2 to 7: refused cases (edge and invalid), then the part-way failure
DECLARE
  v_open   incident.incident_id%TYPE;
  v_closed incident.incident_id%TYPE;
  v_last   incident.incident_id%TYPE;
  v_n      NUMBER;
  v_st     incident.status%TYPE;

  PROCEDURE t (p_label IN VARCHAR2, p_inc IN NUMBER, p_off IN NUMBER, p_by IN NUMBER) IS
    v_asg incident_assignment.assignment_id%TYPE;
  BEGIN
    proc_assign_incident(p_inc, p_off, p_by, v_asg);
    DBMS_OUTPUT.PUT_LINE(p_label || ' -> OK, assignment ' || v_asg);
  EXCEPTION
    WHEN OTHERS THEN
      DBMS_OUTPUT.PUT_LINE(p_label || ' -> ERROR ' || SQLERRM);
  END t;
BEGIN
  t('T2 incident already assigned', 4025, 14, 15);

  SELECT MIN(incident_id) INTO v_open FROM incident WHERE status = 'OPEN' AND incident_id <> 4025;

  UPDATE response_officer SET is_active = 'N' WHERE officer_id = 14;
  t('T3 officer is not active', v_open, 14, 15);

  t('T4 assigner is an Analyst', v_open, 16, 13);
  t('T5a incident does not exist', 99999, 16, 15);
  t('T5b officer does not exist', v_open, 99999, 15);
  t('T5c NULL incident', NULL, 16, 15);

  SELECT MIN(incident_id) INTO v_closed FROM incident WHERE status = 'OPEN' AND incident_id NOT IN (4025, v_open);
  UPDATE incident SET status = 'CLOSED' WHERE incident_id = v_closed;
  t('T6 closed incident', v_closed, 16, 15);

  DBMS_OUTPUT.PUT_LINE('--- T7 part-way failure: 6 incidents to officer 16, the limit is 5');
  FOR r IN (SELECT incident_id FROM (SELECT incident_id FROM incident
                                      WHERE status = 'OPEN' AND incident_id NOT IN (4025, v_open, v_closed)
                                      ORDER BY incident_id)
             WHERE ROWNUM <= 6)
  LOOP
    v_last := r.incident_id;
    t('T7 incident ' || r.incident_id || ' to officer 16', r.incident_id, 16, 15);
  END LOOP;

  SELECT COUNT(*) INTO v_n FROM incident_assignment WHERE officer_id = 16;
  DBMS_OUTPUT.PUT_LINE('T7 assignments of officer 16 : ' || v_n || ' (expected 5)');
  SELECT status INTO v_st FROM incident WHERE incident_id = v_last;
  DBMS_OUTPUT.PUT_LINE('T7 6th incident ' || v_last || ' status : ' || v_st || ' (expected OPEN, the change was undone)');
  SELECT COUNT(*) INTO v_n FROM response_log WHERE incident_id = v_last;
  DBMS_OUTPUT.PUT_LINE('T7 log rows of the 6th incident : ' || v_n || ' (expected 0)');
END;
/

PROMPT === Undo all test data (everything must be back to the start)
ROLLBACK;
SELECT (SELECT COUNT(*) FROM incident_assignment) AS assignments_left,
       (SELECT COUNT(*) FROM response_log) AS logs_left,
       (SELECT COUNT(*) FROM incident WHERE status = 'OPEN') AS open_incidents,
       (SELECT is_active FROM response_officer WHERE officer_id = 14) AS officer_14_active
  FROM dual;
SPOOL OFF