-- ============================================================
-- Name       : Nkwaya Frank
-- Student ID : 20251IMA029
-- Group      : I
-- Project    : CyberWatch (INSY 8311, Phase VI)
-- Script     : 04_simple_triggers.sql
-- Purpose    : Rule procedure and 3 simple statement-level triggers
-- ============================================================
SET DEFINE OFF
SET SERVEROUTPUT ON
SET LINESIZE 150
SET PAGESIZE 50
SPOOL C:\capstone\plsql\triggers\04_simple_triggers_output.txt

SELECT 'EVIDENCE: user=' || USER || ' pdb=' || SYS_CONTEXT('USERENV','CON_NAME') || ' time=' || TO_CHAR(SYSDATE,'DD-MON-YYYY HH24:MI:SS') AS evidence FROM dual;

CREATE OR REPLACE PROCEDURE proc_enforce_rule (
  p_table_name IN VARCHAR2,
  p_action     IN VARCHAR2,
  p_record_id  IN VARCHAR2 DEFAULT 'STATEMENT',
  p_detail     IN VARCHAR2 DEFAULT NULL
) IS
  v_day VARCHAR2(10);
BEGIN
  v_day := pkg_rule_control.fn_check_day;
  IF v_day = 'OK' THEN
    proc_write_audit(p_table_name, p_record_id, p_action, 'ALLOWED', NULL, p_detail);
  ELSE
    proc_write_audit(p_table_name, p_record_id, p_action, 'DENIED', NULL,
                     'Blocked because the day is a ' || v_day);
    RAISE_APPLICATION_ERROR(-20101,
      'DENIED: ' || p_action || ' on ' || UPPER(p_table_name) ||
      ' is not allowed on weekdays or public holidays (today is a ' || v_day ||
      '). Try again on a weekend that is not a holiday.');
  END IF;
END proc_enforce_rule;
/

CREATE OR REPLACE TRIGGER trg_assignment_rule
BEFORE INSERT OR UPDATE OR DELETE ON incident_assignment
DECLARE
  v_action VARCHAR2(10);
BEGIN
  v_action := CASE WHEN INSERTING THEN 'INSERT' WHEN UPDATING THEN 'UPDATE' ELSE 'DELETE' END;
  proc_enforce_rule('INCIDENT_ASSIGNMENT', v_action);
END trg_assignment_rule;
/

CREATE OR REPLACE TRIGGER trg_response_log_rule
BEFORE INSERT OR UPDATE OR DELETE ON response_log
DECLARE
  v_action VARCHAR2(10);
BEGIN
  v_action := CASE WHEN INSERTING THEN 'INSERT' WHEN UPDATING THEN 'UPDATE' ELSE 'DELETE' END;
  proc_enforce_rule('RESPONSE_LOG', v_action);
END trg_response_log_rule;
/

CREATE OR REPLACE TRIGGER trg_priority_rule
BEFORE INSERT OR UPDATE OR DELETE ON incident_priority
DECLARE
  v_action VARCHAR2(10);
BEGIN
  v_action := CASE WHEN INSERTING THEN 'INSERT' WHEN UPDATING THEN 'UPDATE' ELSE 'DELETE' END;
  proc_enforce_rule('INCIDENT_PRIORITY', v_action);
END trg_priority_rule;
/

SHOW ERRORS

SELECT object_name, object_type, status FROM user_objects
 WHERE object_name IN ('PROC_ENFORCE_RULE','TRG_ASSIGNMENT_RULE','TRG_RESPONSE_LOG_RULE','TRG_PRIORITY_RULE')
 ORDER BY object_name;

SELECT trigger_name, table_name, triggering_event, status FROM user_triggers ORDER BY trigger_name;

SPOOL OFF