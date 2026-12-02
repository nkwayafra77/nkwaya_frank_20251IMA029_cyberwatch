-- ============================================================
-- Name        : Nkwaya Frank
-- Student ID  : 20251IMA029
-- Group       : I
-- Project     : CyberWatch (Cyber Incident Classification, Risk Prioritization and Response Tracking)
-- Course      : INSY 8311 Database Development with PL/SQL
-- ============================================================
-- Script  : 10_validation.sql
-- Purpose : Task 10 - compare row counts, check for orphans, check constraints, run join / GROUP BY / subquery tests
-- Run as  : frank_admin connected to the PDB, after 07_load_tables.sql

CONNECT frank_admin/<your_password>@localhost:1521/i_20251ima029_frank_cyber_db
SET SQLBLANKLINES ON
SET FEEDBACK ON
SET LINESIZE 170 PAGESIZE 100
SPOOL C:\capstone\dml\10_validation_output.txt
COLUMN evidence FORMAT A110
COLUMN item FORMAT A32
COLUMN why_different FORMAT A70
COLUMN check_name FORMAT A60
COLUMN country_name FORMAT A32
COLUMN type_name FORMAT A30
COLUMN incident_name FORMAT A42

SELECT 'USER: ' || USER || ' | PDB: ' || SYS_CONTEXT('USERENV','CON_NAME') || ' | TIME: ' || TO_CHAR(SYSDATE,'YYYY-MM-DD HH24:MI:SS') AS evidence FROM dual;

PROMPT === A. Row counts: staging versus the real tables
SELECT 'Incidents' AS item, (SELECT COUNT(*) FROM stg_eurepoc) AS staging_rows, (SELECT COUNT(*) FROM incident) AS loaded_rows,
  (SELECT COUNT(*) FROM stg_eurepoc) - (SELECT COUNT(*) FROM incident) AS difference, 'Same: one row per incident' AS why_different FROM dual
UNION ALL SELECT 'Victims', (SELECT COUNT(*) FROM stg_receiver), (SELECT COUNT(*) FROM incident_receiver),
  (SELECT COUNT(*) FROM stg_receiver) - (SELECT COUNT(*) FROM incident_receiver), 'Same: one row per victim in each list' FROM dual
UNION ALL SELECT 'Attributions', (SELECT COUNT(*) FROM stg_eurepoc), (SELECT COUNT(*) FROM attribution),
  (SELECT COUNT(*) FROM stg_eurepoc) - (SELECT COUNT(*) FROM attribution), 'Same: one attribution per incident' FROM dual
UNION ALL SELECT 'Initiators in attributions', (SELECT COUNT(*) FROM stg_initiator), (SELECT COUNT(*) FROM attribution_initiator),
  (SELECT COUNT(*) FROM stg_initiator) - (SELECT COUNT(*) FROM attribution_initiator), 'Same: one row per initiator in each list' FROM dual
UNION ALL SELECT 'Government responses', (SELECT COUNT(*) FROM stg_gov), (SELECT COUNT(*) FROM government_response),
  (SELECT COUNT(*) FROM stg_gov) - (SELECT COUNT(*) FROM government_response), 'Same: placeholder responses were skipped when splitting' FROM dual
UNION ALL SELECT 'Attack type links', (SELECT COUNT(*) FROM stg_type WHERE tok IS NOT NULL), (SELECT COUNT(*) FROM incident_incident_type),
  (SELECT COUNT(*) FROM stg_type WHERE tok IS NOT NULL) - (SELECT COUNT(*) FROM incident_incident_type), 'Repeated type inside one incident loaded once' FROM dual
UNION ALL SELECT 'MITRE links', (SELECT COUNT(*) FROM stg_mitre), (SELECT COUNT(*) FROM incident_mitre),
  (SELECT COUNT(*) FROM stg_mitre) - (SELECT COUNT(*) FROM incident_mitre), 'Repeated technique inside one incident loaded once' FROM dual
UNION ALL SELECT 'Web sources', (SELECT COUNT(*) FROM stg_source), (SELECT COUNT(*) FROM incident_source),
  (SELECT COUNT(*) FROM stg_source) - (SELECT COUNT(*) FROM incident_source), 'Repeated address inside one incident loaded once' FROM dual;

PROMPT === B. Orphan check: every child row must have its parent (all results must be 0)
SELECT 'victims without an incident' AS check_name, COUNT(*) AS bad_rows FROM incident_receiver r WHERE NOT EXISTS (SELECT 1 FROM incident i WHERE i.incident_id = r.incident_id)
UNION ALL SELECT 'sources without an incident', COUNT(*) FROM incident_source s WHERE NOT EXISTS (SELECT 1 FROM incident i WHERE i.incident_id = s.incident_id)
UNION ALL SELECT 'attack type links without an incident', COUNT(*) FROM incident_incident_type t WHERE NOT EXISTS (SELECT 1 FROM incident i WHERE i.incident_id = t.incident_id)
UNION ALL SELECT 'MITRE links without an incident', COUNT(*) FROM incident_mitre m WHERE NOT EXISTS (SELECT 1 FROM incident i WHERE i.incident_id = m.incident_id)
UNION ALL SELECT 'attributions without an incident', COUNT(*) FROM attribution a WHERE NOT EXISTS (SELECT 1 FROM incident i WHERE i.incident_id = a.incident_id)
UNION ALL SELECT 'attribution initiators without an attribution', COUNT(*) FROM attribution_initiator x WHERE NOT EXISTS (SELECT 1 FROM attribution a WHERE a.attribution_id = x.attribution_id)
UNION ALL SELECT 'responses without an incident', COUNT(*) FROM government_response g WHERE NOT EXISTS (SELECT 1 FROM incident i WHERE i.incident_id = g.incident_id)
UNION ALL SELECT 'incidents without any victim', COUNT(*) FROM incident i WHERE NOT EXISTS (SELECT 1 FROM incident_receiver r WHERE r.incident_id = i.incident_id)
UNION ALL SELECT 'incidents without an attribution', COUNT(*) FROM incident i WHERE NOT EXISTS (SELECT 1 FROM attribution a WHERE a.incident_id = i.incident_id);

PROMPT === C. Information only: victims whose country or sector is unknown (NULL by design)
SELECT (SELECT COUNT(*) FROM incident_receiver WHERE country_id IS NULL) AS victims_no_country,
  (SELECT COUNT(*) FROM incident_receiver WHERE sector_id IS NULL) AS victims_no_sector,
  (SELECT COUNT(*) FROM attribution WHERE attributing_country_id IS NULL) AS attributions_no_country FROM dual;

PROMPT === D. Constraint status (all must be ENABLED and VALIDATED)
SELECT constraint_type, status, validated, COUNT(*) AS how_many FROM user_constraints GROUP BY constraint_type, status, validated ORDER BY constraint_type;
SELECT COUNT(*) AS not_enabled_or_not_validated FROM user_constraints WHERE status <> 'ENABLED' OR validated <> 'VALIDATED';

PROMPT === E1. JOIN: the 10 countries with the most victims
SELECT c.country_name, COUNT(*) AS victims FROM incident_receiver r JOIN country c ON c.country_id = r.country_id
GROUP BY c.country_name ORDER BY victims DESC FETCH FIRST 10 ROWS ONLY;

PROMPT === E2. GROUP BY: incidents per attack type
SELECT it.type_name, COUNT(*) AS incidents FROM incident_incident_type l JOIN incident_type it ON it.type_id = l.type_id
GROUP BY it.type_name ORDER BY incidents DESC;

PROMPT === E3. GROUP BY: incidents per start year (last 8 years in the data)
SELECT * FROM (SELECT TO_CHAR(start_date, 'YYYY') AS start_year, COUNT(*) AS incidents FROM incident WHERE start_date IS NOT NULL
  GROUP BY TO_CHAR(start_date, 'YYYY') ORDER BY start_year DESC) WHERE ROWNUM <= 8;

PROMPT === E4. SUBQUERY: incidents with more victims than the average incident
SELECT i.incident_id, SUBSTR(i.incident_name, 1, 40) AS incident_name, v.victims FROM incident i
JOIN (SELECT incident_id, COUNT(*) AS victims FROM incident_receiver GROUP BY incident_id) v ON v.incident_id = i.incident_id
WHERE v.victims > (SELECT AVG(victims) FROM (SELECT COUNT(*) AS victims FROM incident_receiver GROUP BY incident_id))
ORDER BY v.victims DESC FETCH FIRST 10 ROWS ONLY;

SPOOL OFF
