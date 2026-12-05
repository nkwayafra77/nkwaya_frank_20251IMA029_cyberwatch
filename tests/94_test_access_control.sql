-- ============================================================
-- Name       : Nkwaya Frank
-- Student ID : 20251IMA029
-- Group      : I
-- Project    : CyberWatch (INSY 8311, Phase VI)
-- Script     : 94_test_access_control.sql
-- Purpose    : Run as frank_viewer: only the dashboard view can be read, everything else is blocked
-- ============================================================
SET DEFINE OFF
SET LINESIZE 150
SET PAGESIZE 50
SPOOL C:\capstone\tests\94_test_access_control_output.txt

SELECT 'EVIDENCE: user=' || USER || ' pdb=' || SYS_CONTEXT('USERENV','CON_NAME') || ' time=' || TO_CHAR(SYSDATE,'DD-MON-YYYY HH24:MI:SS') AS evidence FROM dual;

PROMPT 1. Reading the allowed view (expected: a number)
SELECT COUNT(*) AS rows_visible FROM frank_admin.vw_incident_dashboard;

PROMPT 2. Reading a table directly (expected: ORA-00942)
SELECT COUNT(*) FROM frank_admin.incident;

PROMPT 3. INSERT into a table (expected: ORA-00942)
INSERT INTO frank_admin.incident_assignment (assignment_id, incident_id, officer_id, assigned_by, assigned_date) VALUES (1, 4025, 16, 15, SYSDATE);

PROMPT 4. UPDATE the view (expected: ORA-01031)
UPDATE frank_admin.vw_incident_dashboard SET incident_id = incident_id;

PROMPT 5. Change the test date (expected: PLS-00201 or ORA-06550)
EXEC frank_admin.pkg_rule_control.set_test_date(DATE '2026-12-05')

PROMPT 6. Write to the audit log (expected: ORA-00942)
INSERT INTO frank_admin.audit_log (audit_id, table_name, record_id, action, changed_by, changed_at, result) VALUES (999, 'X', 'X', 'INSERT', 'X', SYSTIMESTAMP, 'DENIED');

SPOOL OFF