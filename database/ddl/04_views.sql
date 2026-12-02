-- ============================================================
-- Name        : Nkwaya Frank
-- Student ID  : 20251IMA029
-- Group       : I
-- Project     : CyberWatch (Cyber Incident Classification, Risk Prioritization and Response Tracking)
-- Course      : INSY 8311 Database Development with PL/SQL
-- ============================================================
-- Script  : 04_views.sql
-- Purpose : Task 6 - four views (reporting, summary with GROUP BY, WITH READ ONLY, WITH CHECK OPTION), queried and tested
-- Run as  : frank_admin connected to the PDB, after 07_load_tables.sql
-- Note    : the last two tests are SUPPOSED to fail: they prove that the protected views reject changes.

CONNECT frank_admin/<your_password>@localhost:1521/i_20251ima029_frank_cyber_db
SET SQLBLANKLINES ON
SET FEEDBACK ON
SET LINESIZE 170 PAGESIZE 100
SPOOL C:\capstone\dml\04_views_output.txt
COLUMN evidence FORMAT A110
COLUMN incident_name FORMAT A40
COLUMN country_name FORMAT A28
COLUMN attribution_type FORMAT A30
COLUMN attributing_company FORMAT A22
COLUMN impact_label FORMAT A12
SELECT 'USER: ' || USER || ' | PDB: ' || SYS_CONTEXT('USERENV','CON_NAME') || ' | TIME: ' || TO_CHAR(SYSDATE,'YYYY-MM-DD HH24:MI:SS') AS evidence FROM dual;

-- Reporting view: one readable row per incident, joining incident, impact level and attribution, with the number of victims.
CREATE OR REPLACE VIEW vw_incident_report AS
SELECT i.incident_id, i.incident_name, i.start_date, i.status, il.impact_label, i.weighted_intensity,
  (SELECT COUNT(*) FROM incident_receiver r WHERE r.incident_id = i.incident_id) AS victim_count,
  a.attribution_type, a.attributing_company
FROM incident i
JOIN impact_level il ON il.impact_score = i.impact_score
LEFT JOIN attribution a ON a.incident_id = i.incident_id;

-- Summary view (GROUP BY): incidents and victims per country and year, for trend reports.
CREATE OR REPLACE VIEW vw_incidents_by_country_year AS
SELECT c.country_name, TO_CHAR(i.start_date, 'YYYY') AS start_year,
  COUNT(DISTINCT i.incident_id) AS incidents, COUNT(*) AS victims
FROM incident_receiver r
JOIN incident i ON i.incident_id = r.incident_id
JOIN country c ON c.country_id = r.country_id
WHERE i.start_date IS NOT NULL
GROUP BY c.country_name, TO_CHAR(i.start_date, 'YYYY');

-- Protected view WITH READ ONLY: the data the Power BI dashboard reads. The dashboard can only look, never change data, and it does not expose the long description.
CREATE OR REPLACE VIEW vw_incident_dashboard AS
SELECT i.incident_id, i.incident_name, i.start_date, i.end_date, i.status, i.impact_score, il.impact_label,
  i.weighted_intensity, i.has_disruption, i.economic_impact_value, i.economic_impact_currency
FROM incident i
JOIN impact_level il ON il.impact_score = i.impact_score
WITH READ ONLY;

-- Protected view WITH CHECK OPTION: the analyst work queue (OPEN, ASSIGNED or IN_PROGRESS). An update through the view cannot move a row out of the queue by setting a closed status, so closing must go through the response procedure.
CREATE OR REPLACE VIEW vw_open_incidents AS
SELECT incident_id, incident_name, start_date, status, impact_score
FROM incident
WHERE status IN ('OPEN', 'ASSIGNED', 'IN_PROGRESS')
WITH CHECK OPTION CONSTRAINT ck_vw_open_incidents_status;

PROMPT === View 1: vw_incident_report (reporting, joins three tables)
SELECT COUNT(*) AS rows_in_view FROM vw_incident_report;
SELECT incident_id, SUBSTR(incident_name, 1, 38) AS incident_name, start_date, status, impact_label, victim_count FROM vw_incident_report
WHERE victim_count > 50 ORDER BY victim_count DESC FETCH FIRST 5 ROWS ONLY;

PROMPT === View 2: vw_incidents_by_country_year (summary with GROUP BY)
SELECT COUNT(*) AS rows_in_view FROM vw_incidents_by_country_year;
SELECT country_name, start_year, incidents, victims FROM vw_incidents_by_country_year ORDER BY incidents DESC, country_name FETCH FIRST 8 ROWS ONLY;

PROMPT === View 3: vw_incident_dashboard (WITH READ ONLY)
SELECT COUNT(*) AS rows_in_view FROM vw_incident_dashboard;
SELECT incident_id, SUBSTR(incident_name, 1, 38) AS incident_name, start_date, status, impact_label FROM vw_incident_dashboard ORDER BY start_date DESC FETCH FIRST 5 ROWS ONLY;

PROMPT === View 4: vw_open_incidents (WITH CHECK OPTION)
SELECT status, COUNT(*) AS incidents FROM vw_open_incidents GROUP BY status;

PROMPT === Test A (expected error): change data through the READ ONLY view
UPDATE vw_incident_dashboard SET status = 'CLOSED' WHERE incident_id = 4025;

PROMPT === Test B (expected error): move a row out of the queue through the CHECK OPTION view
UPDATE vw_open_incidents SET status = 'CLOSED' WHERE incident_id = 4025;

PROMPT === Test C (allowed): a change that keeps the row inside the queue, then undone
UPDATE vw_open_incidents SET status = 'ASSIGNED' WHERE incident_id = 4025;
SELECT incident_id, status FROM incident WHERE incident_id = 4025;
ROLLBACK;
SELECT incident_id, status FROM incident WHERE incident_id = 4025;

PROMPT === The four views are valid
SELECT object_name, status FROM user_objects WHERE object_type = 'VIEW' ORDER BY object_name;

SPOOL OFF
