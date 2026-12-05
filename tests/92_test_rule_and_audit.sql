-- ============================================================
-- Name       : Nkwaya Frank
-- Student ID : 20251IMA029
-- Group      : I
-- Project    : CyberWatch (INSY 8311, Phase VI)
-- Script     : 92_test_rule_and_audit.sql
-- Purpose    : Test weekday, weekend and holiday behaviour and the audit log
-- ============================================================
SET DEFINE OFF
SET SERVEROUTPUT ON SIZE UNLIMITED
SET LINESIZE 170
SET PAGESIZE 60
COLUMN record_id FORMAT A12
COLUMN table_name FORMAT A20
COLUMN changed_by FORMAT A14
COLUMN new_value FORMAT A40
SPOOL C:\capstone\tests\92_test_rule_and_audit_output.txt

SELECT 'EVIDENCE: user=' || USER || ' pdb=' || SYS_CONTEXT('USERENV','CON_NAME') || ' time=' || TO_CHAR(SYSDATE,'DD-MON-YYYY HH24:MI:SS') AS evidence FROM dual;

DECLARE
  PROCEDURE run_test (p_label IN VARCHAR2, p_sql IN VARCHAR2, p_expect_denied IN BOOLEAN) IS
  BEGIN
    EXECUTE IMMEDIATE p_sql;
    IF p_expect_denied THEN
      DBMS_OUTPUT.PUT_LINE('FAIL ' || p_label || ': the action was allowed but must be denied');
    ELSE
      DBMS_OUTPUT.PUT_LINE('PASS ' || p_label || ': allowed as expected');
    END IF;
  EXCEPTION
    WHEN OTHERS THEN
      IF p_expect_denied AND SQLCODE = -20101 THEN
        DBMS_OUTPUT.PUT_LINE('PASS ' || p_label || ': denied -> ' || SUBSTR(SQLERRM, INSTR(SQLERRM,'DENIED'), 150));
      ELSE
        DBMS_OUTPUT.PUT_LINE('FAIL ' || p_label || ': unexpected error ' || SQLCODE);
      END IF;
  END run_test;
BEGIN
  -- A. WEEKDAY (Monday 07-DEC-2026): everything must be denied
  pkg_rule_control.set_test_date(DATE '2026-12-07');
  DBMS_OUTPUT.PUT_LINE('--- A. Weekday (test date Monday 07-DEC-2026)');
  run_test('A1 INSERT assignment', 'INSERT INTO incident_assignment (assignment_id, incident_id, officer_id, assigned_by, assigned_date) VALUES (seq_incident_assignment.NEXTVAL, 4025, 16, 15, SYSDATE)', TRUE);
  run_test('A2 UPDATE assignment', 'UPDATE incident_assignment SET officer_id = 16 WHERE incident_id = 4025', TRUE);
  run_test('A3 DELETE assignment', 'DELETE FROM incident_assignment WHERE incident_id = 4025', TRUE);
  run_test('A4 UPDATE incident', 'UPDATE incident SET status = status WHERE incident_id = 4025', TRUE);
  run_test('A5 DELETE incident', 'DELETE FROM incident WHERE incident_id = 4025', TRUE);
  run_test('A6 INSERT priority', 'INSERT INTO incident_priority (incident_id, risk_score, priority_level, calculated_at) VALUES (4025, 10, ''LOW'', SYSDATE)', TRUE);
  run_test('A7 INSERT response_log', 'INSERT INTO response_log (log_id, incident_id, officer_id, action_taken, action_date, status_after) VALUES (seq_response_log.NEXTVAL, 4025, 16, ''test'', SYSDATE, ''OPEN'')', TRUE);

  -- B. WEEKEND (Saturday 05-DEC-2026): must be allowed
  pkg_rule_control.set_test_date(DATE '2026-12-05');
  DBMS_OUTPUT.PUT_LINE('--- B. Weekend (test date Saturday 05-DEC-2026)');
  run_test('B1 INSERT assignment', 'INSERT INTO incident_assignment (assignment_id, incident_id, officer_id, assigned_by, assigned_date) VALUES (seq_incident_assignment.NEXTVAL, 4025, 16, 15, SYSDATE)', FALSE);
  run_test('B2 UPDATE incident', 'UPDATE incident SET status = status WHERE incident_id = 4025', FALSE);
  ROLLBACK;

  -- C. HOLIDAY on a weekend day (Saturday 26-DEC-2026, Boxing Day): must be denied
  pkg_rule_control.set_test_date(DATE '2026-12-26');
  DBMS_OUTPUT.PUT_LINE('--- C. Holiday (test date Saturday 26-DEC-2026)');
  run_test('C1 INSERT assignment', 'INSERT INTO incident_assignment (assignment_id, incident_id, officer_id, assigned_by, assigned_date) VALUES (seq_incident_assignment.NEXTVAL, 4025, 16, 15, SYSDATE)', TRUE);
  run_test('C2 UPDATE incident', 'UPDATE incident SET status = status WHERE incident_id = 4025', TRUE);

  pkg_rule_control.clear_test_date;
END;
/

-- D. Nothing was saved in the data tables (all rolled back or denied)
SELECT (SELECT COUNT(*) FROM incident_assignment) AS assignments,
       (SELECT COUNT(*) FROM response_log) AS response_logs,
       (SELECT COUNT(*) FROM incident_priority) AS priorities
  FROM dual;

-- E. The audit log kept every attempt, even after the rollback
SELECT result, action, table_name, COUNT(*) AS attempts
  FROM audit_log GROUP BY result, action, table_name ORDER BY result, table_name, action;

SELECT audit_id, table_name, record_id, action, result, changed_by, new_value
  FROM audit_log ORDER BY audit_id;

SPOOL OFF