-- ============================================================
-- Name        : Nkwaya Frank
-- Student ID  : 20251IMA029
-- Group       : I
-- Project     : CyberWatch (Cyber Incident Classification, Risk Prioritization and Response Tracking)
-- Course      : INSY 8311 Database Development with PL/SQL
-- ============================================================
-- Script  : 09_cascade_tests.sql
-- Purpose : Task 4 - demonstrate ON DELETE CASCADE, ON DELETE SET NULL and NO ACTION, and show that Oracle has no ON UPDATE CASCADE
-- Run as  : frank_admin connected to the PDB, after 07_load_tables.sql
-- Note    : test data uses incident ids 99991 to 99993 and a sector called TEST SECTOR; all of it is removed at the end.
--           Lines that print an ORA- error are SUPPOSED to (they show the rule rejecting a delete or update).

CONNECT frank_admin/<your_password>@localhost:1521/i_20251ima029_frank_cyber_db
SET SQLBLANKLINES ON
SET FEEDBACK ON
SET LINESIZE 170 PAGESIZE 100
SPOOL C:\capstone\dml\09_cascade_tests_output.txt
COLUMN evidence FORMAT A110
SELECT 'USER: ' || USER || ' | PDB: ' || SYS_CONTEXT('USERENV','CON_NAME') || ' | TIME: ' || TO_CHAR(SYSDATE,'YYYY-MM-DD HH24:MI:SS') AS evidence FROM dual;

COLUMN receivers FORMAT 9999999
PROMPT === Setup: remove any leftover test data
DELETE FROM incident WHERE incident_id BETWEEN 99990 AND 99999;
DELETE FROM sector WHERE subcategory_name = 'TEST SECTOR';
COMMIT;

PROMPT ======================================================================
PROMPT === 1. ON DELETE CASCADE (fk_incident_receiver_incident, fk_incident_source_incident, fk_attribution_incident, fk_attribution_initiator_attribution)
PROMPT ======================================================================
INSERT INTO incident (incident_id, incident_name) VALUES (99991, 'Cascade test incident');
INSERT INTO incident_receiver (incident_id, receiver_seq, receiver_name) VALUES (99991, 1, 'Test victim 1');
INSERT INTO incident_receiver (incident_id, receiver_seq, receiver_name) VALUES (99991, 2, 'Test victim 2');
INSERT INTO incident_source (incident_id, source_url) VALUES (99991, 'http://example.test/cascade');
INSERT INTO attribution (attribution_id, incident_id) VALUES (99991, 99991);
INSERT INTO attribution_initiator (attribution_id, initiator_seq, initiator_id) SELECT 99991, 1, MIN(initiator_id) FROM initiator;
PROMPT BEFORE the delete: the incident has child rows in four tables
SELECT (SELECT COUNT(*) FROM incident_receiver WHERE incident_id = 99991) AS receivers,
  (SELECT COUNT(*) FROM incident_source WHERE incident_id = 99991) AS sources,
  (SELECT COUNT(*) FROM attribution WHERE incident_id = 99991) AS attributions,
  (SELECT COUNT(*) FROM attribution_initiator WHERE attribution_id = 99991) AS attr_initiators FROM dual;
DELETE FROM incident WHERE incident_id = 99991;
PROMPT AFTER deleting only the incident: every child row is gone too (all counts 0)
SELECT (SELECT COUNT(*) FROM incident_receiver WHERE incident_id = 99991) AS receivers,
  (SELECT COUNT(*) FROM incident_source WHERE incident_id = 99991) AS sources,
  (SELECT COUNT(*) FROM attribution WHERE incident_id = 99991) AS attributions,
  (SELECT COUNT(*) FROM attribution_initiator WHERE attribution_id = 99991) AS attr_initiators FROM dual;

PROMPT ======================================================================
PROMPT === 2. ON DELETE SET NULL (fk_incident_receiver_sector)
PROMPT ======================================================================
INSERT INTO sector (category_id, subcategory_name) SELECT MIN(category_id), 'TEST SECTOR' FROM sector_category;
INSERT INTO incident (incident_id, incident_name) VALUES (99992, 'Set null test incident');
INSERT INTO incident_receiver (incident_id, receiver_seq, receiver_name, sector_id)
SELECT 99992, 1, 'Test victim', sector_id FROM sector WHERE subcategory_name = 'TEST SECTOR';
PROMPT BEFORE: the victim points to the test sector (sector_id is not empty)
SELECT incident_id, receiver_name, sector_id FROM incident_receiver WHERE incident_id = 99992;
DELETE FROM sector WHERE subcategory_name = 'TEST SECTOR';
PROMPT AFTER deleting the sector: the victim row still exists and its sector_id is now NULL
SELECT incident_id, receiver_name, sector_id FROM incident_receiver WHERE incident_id = 99992;

PROMPT ======================================================================
PROMPT === 3. NO ACTION (fk_response_log_incident, fk_incident_receiver_country)
PROMPT ======================================================================
INSERT INTO incident (incident_id, incident_name) VALUES (99993, 'No action test incident');
INSERT INTO response_log (incident_id, officer_id, action_taken) SELECT 99993, MIN(officer_id), 'Test action' FROM response_officer;
PROMPT Delete an incident that has a response log (expected ORA-02292, FK_RESPONSE_LOG_INCIDENT)
DELETE FROM incident WHERE incident_id = 99993;
PROMPT The incident and its log are still there (1 and 1)
SELECT (SELECT COUNT(*) FROM incident WHERE incident_id = 99993) AS incident_rows, (SELECT COUNT(*) FROM response_log WHERE incident_id = 99993) AS log_rows FROM dual;
PROMPT Delete a country that victims point to (expected ORA-02292, FK_INCIDENT_RECEIVER_COUNTRY)
DELETE FROM country WHERE country_id = (SELECT MIN(country_id) FROM incident_receiver);

PROMPT ======================================================================
PROMPT === 4. No ON UPDATE CASCADE in Oracle: changing a parent key that has children is rejected (expected ORA-02292)
PROMPT ======================================================================
UPDATE country SET country_id = country_id + 100000 WHERE country_id = (SELECT MIN(country_id) FROM incident_receiver);

PROMPT ======================================================================
PROMPT === Cleanup: remove all test data
PROMPT ======================================================================
DELETE FROM response_log WHERE incident_id = 99993;
DELETE FROM incident WHERE incident_id BETWEEN 99990 AND 99999;
DELETE FROM sector WHERE subcategory_name = 'TEST SECTOR';
COMMIT;
PROMPT Test data left (all must be 0) and real data unchanged (3414 incidents, 12417 victims)
SELECT (SELECT COUNT(*) FROM incident WHERE incident_id >= 99990) AS test_incidents,
  (SELECT COUNT(*) FROM sector WHERE subcategory_name = 'TEST SECTOR') AS test_sectors,
  (SELECT COUNT(*) FROM response_log) AS response_logs,
  (SELECT COUNT(*) FROM incident) AS incidents,
  (SELECT COUNT(*) FROM incident_receiver) AS victims FROM dual;

SPOOL OFF
