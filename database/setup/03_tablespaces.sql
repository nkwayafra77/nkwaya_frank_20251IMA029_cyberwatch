-- ============================================================
-- Name        : Nkwaya Frank
-- Student ID  : 20251IMA029
-- Group       : I
-- Project     : CyberWatch (Cyber Incident Classification, Risk Prioritization and Response Tracking)
-- Course      : INSY 8311 Database Development with PL/SQL
-- ============================================================
-- Script  : 03_tablespaces.sql
-- Purpose : Task 3 - data, index and temporary tablespaces and user defaults
-- Run as  : frank_admin (DBA) connected to the PDB

CREATE TABLESPACE cyberwatch_data
  DATAFILE 'C:\ORACLE\ORADATA\ORCL\I_20251IMA029_FRANK_CYBER_DB\cyberwatch_data01.dbf'
  SIZE 100M AUTOEXTEND ON NEXT 10M MAXSIZE 1G;

CREATE TABLESPACE cyberwatch_idx
  DATAFILE 'C:\ORACLE\ORADATA\ORCL\I_20251IMA029_FRANK_CYBER_DB\cyberwatch_idx01.dbf'
  SIZE 50M AUTOEXTEND ON NEXT 10M MAXSIZE 500M;

CREATE TEMPORARY TABLESPACE cyberwatch_temp
  TEMPFILE 'C:\ORACLE\ORADATA\ORCL\I_20251IMA029_FRANK_CYBER_DB\cyberwatch_temp01.dbf'
  SIZE 50M AUTOEXTEND ON NEXT 10M MAXSIZE 500M;

ALTER USER frank_admin
  DEFAULT TABLESPACE cyberwatch_data
  TEMPORARY TABLESPACE cyberwatch_temp
  QUOTA UNLIMITED ON cyberwatch_data
  QUOTA UNLIMITED ON cyberwatch_idx;
