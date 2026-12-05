-- ============================================================
-- Name       : Nkwaya Frank
-- Student ID : 20251IMA029
-- Group      : I
-- Project    : CyberWatch (INSY 8311, Phase VI)
-- Script     : 96_make_tkprof.sql
-- Purpose    : Write a batch file that runs TKPROF on the two trace files
-- ============================================================
SET DEFINE OFF
SET ECHO OFF
SET HEADING OFF
SET FEEDBACK OFF
SET PAGESIZE 0
SET LINESIZE 600
SET TRIMSPOOL ON
SPOOL C:\capstone\trace\run_tkprof.bat

SELECT 'for %%f in ("' || value || '\*CYBER_TXN1.trc") do "C:\oracle\WINDOWS.X64_213000_db_home\bin\tkprof.exe" "%%f" C:\capstone\trace\tkprof_txn1_1row.txt sys=no sort=exeela'
  FROM v$diag_info WHERE name = 'Diag Trace';

SELECT 'for %%f in ("' || value || '\*CYBER_TXN2.trc") do "C:\oracle\WINDOWS.X64_213000_db_home\bin\tkprof.exe" "%%f" C:\capstone\trace\tkprof_txn2_500rows.txt sys=no sort=exeela'
  FROM v$diag_info WHERE name = 'Diag Trace';

SPOOL OFF
SET HEADING ON
SET FEEDBACK ON
SET PAGESIZE 50