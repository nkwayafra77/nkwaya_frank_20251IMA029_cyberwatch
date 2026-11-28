-- ============================================================
-- Name        : Nkwaya Frank
-- Student ID  : 20251IMA029
-- Group       : I
-- Project     : CyberWatch (Cyber Incident Classification, Risk Prioritization and Response Tracking)
-- Course      : INSY 8311 Database Development with PL/SQL
-- ============================================================
-- Script  : 01_create_pdb.sql
-- Purpose : Task 1 - create, open and save the state of the pluggable database
-- Run as  : SYS (SYSDBA), connected to CDB$ROOT
-- Note    : the PDB admin user below is only the temporary user Oracle requires;
--           the real admin user (frank_admin) is created in 02_create_user.sql.

CONNECT / AS SYSDBA
SHOW con_name

CREATE PLUGGABLE DATABASE i_20251ima029_frank_cyber_db
  ADMIN USER pdb_boot IDENTIFIED BY Boot_2026
  FILE_NAME_CONVERT = ('C:\ORACLE\ORADATA\ORCL\PDBSEED\',
                       'C:\ORACLE\ORADATA\ORCL\I_20251IMA029_FRANK_CYBER_DB\');

ALTER PLUGGABLE DATABASE i_20251ima029_frank_cyber_db OPEN;

-- Save the OPEN state so the PDB opens automatically after a restart
ALTER PLUGGABLE DATABASE i_20251ima029_frank_cyber_db SAVE STATE;

SELECT name, open_mode FROM v$pdbs;
SELECT con_name, state FROM dba_pdb_saved_states;
