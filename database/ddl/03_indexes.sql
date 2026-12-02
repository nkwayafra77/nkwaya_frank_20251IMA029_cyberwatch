-- ============================================================
-- Name        : Nkwaya Frank
-- Student ID  : 20251IMA029
-- Group       : I
-- Project     : CyberWatch (Cyber Incident Classification, Risk Prioritization and Response Tracking)
-- Course      : INSY 8311 Database Development with PL/SQL
-- ============================================================
-- Script  : 03_indexes.sql
-- Purpose : Task 5 - index every foreign key and the frequently searched columns, in the cyberwatch_idx tablespace,
--           and compare the execution plan of one query before and after an index
-- Run as  : frank_admin connected to the PDB, after 07_load_tables.sql
-- Note    : Foreign keys whose first column is already the first column of a primary key or unique index
--           (for example INCIDENT_RECEIVER.incident_id) are covered and need no extra index; the last query proves it.

CONNECT frank_admin/<your_password>@localhost:1521/i_20251ima029_frank_cyber_db
SET SQLBLANKLINES ON
SET FEEDBACK ON
SET LINESIZE 170 PAGESIZE 100
SPOOL C:\capstone\dml\03_indexes_output.txt
COLUMN evidence FORMAT A110
COLUMN index_name FORMAT A50
COLUMN table_name FORMAT A26
COLUMN column_name FORMAT A26
COLUMN tablespace_name FORMAT A18
SELECT 'USER: ' || USER || ' | PDB: ' || SYS_CONTEXT('USERENV','CON_NAME') || ' | TIME: ' || TO_CHAR(SYSDATE,'YYYY-MM-DD HH24:MI:SS') AS evidence FROM dual;

PROMPT === 1. Execution plan BEFORE the index on incident.start_date
EXEC DBMS_STATS.GATHER_SCHEMA_STATS(ownname => USER);
EXPLAIN PLAN SET STATEMENT_ID = 'before' FOR
SELECT incident_id, incident_name FROM incident WHERE start_date BETWEEN DATE '2024-12-01' AND DATE '2024-12-31';
SELECT * FROM TABLE(DBMS_XPLAN.DISPLAY(NULL, 'before', 'BASIC +COST'));

PROMPT === 2. Create the indexes (one line of justification above each)
-- FK: Foreign key: speeds joins to the parent table and stops Oracle scanning the whole table when a parent row is deleted.
CREATE INDEX idx_incident_impact_score ON INCIDENT (impact_score) TABLESPACE cyberwatch_idx;
-- FK: Foreign key: speeds joins to the parent table and stops Oracle scanning the whole table when a parent row is deleted.
CREATE INDEX idx_incident_incident_type_type_id ON INCIDENT_INCIDENT_TYPE (type_id) TABLESPACE cyberwatch_idx;
-- FK: Foreign key: speeds joins to the parent table and stops Oracle scanning the whole table when a parent row is deleted.
CREATE INDEX idx_incident_receiver_country_id ON INCIDENT_RECEIVER (country_id) TABLESPACE cyberwatch_idx;
-- FK: Foreign key: speeds joins to the parent table and stops Oracle scanning the whole table when a parent row is deleted.
CREATE INDEX idx_incident_receiver_sector_id ON INCIDENT_RECEIVER (sector_id) TABLESPACE cyberwatch_idx;
-- FK: Foreign key: speeds joins to the parent table and stops Oracle scanning the whole table when a parent row is deleted.
CREATE INDEX idx_incident_mitre_technique_id ON INCIDENT_MITRE (technique_id) TABLESPACE cyberwatch_idx;
-- FK: Foreign key: speeds joins to the parent table and stops Oracle scanning the whole table when a parent row is deleted.
CREATE INDEX idx_attribution_attributing_country_id ON ATTRIBUTION (attributing_country_id) TABLESPACE cyberwatch_idx;
-- FK: Foreign key: speeds joins to the parent table and stops Oracle scanning the whole table when a parent row is deleted.
CREATE INDEX idx_attribution_initiator_initiator_id ON ATTRIBUTION_INITIATOR (initiator_id) TABLESPACE cyberwatch_idx;
-- FK: Foreign key: speeds joins to the parent table and stops Oracle scanning the whole table when a parent row is deleted.
CREATE INDEX idx_attribution_initiator_country_id ON ATTRIBUTION_INITIATOR (country_id) TABLESPACE cyberwatch_idx;
-- FK: Foreign key: speeds joins to the parent table and stops Oracle scanning the whole table when a parent row is deleted.
CREATE INDEX idx_attribution_initiator_initiator_category_id ON ATTRIBUTION_INITIATOR (initiator_category_id) TABLESPACE cyberwatch_idx;
-- FK: Foreign key: speeds joins to the parent table and stops Oracle scanning the whole table when a parent row is deleted.
CREATE INDEX idx_government_response_incident_id ON GOVERNMENT_RESPONSE (incident_id) TABLESPACE cyberwatch_idx;
-- FK: Foreign key: speeds joins to the parent table and stops Oracle scanning the whole table when a parent row is deleted.
CREATE INDEX idx_government_response_responding_country_id ON GOVERNMENT_RESPONSE (responding_country_id) TABLESPACE cyberwatch_idx;
-- FK: Foreign key: speeds joins to the parent table and stops Oracle scanning the whole table when a parent row is deleted.
CREATE INDEX idx_incident_assignment_officer_id ON INCIDENT_ASSIGNMENT (officer_id) TABLESPACE cyberwatch_idx;
-- FK: Foreign key: speeds joins to the parent table and stops Oracle scanning the whole table when a parent row is deleted.
CREATE INDEX idx_incident_assignment_assigned_by ON INCIDENT_ASSIGNMENT (assigned_by) TABLESPACE cyberwatch_idx;
-- FK: Foreign key: speeds joins to the parent table and stops Oracle scanning the whole table when a parent row is deleted.
CREATE INDEX idx_response_log_incident_id ON RESPONSE_LOG (incident_id) TABLESPACE cyberwatch_idx;
-- FK: Foreign key: speeds joins to the parent table and stops Oracle scanning the whole table when a parent row is deleted.
CREATE INDEX idx_response_log_officer_id ON RESPONSE_LOG (officer_id) TABLESPACE cyberwatch_idx;
-- Search: Reports and dashboards filter incidents by period (WHERE start_date BETWEEN ...).
CREATE INDEX idx_incident_start_date ON INCIDENT (start_date) TABLESPACE cyberwatch_idx;
-- Composite: The analyst work queue filters by status and sorts by date; one index serves both columns.
CREATE INDEX idx_incident_status_start_date ON INCIDENT (status, start_date) TABLESPACE cyberwatch_idx;
-- Function-based: Case-insensitive search of attackers; the load matched names ignoring capital letters.
CREATE INDEX idx_initiator_upper_name ON INITIATOR (UPPER(initiator_name)) TABLESPACE cyberwatch_idx;

PROMPT === 3. Execution plan AFTER the index on incident.start_date
EXEC DBMS_STATS.GATHER_SCHEMA_STATS(ownname => USER);
EXPLAIN PLAN SET STATEMENT_ID = 'after' FOR
SELECT incident_id, incident_name FROM incident WHERE start_date BETWEEN DATE '2024-12-01' AND DATE '2024-12-31';
SELECT * FROM TABLE(DBMS_XPLAN.DISPLAY(NULL, 'after', 'BASIC +COST'));

PROMPT === 4. All indexes and their tablespace
SELECT index_name, table_name, uniqueness, tablespace_name FROM user_indexes ORDER BY table_name, index_name;

PROMPT === 5. Proof: every foreign key column has an index that starts with it
SELECT cc.table_name, cc.column_name,
  CASE WHEN EXISTS (SELECT 1 FROM user_ind_columns ic WHERE ic.table_name = cc.table_name AND ic.column_name = cc.column_name AND ic.column_position = 1)
       THEN 'indexed' ELSE 'MISSING' END AS fk_index
FROM user_cons_columns cc JOIN user_constraints c ON c.constraint_name = cc.constraint_name
WHERE c.constraint_type = 'R' ORDER BY cc.table_name, cc.column_name;
SELECT COUNT(*) AS foreign_keys_without_index FROM user_cons_columns cc JOIN user_constraints c ON c.constraint_name = cc.constraint_name
WHERE c.constraint_type = 'R' AND NOT EXISTS (SELECT 1 FROM user_ind_columns ic WHERE ic.table_name = cc.table_name AND ic.column_name = cc.column_name AND ic.column_position = 1);

SPOOL OFF
