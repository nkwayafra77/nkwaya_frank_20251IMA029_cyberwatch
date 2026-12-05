-- ============================================================
-- Name       : Nkwaya Frank
-- Student ID : 20251IMA029
-- Group      : I
-- Project    : CyberWatch (INSY 8311, Phase VI)
-- Script     : 05_compound_trigger.sql
-- Purpose    : ONE compound trigger on INCIDENT (rule + audit)
-- ============================================================
SET DEFINE OFF
SET SERVEROUTPUT ON
SET LINESIZE 150
SET PAGESIZE 50
SPOOL C:\capstone\plsql\triggers\05_compound_trigger_output.txt

SELECT 'EVIDENCE: user=' || USER || ' pdb=' || SYS_CONTEXT('USERENV','CON_NAME') || ' time=' || TO_CHAR(SYSDATE,'DD-MON-YYYY HH24:MI:SS') AS evidence FROM dual;

CREATE OR REPLACE TRIGGER trg_incident_compound
FOR INSERT OR UPDATE OR DELETE ON incident
COMPOUND TRIGGER

  TYPE t_ids IS TABLE OF VARCHAR2(100) INDEX BY PLS_INTEGER;
  g_ids    t_ids;
  g_count  PLS_INTEGER := 0;
  g_action VARCHAR2(10);
  c_max    CONSTANT PLS_INTEGER := 200;

  BEFORE STATEMENT IS
    v_day VARCHAR2(10);
  BEGIN
    g_ids.DELETE;
    g_count  := 0;
    g_action := CASE WHEN INSERTING THEN 'INSERT' WHEN UPDATING THEN 'UPDATE' ELSE 'DELETE' END;
    v_day := pkg_rule_control.fn_check_day;
    IF v_day <> 'OK' THEN
      proc_write_audit('INCIDENT', 'STATEMENT', g_action, 'DENIED', NULL,
                       'Blocked because the day is a ' || v_day);
      RAISE_APPLICATION_ERROR(-20101,
        'DENIED: ' || g_action || ' on INCIDENT' ||
        ' is not allowed on weekdays or public holidays (today is a ' || v_day ||
        '). Try again on a weekend that is not a holiday.');
    END IF;
  END BEFORE STATEMENT;

  AFTER EACH ROW IS
  BEGIN
    g_count := g_count + 1;
    IF g_count <= c_max THEN
      g_ids(g_count) := TO_CHAR(NVL(:NEW.incident_id, :OLD.incident_id));
    END IF;
  END AFTER EACH ROW;

  AFTER STATEMENT IS
  BEGIN
    FOR i IN 1 .. g_ids.COUNT LOOP
      proc_write_audit('INCIDENT', g_ids(i), g_action, 'ALLOWED', NULL, 'Row changed');
    END LOOP;
    IF g_count > c_max THEN
      proc_write_audit('INCIDENT', 'SUMMARY', g_action, 'ALLOWED', NULL,
                       g_count || ' rows changed, first ' || c_max || ' logged');
    END IF;
  END AFTER STATEMENT;

END trg_incident_compound;
/

SHOW ERRORS

SELECT object_name, object_type, status FROM user_objects WHERE object_name = 'TRG_INCIDENT_COMPOUND';

SELECT trigger_name, table_name, triggering_event, status FROM user_triggers ORDER BY trigger_name;

SPOOL OFF