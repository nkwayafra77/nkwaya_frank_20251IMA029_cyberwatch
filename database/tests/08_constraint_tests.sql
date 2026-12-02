-- ============================================================
-- Name        : Nkwaya Frank
-- Student ID  : 20251IMA029
-- Group       : I
-- Project     : CyberWatch (Cyber Incident Classification, Risk Prioritization and Response Tracking)
-- Course      : INSY 8311 Database Development with PL/SQL
-- ============================================================
-- Script  : 08_constraint_tests.sql
-- Purpose : Task 3 - prove that each constraint type works: one bad insert or update per type is REJECTED with an Oracle error
-- Run as  : frank_admin connected to the PDB, after 07_load_tables.sql
-- Note    : every test below is SUPPOSED to print an ORA- error. A test that succeeds would be a failure.
--           Nothing is changed: rejected statements do nothing and the DEFAULT tests are rolled back.

CONNECT frank_admin/<your_password>@localhost:1521/i_20251ima029_frank_cyber_db
SET SQLBLANKLINES ON
SET FEEDBACK ON
SET LINESIZE 170 PAGESIZE 100
SPOOL C:\capstone\dml\08_constraint_tests_output.txt
COLUMN evidence FORMAT A110
SELECT 'USER: ' || USER || ' | PDB: ' || SYS_CONTEXT('USERENV','CON_NAME') || ' | TIME: ' || TO_CHAR(SYSDATE,'YYYY-MM-DD HH24:MI:SS') AS evidence FROM dual;

PROMPT === Test 1 PRIMARY KEY: a second incident with an existing id (expected ORA-00001, PK_INCIDENT)
INSERT INTO incident (incident_id, incident_name) VALUES (4025, 'Duplicate id test');

PROMPT === Test 2 FOREIGN KEY: a victim whose incident does not exist (expected ORA-02291, FK_INCIDENT_RECEIVER_INCIDENT)
INSERT INTO incident_receiver (incident_id, receiver_seq, receiver_name) VALUES (99999, 1, 'Orphan victim');

PROMPT === Test 3 NOT NULL: a country without a name (expected ORA-01400, COUNTRY_NAME)
INSERT INTO country (country_name) VALUES (NULL);

PROMPT === Test 4 UNIQUE: an attack type that already exists (expected ORA-00001, UQ_INCIDENT_TYPE_TYPE_NAME)
INSERT INTO incident_type (type_name) VALUES ('Ransomware');

PROMPT === Test 5 UNIQUE on a combination: the same subcategory twice in one category (expected ORA-00001, UQ_SECTOR_CATEGORY_SUBCATEGORY)
INSERT INTO sector (category_id, subcategory_name) SELECT category_id, subcategory_name FROM sector WHERE ROWNUM = 1;

PROMPT === Test 6 CHECK on a list of values: an invalid status (expected ORA-02290, CK_INCIDENT_STATUS)
INSERT INTO incident (incident_id, incident_name, status) VALUES (99999, 'Status test', 'DELETED');

PROMPT === Test 7 CHECK across two columns: an incident that ends before it starts (expected ORA-02290, CK_INCIDENT_END_DATE)
UPDATE incident SET start_date = DATE '2024-05-01', end_date = DATE '2024-04-01' WHERE incident_id = 4025;

PROMPT === Test 8 CHECK on a range: a risk score above 100 (expected ORA-02290, CK_INCIDENT_PRIORITY_RISK_SCORE)
INSERT INTO incident_priority (incident_id, risk_score, priority_level) VALUES (4025, 150, 'High');

PROMPT === Test 9 DEFAULT: columns left out get their default values (this one SUCCEEDS, then is rolled back)
INSERT INTO incident (incident_id, incident_name) VALUES (99999, 'Default test');
SELECT incident_id, status, has_disruption, impact_score FROM incident WHERE incident_id = 99999;
INSERT INTO response_officer (officer_name, role) VALUES ('Test Officer', 'Analyst');
SELECT officer_id, officer_name, is_active FROM response_officer WHERE officer_name = 'Test Officer';
ROLLBACK;

PROMPT === Nothing was changed: these counts must be 0
SELECT (SELECT COUNT(*) FROM incident WHERE incident_id = 99999) AS test_incidents,
  (SELECT COUNT(*) FROM response_officer WHERE officer_name = 'Test Officer') AS test_officers,
  (SELECT COUNT(*) FROM incident WHERE incident_name IN ('Duplicate id test', 'Status test')) AS rejected_rows FROM dual;

PROMPT === Constraint status (all must still be ENABLED and VALIDATED)
SELECT constraint_type, status, validated, COUNT(*) AS how_many FROM user_constraints GROUP BY constraint_type, status, validated ORDER BY constraint_type;

SPOOL OFF
