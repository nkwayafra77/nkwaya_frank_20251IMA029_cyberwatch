-- ============================================================
-- Name       : Nkwaya Frank
-- Student ID : 20251IMA029
-- Group      : I
-- Project    : CyberWatch (cyber incident classification, risk prioritization and response tracking)
-- Script     : 02_incidents_vs_previous_year.sql
-- Purpose    : Phase V window function (LAG)
-- Business question : How many incidents start each year, and is each year higher or lower than the year before?
-- Decision   : see whether the threat is growing or falling, and plan analyst staff and budget
-- Run as     : frank_admin, already connected to the PDB
-- ============================================================
SET SQLBLANKLINES ON
SET DEFINE OFF
SET LINESIZE 150 PAGESIZE 60
SPOOL C:\capstone\plsql\analytics\02_incidents_vs_previous_year_output.txt
SELECT 'USER: ' || USER || ' | PDB: ' || SYS_CONTEXT('USERENV','CON_NAME') || ' | TIME: ' || TO_CHAR(SYSDATE,'YYYY-MM-DD HH24:MI:SS') AS evidence FROM dual;

PROMPT === Incidents per start year, compared with the previous year
SELECT start_year,
       incidents,
       LAG(incidents, 1) OVER (ORDER BY start_year) AS previous_year,
       incidents - LAG(incidents, 1) OVER (ORDER BY start_year) AS diff_count,
       ROUND((incidents - LAG(incidents, 1) OVER (ORDER BY start_year))
             / NULLIF(LAG(incidents, 1) OVER (ORDER BY start_year), 0) * 100, 1) AS diff_pct
  FROM (SELECT EXTRACT(YEAR FROM start_date) AS start_year,
               COUNT(*) AS incidents
          FROM incident
         WHERE start_date IS NOT NULL
         GROUP BY EXTRACT(YEAR FROM start_date))
 ORDER BY start_year;

PROMPT === Check: the yearly counts add up to all incidents that have a start date
SELECT e.expected_total, y.sum_of_years
  FROM (SELECT COUNT(*) AS expected_total
          FROM incident
         WHERE start_date IS NOT NULL) e,
       (SELECT SUM(incidents) AS sum_of_years
          FROM (SELECT COUNT(*) AS incidents
                  FROM incident
                 WHERE start_date IS NOT NULL
                 GROUP BY EXTRACT(YEAR FROM start_date))) y;
SPOOL OFF