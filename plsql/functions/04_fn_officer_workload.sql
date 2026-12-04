-- ============================================================
-- Name       : Nkwaya Frank
-- Student ID : 20251IMA029
-- Group      : I
-- Project    : CyberWatch (cyber incident classification, risk prioritization and response tracking)
-- Script     : 04_fn_officer_workload.sql
-- Purpose    : Phase V function (look up) - number of active incidents of one officer
-- Run as     : frank_admin, already connected to the PDB
-- ============================================================
SET SQLBLANKLINES ON
SET DEFINE OFF
SET LINESIZE 150 PAGESIZE 50
SET SERVEROUTPUT ON
SPOOL C:\capstone\plsql\functions\04_fn_officer_workload_output.txt
SELECT 'USER: ' || USER || ' | PDB: ' || SYS_CONTEXT('USERENV','CON_NAME') || ' | TIME: ' || TO_CHAR(SYSDATE,'YYYY-MM-DD HH24:MI:SS') AS evidence FROM dual;

CREATE OR REPLACE FUNCTION fn_officer_workload (
  p_officer_id IN response_officer.officer_id%TYPE
) RETURN NUMBER
IS
  -- statuses that count as active work (design answer 3)
  c_status_assigned CONSTANT incident.status%TYPE := 'ASSIGNED';
  c_status_progress CONSTANT incident.status%TYPE := 'IN_PROGRESS';

  v_officer_id response_officer.officer_id%TYPE;
  v_count      NUMBER;
BEGIN
  IF p_officer_id IS NULL THEN
    RAISE_APPLICATION_ERROR(-20007, 'Officer id is missing');
  END IF;

  -- the officer must exist, otherwise NO_DATA_FOUND
  SELECT officer_id
    INTO v_officer_id
    FROM response_officer
   WHERE officer_id = p_officer_id;

  SELECT COUNT(DISTINCT i.incident_id)
    INTO v_count
    FROM incident_assignment ia
    JOIN incident i ON i.incident_id = ia.incident_id
   WHERE ia.officer_id = p_officer_id
     AND i.status IN (c_status_assigned, c_status_progress);

  RETURN v_count;
EXCEPTION
  WHEN NO_DATA_FOUND THEN
    RAISE_APPLICATION_ERROR(-20002, 'Officer not found: ' || p_officer_id);
  WHEN OTHERS THEN
    IF SQLCODE = -20007 THEN
      RAISE;
    END IF;
    RAISE_APPLICATION_ERROR(-20009, 'fn_officer_workload failed: ' || SQLERRM);
END fn_officer_workload;
/
SHOW ERRORS

PROMPT === Test 1 normal: workload of each officer today (all 0, no assignments yet)
SELECT officer_id, role, fn_officer_workload(officer_id) AS active_incidents FROM response_officer ORDER BY officer_id;

PROMPT === Test 2 invalid: an officer that does not exist, and a NULL officer
DECLARE
  PROCEDURE t (p_officer IN NUMBER) IS
  BEGIN
    DBMS_OUTPUT.PUT_LINE('officer ' || NVL(TO_CHAR(p_officer), 'NULL') || ' -> ' || fn_officer_workload(p_officer));
  EXCEPTION
    WHEN OTHERS THEN
      DBMS_OUTPUT.PUT_LINE('officer ' || NVL(TO_CHAR(p_officer), 'NULL') || ' -> ERROR ' || SQLERRM);
  END t;
BEGIN
  t(99999);
  t(NULL);
END;
/

PROMPT === Test 3 proof that it counts: one temporary assignment for officer 13, then ROLLBACK
INSERT INTO incident_assignment (assignment_id, incident_id, officer_id, assigned_by, assigned_date) VALUES (seq_incident_assignment.NEXTVAL, 4025, 13, 15, SYSDATE);
UPDATE incident SET status = 'ASSIGNED' WHERE incident_id = 4025;
PROMPT Inside the transaction (expected 1):
SELECT fn_officer_workload(13) AS officer_13_workload FROM dual;
ROLLBACK;
PROMPT After ROLLBACK (expected 0, and incident 4025 back to OPEN):
SELECT fn_officer_workload(13) AS officer_13_workload FROM dual;
SELECT incident_id, status FROM incident WHERE incident_id = 4025;
SELECT COUNT(*) AS assignments_left FROM incident_assignment;
SPOOL OFF