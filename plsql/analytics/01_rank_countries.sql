-- ============================================================
-- Name       : Nkwaya Frank
-- Student ID : 20251IMA029
-- Group      : I
-- Project    : CyberWatch (cyber incident classification, risk prioritization and response tracking)
-- Script     : 01_rank_countries.sql
-- Purpose    : Phase V window function (RANK, RATIO_TO_REPORT)
-- Business question : Which countries receive the most attacks, and what share of all victims does each one carry?
-- Decision   : where to focus monitoring, early warnings and partner support
-- Run as     : frank_admin, already connected to the PDB
-- ============================================================
SET SQLBLANKLINES ON
SET DEFINE OFF
SET LINESIZE 150 PAGESIZE 50
COLUMN country_name FORMAT A30
SPOOL C:\capstone\plsql\analytics\01_rank_countries_output.txt
SELECT 'USER: ' || USER || ' | PDB: ' || SYS_CONTEXT('USERENV','CON_NAME') || ' | TIME: ' || TO_CHAR(SYSDATE,'YYYY-MM-DD HH24:MI:SS') AS evidence FROM dual;

PROMPT === Top 10 countries by number of victims (ties share the same rank)
SELECT rank_no, country_name, victims, share_pct
  FROM (SELECT country_name,
               victims,
               RANK() OVER (ORDER BY victims DESC) AS rank_no,
               ROUND(RATIO_TO_REPORT(victims) OVER () * 100, 1) AS share_pct
          FROM (SELECT c.country_name, COUNT(*) AS victims
                  FROM incident_receiver r
                  JOIN country c ON c.country_id = r.country_id
                 GROUP BY c.country_name))
 WHERE rank_no <= 10
 ORDER BY rank_no, country_name;

PROMPT === Check: the shares of all countries add up to 100 (before rounding)
SELECT ROUND(SUM(part) * 100, 0) AS total_share
  FROM (SELECT RATIO_TO_REPORT(COUNT(*)) OVER () AS part
          FROM incident_receiver r
          JOIN country c ON c.country_id = r.country_id
         GROUP BY c.country_name);
SPOOL OFF