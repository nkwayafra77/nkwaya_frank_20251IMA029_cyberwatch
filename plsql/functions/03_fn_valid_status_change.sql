-- ============================================================
-- Name       : Nkwaya Frank
-- Student ID : 20251IMA029
-- Group      : I
-- Project    : CyberWatch (cyber incident classification, risk prioritization and response tracking)
-- Script     : 03_fn_valid_status_change.sql
-- Purpose    : Phase V function (validate) - checks that a status change follows the allowed order
-- Run as     : frank_admin, already connected to the PDB
-- ============================================================
SET SQLBLANKLINES ON
SET DEFINE OFF
SET LINESIZE 150 PAGESIZE 50
SET SERVEROUTPUT ON
SPOOL C:\capstone\plsql\functions\03_fn_valid_status_change_output.txt
SELECT 'USER: ' || USER || ' | PDB: ' || SYS_CONTEXT('USERENV','CON_NAME') || ' | TIME: ' || TO_CHAR(SYSDATE,'YYYY-MM-DD HH24:MI:SS') AS evidence FROM dual;

CREATE OR REPLACE FUNCTION fn_valid_status_change (
  p_old_status IN incident.status%TYPE,
  p_new_status IN incident.status%TYPE
) RETURN VARCHAR2
IS
  -- the status order lives only here (design answer 3)
  -- allowed: stay on the same status, or move one step forward
  v_old incident.status%TYPE;
  v_new incident.status%TYPE;
BEGIN
  IF p_old_status IS NULL OR p_new_status IS NULL THEN
    RAISE_APPLICATION_ERROR(-20007, 'Status value is missing');
  END IF;

  v_old := UPPER(TRIM(p_old_status));
  v_new := UPPER(TRIM(p_new_status));

  RETURN CASE
           WHEN v_old = 'OPEN'        AND v_new IN ('OPEN', 'ASSIGNED')        THEN 'Y'
           WHEN v_old = 'ASSIGNED'    AND v_new IN ('ASSIGNED', 'IN_PROGRESS') THEN 'Y'
           WHEN v_old = 'IN_PROGRESS' AND v_new IN ('IN_PROGRESS', 'CLOSED')   THEN 'Y'
           WHEN v_old = 'CLOSED'      AND v_new IN ('CLOSED', 'ARCHIVED')      THEN 'Y'
           WHEN v_old = 'ARCHIVED'    AND v_new = 'ARCHIVED'                   THEN 'Y'
           ELSE 'N'
         END;
EXCEPTION
  WHEN OTHERS THEN
    IF SQLCODE = -20007 THEN
      RAISE;
    END IF;
    RAISE_APPLICATION_ERROR(-20009, 'fn_valid_status_change failed: ' || SQLERRM);
END fn_valid_status_change;
/
SHOW ERRORS

PROMPT === Tests: allowed moves, refused moves, edge cases and invalid input
DECLARE
  PROCEDURE t (p_old IN VARCHAR2, p_new IN VARCHAR2) IS
  BEGIN
    DBMS_OUTPUT.PUT_LINE(RPAD(NVL(p_old, 'NULL') || ' -> ' || NVL(p_new, 'NULL'), 32) || fn_valid_status_change(p_old, p_new));
  EXCEPTION
    WHEN OTHERS THEN
      DBMS_OUTPUT.PUT_LINE(RPAD(NVL(p_old, 'NULL') || ' -> ' || NVL(p_new, 'NULL'), 32) || 'ERROR ' || SQLERRM);
  END t;
BEGIN
  t('OPEN', 'ASSIGNED');
  t('ASSIGNED', 'IN_PROGRESS');
  t('IN_PROGRESS', 'CLOSED');
  t('CLOSED', 'ARCHIVED');
  t('IN_PROGRESS', 'IN_PROGRESS');
  t('open', 'assigned');
  t('OPEN', 'CLOSED');
  t('OPEN', 'ARCHIVED');
  t('CLOSED', 'OPEN');
  t('ARCHIVED', 'OPEN');
  t('ASSIGNED', 'OPEN');
  t('OPEN', 'DELETED');
  t(NULL, 'OPEN');
  t('OPEN', NULL);
END;
/

PROMPT === The function also works inside a SQL statement
SELECT fn_valid_status_change('OPEN', 'ASSIGNED') AS open_to_assigned, fn_valid_status_change('OPEN', 'CLOSED') AS open_to_closed FROM dual;
SPOOL OFF