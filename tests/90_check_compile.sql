-- ============================================================
-- Name       : Nkwaya Frank
-- Student ID : 20251IMA029
-- Group      : I
-- Project    : CyberWatch (cyber incident classification, risk prioritization and response tracking)
-- Script     : 90_check_compile.sql
-- Purpose    : Phase V proof that every function, procedure and package compiled without errors
-- Expected   : 14 objects (8 functions, 4 procedures, 1 package, 1 package body; 4 of the functions are Phase IV loading helpers), all VALID, USER_ERRORS has no rows
-- Run as     : frank_admin, already connected to the PDB
-- ============================================================
SET SQLBLANKLINES ON
SET DEFINE OFF
SET LINESIZE 150 PAGESIZE 60
COLUMN object_name FORMAT A30
COLUMN object_type FORMAT A15
COLUMN name FORMAT A30
COLUMN type FORMAT A15
COLUMN text FORMAT A60
SPOOL C:\capstone\tests\90_check_compile_output.txt
SELECT 'USER: ' || USER || ' | PDB: ' || SYS_CONTEXT('USERENV','CON_NAME') || ' | TIME: ' || TO_CHAR(SYSDATE,'YYYY-MM-DD HH24:MI:SS') AS evidence FROM dual;

PROMPT === All my functions, procedures, package and package body
SELECT object_type, object_name, status
  FROM user_objects
 WHERE object_type IN ('FUNCTION', 'PROCEDURE', 'PACKAGE', 'PACKAGE BODY')
 ORDER BY object_type, object_name;

PROMPT === Summary: number of objects per status
SELECT status, COUNT(*) AS objects
  FROM user_objects
 WHERE object_type IN ('FUNCTION', 'PROCEDURE', 'PACKAGE', 'PACKAGE BODY')
 GROUP BY status;

PROMPT === Compile errors (USER_ERRORS): no rows selected is the expected answer
SELECT name, type, line, position, text
  FROM user_errors
 ORDER BY name, type, sequence;
SPOOL OFF
