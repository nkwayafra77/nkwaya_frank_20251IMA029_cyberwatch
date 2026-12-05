-- ============================================================
-- Name       : Nkwaya Frank
-- Student ID : 20251IMA029
-- Group      : I
-- Project    : CyberWatch (INSY 8311, Phase VI)
-- Script     : 95_trace_two_transactions.sql
-- Purpose    : SQL Trace on two transactions (1 row and 500 rows) for TKPROF
-- ============================================================
SET DEFINE OFF
SET LINESIZE 200
SET PAGESIZE 50
COLUMN trace_file FORMAT A150
SPOOL C:\capstone\tests\95_trace_two_transactions_output.txt

SELECT 'EVIDENCE: user=' || USER || ' pdb=' || SYS_CONTEXT('USERENV','CON_NAME') || ' time=' || TO_CHAR(SYSDATE,'DD-MON-YYYY HH24:MI:SS') AS evidence FROM dual;

EXEC pkg_rule_control.set_test_date(DATE '2026-12-05')

-- Transaction 1: one row
ALTER SESSION SET TRACEFILE_IDENTIFIER = 'CYBER_TXN1';
ALTER SESSION SET SQL_TRACE = TRUE;
UPDATE incident SET status = status WHERE incident_id = 4025;
ROLLBACK;
ALTER SESSION SET SQL_TRACE = FALSE;
SELECT value AS trace_file FROM v$diag_info WHERE name = 'Default Trace File';

-- Transaction 2: 500 rows
ALTER SESSION SET TRACEFILE_IDENTIFIER = 'CYBER_TXN2';
ALTER SESSION SET SQL_TRACE = TRUE;
UPDATE incident SET status = status WHERE ROWNUM <= 500;
ROLLBACK;
ALTER SESSION SET SQL_TRACE = FALSE;
SELECT value AS trace_file FROM v$diag_info WHERE name = 'Default Trace File';

EXEC pkg_rule_control.clear_test_date

SELECT result, action, COUNT(*) AS attempts FROM audit_log WHERE table_name = 'INCIDENT' GROUP BY result, action ORDER BY result, action;

SPOOL OFF