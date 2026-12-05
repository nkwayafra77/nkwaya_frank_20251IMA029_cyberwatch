-- ============================================================
-- Name       : Nkwaya Frank
-- Student ID : 20251IMA029
-- Group      : I
-- Project    : CyberWatch (INSY 8311, Phase VI)
-- Script     : 10_audit_log_queries.sql
-- Purpose    : Audit log queries (read only)
-- ============================================================
SET DEFINE OFF
SET LINESIZE 160
SET PAGESIZE 60
COLUMN table_name FORMAT A22
COLUMN changed_by FORMAT A14
COLUMN record_id FORMAT A12
COLUMN new_value FORMAT A45
SPOOL C:\capstone\queries\10_audit_log_queries_output.txt

SELECT 'EVIDENCE: user=' || USER || ' pdb=' || SYS_CONTEXT('USERENV','CON_NAME') || ' time=' || TO_CHAR(SYSDATE,'DD-MON-YYYY HH24:MI:SS') AS evidence FROM dual;

PROMPT Q1. Attempts by result (ALLOWED or DENIED)
SELECT result, COUNT(*) AS attempts FROM audit_log GROUP BY result ORDER BY result;

PROMPT Q2. Attempts by table, operation and result
SELECT table_name, action, result, COUNT(*) AS attempts
  FROM audit_log GROUP BY table_name, action, result ORDER BY table_name, action, result;

PROMPT Q3. DENIED attempts per user per day
SELECT changed_by, TRUNC(changed_at) AS day, COUNT(*) AS denied_attempts
  FROM audit_log WHERE result = 'DENIED'
 GROUP BY changed_by, TRUNC(changed_at) ORDER BY day, changed_by;

PROMPT Q4. The 10 most recent DENIED attempts
SELECT audit_id, table_name, action, changed_by, TO_CHAR(changed_at,'DD-MON-YYYY HH24:MI:SS') AS changed_at, new_value
  FROM audit_log WHERE result = 'DENIED'
 ORDER BY audit_id DESC FETCH FIRST 10 ROWS ONLY;

SPOOL OFF