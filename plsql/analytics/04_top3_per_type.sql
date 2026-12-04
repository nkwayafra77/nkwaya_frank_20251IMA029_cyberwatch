-- ============================================================
-- Name       : Nkwaya Frank
-- Student ID : 20251IMA029
-- Group      : I
-- Project    : CyberWatch (cyber incident classification, risk prioritization and response tracking)
-- Script     : 04_top3_per_type.sql
-- Purpose    : Phase V window function (ROW_NUMBER with PARTITION BY)
-- Business question : For each attack type, which 3 incidents are the most severe (highest weighted intensity, then highest impact score)?
-- Decision   : choose which incidents the analysts must study first for every attack type
-- Note       : one incident can have several attack types, so it can appear under more than one type
-- Run as     : frank_admin, already connected to the PDB
-- ============================================================
SET SQLBLANKLINES ON
SET DEFINE OFF
SET LINESIZE 150 PAGESIZE 100
COLUMN type_name FORMAT A30
COLUMN incident_name FORMAT A45
SPOOL C:\capstone\plsql\analytics\04_top3_per_type_output.txt
SELECT 'USER: ' || USER || ' | PDB: ' || SYS_CONTEXT('USERENV','CON_NAME') || ' | TIME: ' || TO_CHAR(SYSDATE,'YYYY-MM-DD HH24:MI:SS') AS evidence FROM dual;

PROMPT === Top 3 most severe incidents per attack type
SELECT type_name, rn, incident_id, SUBSTR(incident_name, 1, 45) AS incident_name, weighted_intensity, impact_score
  FROM (SELECT t.type_name,
               i.incident_id,
               i.incident_name,
               i.weighted_intensity,
               i.impact_score,
               ROW_NUMBER() OVER (PARTITION BY t.type_name
                                  ORDER BY i.weighted_intensity DESC NULLS LAST,
                                           i.impact_score DESC NULLS LAST,
                                           i.incident_id) AS rn
          FROM incident i
          JOIN incident_incident_type l ON l.incident_id = i.incident_id
          JOIN incident_type t ON t.type_id = l.type_id)
 WHERE rn <= 3
 ORDER BY type_name, rn;

PROMPT === Check: every attack type that has incidents appears, and no type shows more than 3 rows
SELECT a.types_with_incidents, b.types_in_result, b.max_rows_per_type
  FROM (SELECT COUNT(DISTINCT type_id) AS types_with_incidents
          FROM incident_incident_type) a,
       (SELECT COUNT(DISTINCT type_name) AS types_in_result, MAX(rn) AS max_rows_per_type
          FROM (SELECT t.type_name,
                       ROW_NUMBER() OVER (PARTITION BY t.type_name
                                          ORDER BY i.weighted_intensity DESC NULLS LAST,
                                                   i.impact_score DESC NULLS LAST,
                                                   i.incident_id) AS rn
                  FROM incident i
                  JOIN incident_incident_type l ON l.incident_id = i.incident_id
                  JOIN incident_type t ON t.type_id = l.type_id)
         WHERE rn <= 3) b;
SPOOL OFF