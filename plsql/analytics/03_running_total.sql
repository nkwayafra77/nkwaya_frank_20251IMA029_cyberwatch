-- ============================================================
-- Name       : Nkwaya Frank
-- Student ID : 20251IMA029
-- Group      : I
-- Project    : CyberWatch (cyber incident classification, risk prioritization and response tracking)
-- Script     : 03_running_total.sql
-- Purpose    : Phase V window function (SUM OVER with running total)
-- Business question : How many incidents have we collected in total up to each year, and what percent of all incidents is that?
-- Decision   : see how fast the case history grows and when the archive reached half of its size
-- Run as     : frank_admin, already connected to the PDB
-- ============================================================
SET SQLBLANKLINES ON
SET DEFINE OFF
SET LINESIZE 150 PAGESIZE 60
SPOOL C:\capstone\plsql\analytics\03_running_total_output.txt
SELECT 'USER: ' || USER || ' | PDB: ' || SYS_CONTEXT('USERENV','CON_NAME') || ' | TIME: ' || TO_CHAR(SYSDATE,'YYYY-MM-DD HH24:MI:SS') AS evidence FROM dual;

PROMPT === Incidents per start year with a running total
SELECT start_year,
       incidents,
       SUM(incidents) OVER (ORDER BY start_year ROWS BETWEEN UNBOUNDED PRECEDING AND CURRENT ROW) AS running_total,
       ROUND(SUM(incidents) OVER (ORDER BY start_year ROWS BETWEEN UNBOUNDED PRECEDING AND CURRENT ROW)
             / SUM(incidents) OVER () * 100, 1) AS cumulative_pct
  FROM (SELECT EXTRACT(YEAR FROM start_date) AS start_year,
               COUNT(*) AS incidents
          FROM incident
         WHERE start_date IS NOT NULL
         GROUP BY EXTRACT(YEAR FROM start_date))
 ORDER BY start_year;

PROMPT === Check: the last running total equals all incidents that have a start date
SELECT e.expected_total, r.last_running_total
  FROM (SELECT COUNT(*) AS expected_total
          FROM incident
         WHERE start_date IS NOT NULL) e,
       (SELECT MAX(running_total) AS last_running_total
          FROM (SELECT SUM(incidents) OVER (ORDER BY start_year ROWS BETWEEN UNBOUNDED PRECEDING AND CURRENT ROW) AS running_total
                  FROM (SELECT EXTRACT(YEAR FROM start_date) AS start_year,
                               COUNT(*) AS incidents
                          FROM incident
                         WHERE start_date IS NOT NULL
                         GROUP BY EXTRACT(YEAR FROM start_date)))) r;
SPOOL OFF