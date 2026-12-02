-- File: 01_test_queries.sql
-- Student: Nkwaya Frank | ID: 20251IMA029 | Group: I
-- Project: CyberWatch (cyber incident classification and response tracking)
-- Purpose: Phase IV test queries on the loaded data
SET LINESIZE 150 PAGESIZE 50
SPOOL C:\capstone\queries\01_test_queries_output.txt
SELECT 'USER: ' || USER || ' | PDB: ' || SYS_CONTEXT('USERENV','CON_NAME') || ' | TIME: ' || TO_CHAR(SYSDATE,'YYYY-MM-DD HH24:MI:SS') AS evidence FROM dual;
-- Query 1: how many incidents are in each status
SELECT status, COUNT(*) AS incidents FROM incident GROUP BY status ORDER BY incidents DESC;
-- Query 2: number of incidents per start year, newest first
SELECT EXTRACT(YEAR FROM start_date) AS yr, COUNT(*) AS incidents FROM incident WHERE start_date IS NOT NULL GROUP BY EXTRACT(YEAR FROM start_date) ORDER BY yr DESC;
-- Query 3: the 5 countries with the most victims
SELECT * FROM (SELECT c.country_name, COUNT(*) AS victims FROM incident_receiver r JOIN country c ON c.country_id = r.country_id GROUP BY c.country_name ORDER BY victims DESC) WHERE ROWNUM <= 5;
-- Query 4: the 5 most frequent attack types
SELECT * FROM (SELECT t.type_name, COUNT(*) AS incidents FROM incident_incident_type it JOIN incident_type t ON t.type_id = it.type_id GROUP BY t.type_name ORDER BY incidents DESC) WHERE ROWNUM <= 5;
-- Query 5: the report view returns one row per incident
SELECT COUNT(*) AS rows_in_view FROM vw_incident_report;
SPOOL OFF
