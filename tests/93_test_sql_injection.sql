-- ============================================================
-- Name       : Nkwaya Frank
-- Student ID : 20251IMA029
-- Group      : I
-- Project    : CyberWatch (INSY 8311, Phase VI)
-- Script     : 93_test_sql_injection.sql
-- Purpose    : Show an SQL injection that works on string concatenation and fails on bind variables
-- ============================================================
SET DEFINE OFF
SET SERVEROUTPUT ON SIZE UNLIMITED
SET LINESIZE 150
SET PAGESIZE 50
SPOOL C:\capstone\tests\93_test_sql_injection_output.txt

SELECT 'EVIDENCE: user=' || USER || ' pdb=' || SYS_CONTEXT('USERENV','CON_NAME') || ' time=' || TO_CHAR(SYSDATE,'DD-MON-YYYY HH24:MI:SS') AS evidence FROM dual;

-- BAD way (demo only): the text is glued into the SQL
CREATE OR REPLACE PROCEDURE proc_search_unsafe (p_name IN VARCHAR2, p_count OUT NUMBER) IS
BEGIN
  EXECUTE IMMEDIATE 'SELECT COUNT(*) FROM incident WHERE incident_name = ''' || p_name || ''''
    INTO p_count;
END proc_search_unsafe;
/

-- GOOD way: the text is passed as a bind variable
CREATE OR REPLACE PROCEDURE proc_search_incident (p_name IN VARCHAR2, p_count OUT NUMBER) IS
BEGIN
  EXECUTE IMMEDIATE 'SELECT COUNT(*) FROM incident WHERE incident_name = :1'
    INTO p_count USING p_name;
END proc_search_incident;
/

SHOW ERRORS

DECLARE
  v_real   incident.incident_name%TYPE;
  v_attack VARCHAR2(100) := 'x'' OR ''1''=''1';
  v_count  NUMBER;
BEGIN
  SELECT incident_name INTO v_real FROM incident WHERE incident_id = 4025;
  DBMS_OUTPUT.PUT_LINE('Attack text: ' || v_attack);

  proc_search_unsafe(v_real, v_count);
  DBMS_OUTPUT.PUT_LINE('1. UNSAFE, normal name : ' || v_count || ' row(s) (1 or more is normal)');
  proc_search_unsafe(v_attack, v_count);
  DBMS_OUTPUT.PUT_LINE('2. UNSAFE, attack text : ' || v_count || ' row(s) -> INJECTION WORKED (all incidents)');

  proc_search_incident(v_real, v_count);
  DBMS_OUTPUT.PUT_LINE('3. SAFE,   normal name : ' || v_count || ' row(s) (same as line 1)');
  proc_search_incident(v_attack, v_count);
  DBMS_OUTPUT.PUT_LINE('4. SAFE,   attack text : ' || v_count || ' row(s) -> INJECTION FAILED');
END;
/

-- Remove the bad procedure, keep the safe one
DROP PROCEDURE proc_search_unsafe;

SELECT object_name, object_type, status FROM user_objects
 WHERE object_name IN ('PROC_SEARCH_UNSAFE','PROC_SEARCH_INCIDENT') ORDER BY object_name;

SPOOL OFF