-- ============================================================
-- Name        : Nkwaya Frank
-- Student ID  : 20251IMA029
-- Group       : I
-- Project     : CyberWatch (Cyber Incident Classification, Risk Prioritization and Response Tracking)
-- Course      : INSY 8311 Database Development with PL/SQL
-- ============================================================
-- Script  : 07_load_tables.sql
-- Purpose : Task 9 - move the cleaned staging data into the 21 tables, parents first
-- Run as  : frank_admin connected to the PDB, after 06_clean.sql
-- Safe to re-run before Phase V: step 00 empties the dataset tables first. If a step shows an ORA- error, send the error.
-- Method  : Step 0 splits every ';' list ONCE (a single pass over each text, so it stays fast even for the
--           incident with 1,089 victims) into six helper tables named stg_*. Steps 1-17 then fill the real tables.
-- Notes:
--  * Parallel lists of different lengths (16 victim rows, 6 initiator rows): extra items get NULL country/sector.
--  * Placeholders ('Not available', 'NA', '#N/A') become NULL, so they never become rows in COUNTRY, SECTOR or lookups.
--  * Web addresses repeated inside one incident are loaded once (DISTINCT).
--  * Attributing countries written as a comma list (for example five countries in one cell) get no country link.
--  * The CyberWatch tables with no raw data (assignment, log, priority, audit) are filled in Phase V and VI.

CONNECT frank_admin/<your_password>@localhost:1521/i_20251ima029_frank_cyber_db
SET SQLBLANKLINES ON
SET FEEDBACK ON
SET LINESIZE 160 PAGESIZE 100
SET SERVEROUTPUT ON
SET TIMING ON
SPOOL C:\capstone\dml\07_load_output.txt

-- fn_code is redefined here so this script works with or without the corrected 06_clean.sql
CREATE OR REPLACE FUNCTION fn_code (p_text IN VARCHAR2) RETURN VARCHAR2 DETERMINISTIC IS
BEGIN
  -- placeholders, comma lists of codes and long text are not real country codes
  IF p_text IS NULL OR p_text IN ('Not available', 'Not attributed', 'N/A', '#N/A') OR INSTR(p_text, ',') > 0 OR LENGTH(p_text) > 10 THEN
    RETURN NULL;
  END IF;
  RETURN p_text;
END fn_code;
/

PROMPT === 00. Re-run safety: empty the dataset tables (incident delete cascades to its child rows)
DELETE FROM incident;
DELETE FROM sector;
DELETE FROM sector_category;
DELETE FROM incident_type;
DELETE FROM initiator_category;
DELETE FROM mitre_technique;
DELETE FROM initiator;
DELETE FROM country;
DELETE FROM impact_level;
DELETE FROM response_officer WHERE officer_name LIKE 'Officer %';
COMMIT;

PROMPT === 0. Split the lists once into helper tables (staging helpers, not part of the 21-table ERD)
BEGIN
  FOR t IN (SELECT table_name FROM user_tables WHERE table_name IN
            ('STG_NUMBERS','STG_LIST_COUNTS','STG_RECEIVER','STG_INITIATOR','STG_TYPE','STG_MITRE','STG_SOURCE','STG_GOV')) LOOP
    EXECUTE IMMEDIATE 'DROP TABLE ' || t.table_name || ' PURGE';
  END LOOP;
END;
/
CREATE TABLE stg_receiver (incident_id NUMBER(10), seq NUMBER(5), rname VARCHAR2(4000), rcountry VARCHAR2(4000),
  rcode VARCHAR2(4000), rcat VARCHAR2(4000), rsub VARCHAR2(4000)) TABLESPACE cyberwatch_data;
CREATE TABLE stg_initiator (incident_id NUMBER(10), attribution_id NUMBER(10), seq NUMBER(5), iname VARCHAR2(4000),
  icountry VARCHAR2(4000), icode VARCHAR2(4000), icat VARCHAR2(4000), isettled VARCHAR2(10)) TABLESPACE cyberwatch_data;
CREATE TABLE stg_type (incident_id NUMBER(10), tok VARCHAR2(4000)) TABLESPACE cyberwatch_data;
CREATE TABLE stg_mitre (incident_id NUMBER(10), tactic VARCHAR2(20), tok VARCHAR2(4000)) TABLESPACE cyberwatch_data;
CREATE TABLE stg_source (incident_id NUMBER(10), kind VARCHAR2(12), url VARCHAR2(4000)) TABLESPACE cyberwatch_data;
CREATE TABLE stg_gov (incident_id NUMBER(10), kind VARCHAR2(10), seq NUMBER(5), rtype VARCHAR2(4000), rdate VARCHAR2(4000),
  rsub VARCHAR2(4000), rcountry VARCHAR2(4000), ractor VARCHAR2(4000)) TABLESPACE cyberwatch_data;

DECLARE
  TYPE t_list IS TABLE OF VARCHAR2(4000) INDEX BY PLS_INTEGER;
  a1 t_list;
  a2 t_list;
  a3 t_list;
  a4 t_list;
  a5 t_list;
  v_id  NUMBER(10);
  v_att NUMBER(10);
  v1 VARCHAR2(4000);
  v2 VARCHAR2(4000);
  v3 VARCHAR2(4000);
  v4 VARCHAR2(4000);
  v5 VARCHAR2(4000);
  -- Splits a ';' list in ONE pass: each ';' is found starting from the previous position
  PROCEDURE split_list (p_text IN CLOB, p_out IN OUT t_list) IS
    v_pos PLS_INTEGER := 1;
    v_end PLS_INTEGER;
    v_len PLS_INTEGER;
    v_i   PLS_INTEGER := 0;
  BEGIN
    p_out.DELETE;
    IF p_text IS NULL THEN
      RETURN;
    END IF;
    v_len := DBMS_LOB.GETLENGTH(p_text);
    LOOP
      v_i := v_i + 1;
      v_end := DBMS_LOB.INSTR(p_text, ';', v_pos);
      IF v_end = 0 THEN
        IF v_pos > v_len THEN
          p_out(v_i) := NULL;
        ELSE
          p_out(v_i) := TRIM(DBMS_LOB.SUBSTR(p_text, v_len - v_pos + 1, v_pos));
        END IF;
        EXIT;
      END IF;
      IF v_end = v_pos THEN
        p_out(v_i) := NULL;
      ELSE
        p_out(v_i) := TRIM(DBMS_LOB.SUBSTR(p_text, v_end - v_pos, v_pos));
      END IF;
      v_pos := v_end + 1;
    END LOOP;
  END split_list;
  FUNCTION item (p_list IN t_list, p_i IN PLS_INTEGER) RETURN VARCHAR2 IS
  BEGIN
    IF p_list.EXISTS(p_i) THEN
      RETURN p_list(p_i);
    END IF;
    RETURN NULL;
  END item;
BEGIN
  FOR r IN (SELECT * FROM stg_eurepoc) LOOP
    v_id := TO_NUMBER(r.incident_id);
    v_att := TO_NUMBER(fn_split_token(r.attribution_id, 1));
    -- attack types
    split_list(r.incident_type, a1);
    FOR i IN 1 .. a1.COUNT LOOP
      v1 := item(a1, i);
      INSERT INTO stg_type VALUES (v_id, fn_na(v1));
    END LOOP;
    -- victims: name, country, code, category, subcategory
    split_list(r.receiver_name, a1);
    split_list(r.receiver_country, a2);
    split_list(r.receiver_country_alpha_2_code, a3);
    split_list(r.receiver_category, a4);
    split_list(r.receiver_subcategory, a5);
    FOR i IN 1 .. a1.COUNT LOOP
      v1 := item(a1, i);
      v2 := item(a2, i);
      v3 := item(a3, i);
      v4 := item(a4, i);
      v5 := item(a5, i);
      INSERT INTO stg_receiver VALUES (v_id, i, v1, fn_na(v2), fn_code(v3), fn_na(v4), fn_na(v5));
    END LOOP;
    -- initiators: name, country, code, category, settled
    split_list(r.initiator_name, a1);
    split_list(r.initiator_country, a2);
    split_list(r.initiator_alpha_2, a3);
    split_list(r.initiator_category, a4);
    split_list(r.settled_initiator, a5);
    FOR i IN 1 .. a1.COUNT LOOP
      v1 := item(a1, i);
      v2 := item(a2, i);
      v3 := item(a3, i);
      v4 := item(a4, i);
      v5 := item(a5, i);
      INSERT INTO stg_initiator VALUES (v_id, v_att, i, v1, fn_na(v2), fn_code(v3), fn_na(v4), v5);
    END LOOP;
    -- MITRE techniques
    split_list(r.mitre_initial_access, a1);
    FOR i IN 1 .. a1.COUNT LOOP
      v1 := fn_na(item(a1, i));
      IF v1 IS NOT NULL THEN
        INSERT INTO stg_mitre VALUES (v_id, 'Initial Access', v1);
      END IF;
    END LOOP;
    split_list(r.mitre_impact, a1);
    FOR i IN 1 .. a1.COUNT LOOP
      v1 := fn_na(item(a1, i));
      IF v1 IS NOT NULL THEN
        INSERT INTO stg_mitre VALUES (v_id, 'Impact', v1);
      END IF;
    END LOOP;
    -- web addresses
    split_list(r.source_url, a1);
    FOR i IN 1 .. a1.COUNT LOOP
      v1 := fn_na(item(a1, i));
      IF v1 IS NOT NULL AND LENGTH(v1) <= 2500 THEN
        INSERT INTO stg_source VALUES (v_id, 'INCIDENT', v1);
      END IF;
    END LOOP;
    split_list(r.attribution_source_url, a1);
    FOR i IN 1 .. a1.COUNT LOOP
      v1 := fn_na(item(a1, i));
      IF v1 IS NOT NULL AND LENGTH(v1) <= 2500 THEN
        INSERT INTO stg_source VALUES (v_id, 'ATTRIBUTION', v1);
      END IF;
    END LOOP;
    -- political responses: type, date, subtype, country, actor (rows with a placeholder type are skipped)
    split_list(r.political_response_type, a1);
    split_list(r.political_response_date, a2);
    split_list(r.political_response_subtype, a3);
    split_list(r.political_response_responding_country, a4);
    split_list(r.political_response_responding_actor, a5);
    FOR i IN 1 .. a1.COUNT LOOP
      v1 := fn_na(item(a1, i));
      IF v1 IS NOT NULL THEN
        v2 := item(a2, i);
        v3 := item(a3, i);
        v4 := item(a4, i);
        v5 := item(a5, i);
        INSERT INTO stg_gov VALUES (v_id, 'POLITICAL', i, v1, fn_na(v2), fn_na(v3), fn_na(v4), fn_na(v5));
      END IF;
    END LOOP;
    -- legal responses
    split_list(r.legal_response_type, a1);
    split_list(r.legal_response_date, a2);
    split_list(r.legal_response_subtype, a3);
    split_list(r.legal_response_responding_country, a4);
    split_list(r.legal_response_responding_actor, a5);
    FOR i IN 1 .. a1.COUNT LOOP
      v1 := fn_na(item(a1, i));
      IF v1 IS NOT NULL THEN
        v2 := item(a2, i);
        v3 := item(a3, i);
        v4 := item(a4, i);
        v5 := item(a5, i);
        INSERT INTO stg_gov VALUES (v_id, 'LEGAL', i, v1, fn_na(v2), fn_na(v3), fn_na(v4), fn_na(v5));
      END IF;
    END LOOP;
  END LOOP;
  COMMIT;
END;
/
SELECT (SELECT COUNT(*) FROM stg_receiver) AS victims, (SELECT COUNT(*) FROM stg_initiator) AS initiators,
  (SELECT COUNT(*) FROM stg_type) AS type_rows, (SELECT COUNT(*) FROM stg_mitre) AS mitre_rows,
  (SELECT COUNT(*) FROM stg_source) AS source_rows, (SELECT COUNT(*) FROM stg_gov) AS responses FROM dual;

PROMPT === 1. IMPACT_LEVEL
INSERT INTO impact_level (impact_score, impact_label)
SELECT DISTINCT TO_NUMBER(impact_indicator_score), impact_indicator_label FROM stg_eurepoc;

PROMPT === 2. INCIDENT_TYPE
INSERT INTO incident_type (type_name)
SELECT DISTINCT tok FROM stg_type WHERE tok IS NOT NULL;

PROMPT === 3. SECTOR_CATEGORY
INSERT INTO sector_category (category_name)
SELECT DISTINCT rcat FROM stg_receiver WHERE rcat IS NOT NULL;

PROMPT === 4. SECTOR
INSERT INTO sector (category_id, subcategory_name)
SELECT DISTINCT sc.category_id, r.rsub FROM stg_receiver r
JOIN sector_category sc ON sc.category_name = r.rcat WHERE r.rsub IS NOT NULL;

PROMPT === 5. INITIATOR_CATEGORY
INSERT INTO initiator_category (category_name)
SELECT DISTINCT icat FROM stg_initiator WHERE icat IS NOT NULL;

PROMPT === 6. COUNTRY (victims first, then other countries that are not comma lists; Unknown and Not attributed are not countries)
INSERT INTO country (country_name, country_code)
SELECT nm, MAX(cd) FROM (
  SELECT rcountry AS nm, rcode AS cd FROM stg_receiver
  UNION ALL
  SELECT icountry, icode FROM stg_initiator WHERE icountry NOT LIKE '%, %'
  UNION ALL
  SELECT fn_na(fn_split_token(attributing_country, 1)), NULL FROM stg_eurepoc
  WHERE fn_na(fn_split_token(attributing_country, 1)) NOT LIKE '%, %'
  UNION ALL
  SELECT rcountry, NULL FROM stg_gov WHERE rcountry NOT LIKE '%, %'
) WHERE nm IS NOT NULL AND nm NOT IN ('Unknown', 'Not attributed') GROUP BY nm;

PROMPT === 7. MITRE_TECHNIQUE
INSERT INTO mitre_technique (technique_name, tactic)
SELECT DISTINCT tok, tactic FROM stg_mitre;

PROMPT === 8. INITIATOR (spelling variants merged: one row per name ignoring capital letters)
INSERT INTO initiator (initiator_name)
SELECT MIN(iname) FROM stg_initiator WHERE iname IS NOT NULL GROUP BY UPPER(iname);

PROMPT === 9. RESPONSE_OFFICER (anonymised sample staff, no real people)
INSERT INTO response_officer (officer_name, role) VALUES ('Officer A', 'Analyst');
INSERT INTO response_officer (officer_name, role) VALUES ('Officer B', 'Analyst');
INSERT INTO response_officer (officer_name, role) VALUES ('Officer C', 'Team Leader');
INSERT INTO response_officer (officer_name, role) VALUES ('Officer D', 'Response Officer');
INSERT INTO response_officer (officer_name, role) VALUES ('Officer E', 'Response Officer');
INSERT INTO response_officer (officer_name, role) VALUES ('Officer F', 'Response Officer');

PROMPT === 10. INCIDENT
INSERT INTO incident (incident_id, incident_name, description, start_date, end_date, impact_score, unweighted_intensity,
  weighted_intensity, functional_impact, has_disruption, data_theft, affected_entities_range, economic_impact_value,
  economic_impact_currency, added_to_db, updated_at, status)
SELECT TO_NUMBER(incident_id), SUBSTR(TRIM(name), 1, 400), description,
  TO_DATE(start_date, 'YYYY-MM-DD'), TO_DATE(end_date, 'YYYY-MM-DD'),
  TO_NUMBER(impact_indicator_score), TO_NUMBER(unweighted_intensity), TO_NUMBER(weighted_intensity),
  functional_impact, CASE has_disruption WHEN 'True' THEN 'Y' ELSE 'N' END, data_theft, affected_entities,
  TO_NUMBER(economic_impact_value), economic_impact_currency,
  TO_DATE(added_to_db, 'YYYY-MM-DD'), TO_DATE(updated_at, 'YYYY-MM-DD'), 'OPEN'
FROM stg_eurepoc;

PROMPT === 11. INCIDENT_INCIDENT_TYPE
INSERT INTO incident_incident_type (incident_id, type_id)
SELECT DISTINCT t.incident_id, it.type_id FROM stg_type t
JOIN incident_type it ON it.type_name = t.tok WHERE t.tok IS NOT NULL;

PROMPT === 12. INCIDENT_RECEIVER
INSERT INTO incident_receiver (incident_id, receiver_seq, receiver_name, country_id, sector_id)
SELECT r.incident_id, r.seq, SUBSTR(NVL(r.rname, 'Not available'), 1, 300), c.country_id, sec.sector_id
FROM stg_receiver r
LEFT JOIN country c ON c.country_name = r.rcountry
LEFT JOIN sector_category sc ON sc.category_name = r.rcat
LEFT JOIN sector sec ON sec.category_id = sc.category_id AND sec.subcategory_name = r.rsub;

PROMPT === 13. INCIDENT_SOURCE (repeated addresses loaded once)
INSERT INTO incident_source (incident_id, source_url, source_kind)
SELECT DISTINCT incident_id, url, kind FROM stg_source;

PROMPT === 14. INCIDENT_MITRE
INSERT INTO incident_mitre (incident_id, technique_id)
SELECT DISTINCT t.incident_id, m.technique_id FROM stg_mitre t
JOIN mitre_technique m ON m.technique_name = t.tok AND m.tactic = t.tactic;

PROMPT === 15. ATTRIBUTION (one per incident; the repeated values in the lists are identical, so the first is used)
INSERT INTO attribution (attribution_id, incident_id, attribution_date, attribution_type, attribution_basis,
  attributing_actor, attributing_company, attributing_country_id)
SELECT TO_NUMBER(fn_split_token(s.attribution_id, 1)), TO_NUMBER(s.incident_id),
  TO_DATE(fn_na(fn_split_token(s.attribution_date, 1)) DEFAULT NULL ON CONVERSION ERROR, 'DD.MM.YYYY'),
  SUBSTR(fn_na(fn_split_token(s.attribution_type, 1)), 1, 200),
  SUBSTR(fn_na(fn_split_token(s.attribution_basis, 1)), 1, 100),
  SUBSTR(fn_na(fn_split_token(s.attributing_actor, 1)), 1, 300),
  SUBSTR(fn_na(fn_split_token(s.attributing_company, 1)), 1, 100),
  c.country_id
FROM stg_eurepoc s
LEFT JOIN country c ON c.country_name = fn_na(fn_split_token(s.attributing_country, 1));

PROMPT === 16. ATTRIBUTION_INITIATOR
INSERT INTO attribution_initiator (attribution_id, initiator_seq, initiator_id, country_id, initiator_category_id, is_settled)
SELECT i.attribution_id, i.seq, ini.initiator_id, c.country_id, ic.initiator_category_id,
  CASE i.isettled WHEN 'True' THEN 'Y' WHEN 'False' THEN 'N' END
FROM stg_initiator i
JOIN initiator ini ON UPPER(ini.initiator_name) = UPPER(i.iname)
LEFT JOIN country c ON c.country_name = i.icountry
LEFT JOIN initiator_category ic ON ic.category_name = i.icat;

PROMPT === 17. GOVERNMENT_RESPONSE (political, then legal)
INSERT INTO government_response (incident_id, response_kind, response_date, response_type, response_subtype, responding_country_id, responding_actor)
SELECT g.incident_id, 'POLITICAL', TO_DATE(g.rdate DEFAULT NULL ON CONVERSION ERROR, 'DD.MM.YYYY'),
  SUBSTR(g.rtype, 1, 100), SUBSTR(g.rsub, 1, 150), c.country_id, SUBSTR(g.ractor, 1, 300)
FROM stg_gov g LEFT JOIN country c ON c.country_name = g.rcountry WHERE g.kind = 'POLITICAL'
UNION ALL
SELECT g.incident_id, 'LEGAL', TO_DATE(g.rdate DEFAULT NULL ON CONVERSION ERROR, 'YYYY-MM-DD'),
  SUBSTR(g.rtype, 1, 100), SUBSTR(g.rsub, 1, 150), c.country_id, SUBSTR(g.ractor, 1, 300)
FROM stg_gov g LEFT JOIN country c ON c.country_name = g.rcountry WHERE g.kind = 'LEGAL';

COMMIT;

PROMPT === Row count of every table
COLUMN table_name FORMAT A28
SELECT 'COUNTRY' AS table_name, COUNT(*) AS row_count FROM country
UNION ALL SELECT 'SECTOR_CATEGORY', COUNT(*) FROM sector_category
UNION ALL SELECT 'SECTOR', COUNT(*) FROM sector
UNION ALL SELECT 'INCIDENT_TYPE', COUNT(*) FROM incident_type
UNION ALL SELECT 'INITIATOR_CATEGORY', COUNT(*) FROM initiator_category
UNION ALL SELECT 'IMPACT_LEVEL', COUNT(*) FROM impact_level
UNION ALL SELECT 'MITRE_TECHNIQUE', COUNT(*) FROM mitre_technique
UNION ALL SELECT 'INITIATOR', COUNT(*) FROM initiator
UNION ALL SELECT 'RESPONSE_OFFICER', COUNT(*) FROM response_officer
UNION ALL SELECT 'INCIDENT', COUNT(*) FROM incident
UNION ALL SELECT 'INCIDENT_INCIDENT_TYPE', COUNT(*) FROM incident_incident_type
UNION ALL SELECT 'INCIDENT_RECEIVER', COUNT(*) FROM incident_receiver
UNION ALL SELECT 'INCIDENT_SOURCE', COUNT(*) FROM incident_source
UNION ALL SELECT 'INCIDENT_MITRE', COUNT(*) FROM incident_mitre
UNION ALL SELECT 'ATTRIBUTION', COUNT(*) FROM attribution
UNION ALL SELECT 'ATTRIBUTION_INITIATOR', COUNT(*) FROM attribution_initiator
UNION ALL SELECT 'GOVERNMENT_RESPONSE', COUNT(*) FROM government_response
UNION ALL SELECT 'INCIDENT_ASSIGNMENT', COUNT(*) FROM incident_assignment
UNION ALL SELECT 'RESPONSE_LOG', COUNT(*) FROM response_log
UNION ALL SELECT 'INCIDENT_PRIORITY', COUNT(*) FROM incident_priority
UNION ALL SELECT 'AUDIT_LOG', COUNT(*) FROM audit_log;

SPOOL OFF
