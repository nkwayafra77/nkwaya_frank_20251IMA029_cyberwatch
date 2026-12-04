-- ============================================================
-- Name       : Nkwaya Frank
-- Student ID : 20251IMA029
-- Group      : I
-- Project    : CyberWatch (cyber incident classification, risk prioritization and response tracking)
-- Script     : 02_fn_priority_level.sql
-- Purpose    : Phase V function (calculate) - turns a risk score into Low, Medium, High or Critical
-- Run as     : frank_admin, already connected to the PDB
-- ============================================================
SET SQLBLANKLINES ON
SET DEFINE OFF
SET LINESIZE 150 PAGESIZE 50
SET SERVEROUTPUT ON
SPOOL C:\capstone\plsql\functions\02_fn_priority_level_output.txt
SELECT 'USER: ' || USER || ' | PDB: ' || SYS_CONTEXT('USERENV','CON_NAME') || ' | TIME: ' || TO_CHAR(SYSDATE,'YYYY-MM-DD HH24:MI:SS') AS evidence FROM dual;

CREATE OR REPLACE FUNCTION fn_priority_level (
  p_score IN incident_priority.risk_score%TYPE
) RETURN incident_priority.priority_level%TYPE
IS
  -- level limits: change them here only (design answer 3)
  c_min_score     CONSTANT NUMBER := 0;
  c_max_score     CONSTANT NUMBER := 100;
  c_medium_from   CONSTANT NUMBER := 25;
  c_high_from     CONSTANT NUMBER := 50;
  c_critical_from CONSTANT NUMBER := 75;

  e_missing_input EXCEPTION;
  PRAGMA EXCEPTION_INIT(e_missing_input, -20007);
  e_out_of_range EXCEPTION;
  PRAGMA EXCEPTION_INIT(e_out_of_range, -20008);
BEGIN
  IF p_score IS NULL THEN
    RAISE_APPLICATION_ERROR(-20007, 'Score is missing');
  END IF;
  IF p_score < c_min_score OR p_score > c_max_score THEN
    RAISE_APPLICATION_ERROR(-20008, 'Score out of range 0 to 100: ' || p_score);
  END IF;

  RETURN CASE
           WHEN p_score >= c_critical_from THEN 'Critical'
           WHEN p_score >= c_high_from     THEN 'High'
           WHEN p_score >= c_medium_from   THEN 'Medium'
           ELSE 'Low'
         END;
EXCEPTION
  WHEN e_missing_input THEN
    RAISE;
  WHEN e_out_of_range THEN
    RAISE;
  WHEN OTHERS THEN
    RAISE_APPLICATION_ERROR(-20009, 'fn_priority_level failed: ' || SQLERRM);
END fn_priority_level;
/
SHOW ERRORS

PROMPT === Tests: normal values, boundary values and invalid values
DECLARE
  PROCEDURE t (p_score IN NUMBER) IS
  BEGIN
    DBMS_OUTPUT.PUT_LINE('score ' || NVL(TO_CHAR(p_score), 'NULL') || ' -> ' || fn_priority_level(p_score));
  EXCEPTION
    WHEN OTHERS THEN
      DBMS_OUTPUT.PUT_LINE('score ' || NVL(TO_CHAR(p_score), 'NULL') || ' -> ERROR ' || SQLERRM);
  END t;
BEGIN
  t(0);
  t(24.99);
  t(25);
  t(49.99);
  t(50);
  t(74.99);
  t(75);
  t(100);
  t(-1);
  t(101);
  t(NULL);
END;
/

PROMPT === How many incidents fall in each level (score from fn_risk_score)
SELECT fn_priority_level(fn_risk_score(incident_id)) AS priority_level, COUNT(*) AS incidents FROM incident GROUP BY fn_priority_level(fn_risk_score(incident_id)) ORDER BY incidents DESC;
SPOOL OFF