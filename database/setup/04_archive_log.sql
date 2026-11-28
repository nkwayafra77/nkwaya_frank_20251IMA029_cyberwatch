-- ============================================================
-- Name        : Nkwaya Frank
-- Student ID  : 20251IMA029
-- Group       : I
-- Project     : CyberWatch (Cyber Incident Classification, Risk Prioritization and Response Tracking)
-- Course      : INSY 8311 Database Development with PL/SQL
-- ============================================================
-- Script  : 04_archive_log.sql
-- Purpose : Task 4 - check and enable archive logging
-- Run as  : SYS (SYSDBA), connected to CDB$ROOT
--
-- WHY ARCHIVE LOGGING CANNOT BE ENABLED FOR A SINGLE PDB:
-- All pluggable databases in a container share one set of online redo logs and
-- one control file, which belong to the container database (CDB). Archiving
-- copies those shared redo logs, so ARCHIVELOG is a setting of the whole CDB,
-- not of one PDB. Changing it needs SYSDBA access and a restart of the CDB,
-- which would also restart every other PDB. (Per-PDB backup and recovery
-- is done inside the CDB's archive mode, not by switching it per PDB.)

-- 1. Show the current mode (before)
SELECT name, log_mode FROM v$database;
ARCHIVE LOG LIST

-- 2. LOCAL INSTALLATION ONLY: do NOT run this on the shared lab server.
--    Folder C:\oracle\archivelogs must exist before this step.
ALTER SYSTEM SET log_archive_dest_1='LOCATION=C:\oracle\archivelogs' SCOPE=BOTH;
SHUTDOWN IMMEDIATE
STARTUP MOUNT
ALTER DATABASE ARCHIVELOG;
ALTER DATABASE OPEN;

-- 3. Show the mode again (after)
SELECT name, log_mode FROM v$database;
ARCHIVE LOG LIST
SELECT name, open_mode FROM v$pdbs;
SELECT con_name, state FROM dba_pdb_saved_states;
