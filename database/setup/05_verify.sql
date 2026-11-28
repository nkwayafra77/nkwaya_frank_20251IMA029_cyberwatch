-- ============================================================
-- Name        : Nkwaya Frank
-- Student ID  : 20251IMA029
-- Group       : I
-- Project     : CyberWatch (Cyber Incident Classification, Risk Prioritization and Response Tracking)
-- Course      : INSY 8311 Database Development with PL/SQL
-- ============================================================
-- Script  : 05_verify.sql
-- Purpose : Task 6 - verification queries (spool output saved for submission)
-- Run as  : frank_admin connected to the PDB

SPOOL C:\capstone\phase3_verify_output.txt
SET LINESIZE 150 PAGESIZE 50
COLUMN evidence FORMAT A100
COLUMN name FORMAT A32
COLUMN username FORMAT A15
COLUMN default_tablespace FORMAT A20
COLUMN temporary_tablespace FORMAT A20
COLUMN tablespace_name FORMAT A20

-- Who and where, with date and time
SELECT 'USER: '||USER||' | PDB: '||SYS_CONTEXT('USERENV','CON_NAME')||' | TIME: '||TO_CHAR(SYSDATE,'YYYY-MM-DD HH24:MI:SS') AS evidence FROM dual;

-- 1. The PDB exists and is open
SELECT name, open_mode FROM v$pdbs;

-- 2. The admin user's default and temporary tablespaces
SELECT username, default_tablespace, temporary_tablespace FROM dba_users WHERE username = 'FRANK_ADMIN';

-- 3. Each tablespace: size, autoextend, maximum size
SELECT tablespace_name, ROUND(bytes/1048576) AS size_mb, autoextensible, ROUND(maxbytes/1048576) AS max_mb
FROM dba_data_files WHERE tablespace_name LIKE 'CYBERWATCH%'
UNION ALL
SELECT tablespace_name, ROUND(bytes/1048576), autoextensible, ROUND(maxbytes/1048576)
FROM dba_temp_files WHERE tablespace_name LIKE 'CYBERWATCH%';

-- 4. Archive log mode
SELECT log_mode FROM v$database;
SPOOL OFF
