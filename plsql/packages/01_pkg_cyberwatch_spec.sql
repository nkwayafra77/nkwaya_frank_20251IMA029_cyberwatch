-- ============================================================
-- Name       : Nkwaya Frank
-- Student ID : 20251IMA029
-- Group      : I
-- Project    : CyberWatch (cyber incident classification, risk prioritization and response tracking)
-- Script     : 01_pkg_cyberwatch_spec.sql
-- Purpose    : Phase V package specification - the public part of pkg_cyberwatch
-- Run as     : frank_admin, already connected to the PDB
-- Run order  : this script first, then 02_pkg_cyberwatch_body.sql
-- ============================================================
SET SQLBLANKLINES ON
SET DEFINE OFF
SET LINESIZE 150 PAGESIZE 50
SET SERVEROUTPUT ON
SPOOL C:\capstone\plsql\packages\01_pkg_cyberwatch_spec_output.txt
SELECT 'USER: ' || USER || ' | PDB: ' || SYS_CONTEXT('USERENV','CON_NAME') || ' | TIME: ' || TO_CHAR(SYSDATE,'YYYY-MM-DD HH24:MI:SS') AS evidence FROM dual;

CREATE OR REPLACE PACKAGE pkg_cyberwatch AS
  -- recalculates the risk score and level of every incident, in bulk
  -- p_rows_done returns how many incidents were saved; the caller commits or rolls back
  PROCEDURE recalc_all_priorities (
    p_rows_done OUT NUMBER
  );

  -- counts the incidents of one priority level in INCIDENT_PRIORITY
  FUNCTION count_by_level (
    p_level IN incident_priority.priority_level%TYPE
  ) RETURN NUMBER;
END pkg_cyberwatch;
/
SHOW ERRORS

PROMPT === The spec exists and is valid (the body comes in the next script)
SELECT object_name, object_type, status FROM user_objects WHERE object_name = 'PKG_CYBERWATCH' ORDER BY object_type;
SPOOL OFF