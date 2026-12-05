-- ============================================================
-- Name       : Nkwaya Frank
-- Student ID : 20251IMA029
-- Group      : I
-- Project    : CyberWatch (INSY 8311, Phase VI)
-- Script     : 03_proc_write_audit.sql
-- Purpose    : Write one audit row in its own (autonomous) transaction
-- ============================================================
SET DEFINE OFF
SET SERVEROUTPUT ON
SET LINESIZE 150
SET PAGESIZE 50
SPOOL C:\capstone\plsql\triggers\03_proc_write_audit_output.txt

SELECT 'EVIDENCE: user=' || USER || ' pdb=' || SYS_CONTEXT('USERENV','CON_NAME') || ' time=' || TO_CHAR(SYSDATE,'DD-MON-YYYY HH24:MI:SS') AS evidence FROM dual;

CREATE OR REPLACE PROCEDURE proc_write_audit (
  p_table_name IN VARCHAR2,
  p_record_id  IN VARCHAR2,
  p_action     IN VARCHAR2,
  p_result     IN VARCHAR2,
  p_old_value  IN VARCHAR2 DEFAULT NULL,
  p_new_value  IN VARCHAR2 DEFAULT NULL
) IS
  PRAGMA AUTONOMOUS_TRANSACTION;
BEGIN
  INSERT INTO audit_log (audit_id, table_name, record_id, action, old_value, new_value, changed_by, changed_at, result)
  VALUES (seq_audit_log.NEXTVAL, UPPER(p_table_name), SUBSTR(p_record_id,1,100), p_action,
          SUBSTR(p_old_value,1,4000), SUBSTR(p_new_value,1,4000),
          SYS_CONTEXT('USERENV','SESSION_USER'), SYSTIMESTAMP, p_result);
  COMMIT;
END proc_write_audit;
/

SHOW ERRORS

-- Test: write one DENIED row, then ROLLBACK the main transaction. The row must stay.
EXEC proc_write_audit('TEST_TABLE','TEST1','INSERT','DENIED',NULL,'test row')
ROLLBACK;
SELECT audit_id, table_name, record_id, action, result, changed_by FROM audit_log WHERE table_name = 'TEST_TABLE';

-- Clean up the test row
DELETE FROM audit_log WHERE table_name = 'TEST_TABLE';
COMMIT;
SELECT COUNT(*) AS rows_left_after_cleanup FROM audit_log WHERE table_name = 'TEST_TABLE';

SELECT object_name, object_type, status FROM user_objects WHERE object_name = 'PROC_WRITE_AUDIT';

SPOOL OFF