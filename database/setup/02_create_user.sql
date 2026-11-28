-- ============================================================
-- Name        : Nkwaya Frank
-- Student ID  : 20251IMA029
-- Group       : I
-- Project     : CyberWatch (Cyber Incident Classification, Risk Prioritization and Response Tracking)
-- Course      : INSY 8311 Database Development with PL/SQL
-- ============================================================
-- Script  : 02_create_user.sql
-- Purpose : Task 2 - create the PDB admin user and grant the DBA role
-- Run as  : SYS (SYSDBA)
-- Note    : password equals the first name only because the lab brief requires it;
--           never use weak passwords on a real system.

ALTER SESSION SET CONTAINER = i_20251ima029_frank_cyber_db;
SHOW con_name

CREATE USER frank_admin IDENTIFIED BY frank;
GRANT DBA TO frank_admin;

-- Connect as the new user to the PDB and confirm the connection
CONNECT frank_admin/frank@localhost:1521/i_20251ima029_frank_cyber_db
SHOW user
SHOW con_name
SELECT sysdate FROM dual;
