-- ============================================================
-- Name        : Nkwaya Frank
-- Student ID  : 20251IMA029
-- Group       : I
-- Project     : CyberWatch (Cyber Incident Classification, Risk Prioritization and Response Tracking)
-- Course      : INSY 8311 Database Development with PL/SQL
-- ============================================================
-- Script  : 02_constraints.sql
-- Purpose : Task 3/4 - named PRIMARY KEY, UNIQUE, CHECK and FOREIGN KEY constraints with delete rules
-- Run as  : frank_admin connected to the PDB, after 01_create_tables.sql
-- Note    : PK and UQ indexes are stored in the cyberwatch_idx tablespace.
--           Oracle has no ON UPDATE CASCADE; NO ACTION is the default (no clause written).

CONNECT frank_admin/<your_password>@localhost:1521/i_20251ima029_frank_cyber_db
SET ECHO ON
SET SERVEROUTPUT ON

-- ---------- Primary keys ----------
ALTER TABLE COUNTRY ADD CONSTRAINT pk_country PRIMARY KEY (country_id) USING INDEX TABLESPACE cyberwatch_idx;
ALTER TABLE SECTOR_CATEGORY ADD CONSTRAINT pk_sector_category PRIMARY KEY (category_id) USING INDEX TABLESPACE cyberwatch_idx;
ALTER TABLE SECTOR ADD CONSTRAINT pk_sector PRIMARY KEY (sector_id) USING INDEX TABLESPACE cyberwatch_idx;
ALTER TABLE INCIDENT_TYPE ADD CONSTRAINT pk_incident_type PRIMARY KEY (type_id) USING INDEX TABLESPACE cyberwatch_idx;
ALTER TABLE INITIATOR_CATEGORY ADD CONSTRAINT pk_initiator_category PRIMARY KEY (initiator_category_id) USING INDEX TABLESPACE cyberwatch_idx;
ALTER TABLE IMPACT_LEVEL ADD CONSTRAINT pk_impact_level PRIMARY KEY (impact_score) USING INDEX TABLESPACE cyberwatch_idx;
ALTER TABLE MITRE_TECHNIQUE ADD CONSTRAINT pk_mitre_technique PRIMARY KEY (technique_id) USING INDEX TABLESPACE cyberwatch_idx;
ALTER TABLE INITIATOR ADD CONSTRAINT pk_initiator PRIMARY KEY (initiator_id) USING INDEX TABLESPACE cyberwatch_idx;
ALTER TABLE RESPONSE_OFFICER ADD CONSTRAINT pk_response_officer PRIMARY KEY (officer_id) USING INDEX TABLESPACE cyberwatch_idx;
ALTER TABLE INCIDENT ADD CONSTRAINT pk_incident PRIMARY KEY (incident_id) USING INDEX TABLESPACE cyberwatch_idx;
ALTER TABLE INCIDENT_INCIDENT_TYPE ADD CONSTRAINT pk_incident_incident_type PRIMARY KEY (incident_id, type_id) USING INDEX TABLESPACE cyberwatch_idx;
ALTER TABLE INCIDENT_RECEIVER ADD CONSTRAINT pk_incident_receiver PRIMARY KEY (incident_id, receiver_seq) USING INDEX TABLESPACE cyberwatch_idx;
ALTER TABLE INCIDENT_SOURCE ADD CONSTRAINT pk_incident_source PRIMARY KEY (source_id) USING INDEX TABLESPACE cyberwatch_idx;
ALTER TABLE INCIDENT_MITRE ADD CONSTRAINT pk_incident_mitre PRIMARY KEY (incident_id, technique_id) USING INDEX TABLESPACE cyberwatch_idx;
ALTER TABLE ATTRIBUTION ADD CONSTRAINT pk_attribution PRIMARY KEY (attribution_id) USING INDEX TABLESPACE cyberwatch_idx;
ALTER TABLE ATTRIBUTION_INITIATOR ADD CONSTRAINT pk_attribution_initiator PRIMARY KEY (attribution_id, initiator_seq) USING INDEX TABLESPACE cyberwatch_idx;
ALTER TABLE GOVERNMENT_RESPONSE ADD CONSTRAINT pk_government_response PRIMARY KEY (response_id) USING INDEX TABLESPACE cyberwatch_idx;
ALTER TABLE INCIDENT_ASSIGNMENT ADD CONSTRAINT pk_incident_assignment PRIMARY KEY (assignment_id) USING INDEX TABLESPACE cyberwatch_idx;
ALTER TABLE RESPONSE_LOG ADD CONSTRAINT pk_response_log PRIMARY KEY (log_id) USING INDEX TABLESPACE cyberwatch_idx;
ALTER TABLE INCIDENT_PRIORITY ADD CONSTRAINT pk_incident_priority PRIMARY KEY (incident_id) USING INDEX TABLESPACE cyberwatch_idx;
ALTER TABLE AUDIT_LOG ADD CONSTRAINT pk_audit_log PRIMARY KEY (audit_id) USING INDEX TABLESPACE cyberwatch_idx;

-- ---------- Unique constraints ----------
-- The same country must not be stored twice.
ALTER TABLE COUNTRY ADD CONSTRAINT uq_country_country_name UNIQUE (country_name) USING INDEX TABLESPACE cyberwatch_idx;
-- One row per category.
ALTER TABLE SECTOR_CATEGORY ADD CONSTRAINT uq_sector_category_category_name UNIQUE (category_name) USING INDEX TABLESPACE cyberwatch_idx;
-- The same subcategory must not repeat inside a category.
ALTER TABLE SECTOR ADD CONSTRAINT uq_sector_category_subcategory UNIQUE (category_id, subcategory_name) USING INDEX TABLESPACE cyberwatch_idx;
-- One row per attack type.
ALTER TABLE INCIDENT_TYPE ADD CONSTRAINT uq_incident_type_type_name UNIQUE (type_name) USING INDEX TABLESPACE cyberwatch_idx;
-- One row per category.
ALTER TABLE INITIATOR_CATEGORY ADD CONSTRAINT uq_initiator_category_category_name UNIQUE (category_name) USING INDEX TABLESPACE cyberwatch_idx;
-- A technique appears once per tactic.
ALTER TABLE MITRE_TECHNIQUE ADD CONSTRAINT uq_mitre_technique_name_tactic UNIQUE (technique_name, tactic) USING INDEX TABLESPACE cyberwatch_idx;
-- One row per attacker name.
ALTER TABLE INITIATOR ADD CONSTRAINT uq_initiator_initiator_name UNIQUE (initiator_name) USING INDEX TABLESPACE cyberwatch_idx;
-- The same page must not be stored twice for one incident.
ALTER TABLE INCIDENT_SOURCE ADD CONSTRAINT uq_incident_source_incident_kind_url UNIQUE (incident_id, source_kind, source_url) USING INDEX TABLESPACE cyberwatch_idx;
-- At most one attribution per incident.
ALTER TABLE ATTRIBUTION ADD CONSTRAINT uq_attribution_incident_id UNIQUE (incident_id) USING INDEX TABLESPACE cyberwatch_idx;
-- The same assignment must not be recorded twice on one day.
ALTER TABLE INCIDENT_ASSIGNMENT ADD CONSTRAINT uq_incident_assignment_incident_officer_date UNIQUE (incident_id, officer_id, assigned_date) USING INDEX TABLESPACE cyberwatch_idx;

-- ---------- Check constraints ----------
-- The dataset scores run from 0 to 15.
ALTER TABLE IMPACT_LEVEL ADD CONSTRAINT ck_impact_level_impact_score CHECK (impact_score BETWEEN 0 AND 15);
-- Only the two tactics present in the dataset are allowed.
ALTER TABLE MITRE_TECHNIQUE ADD CONSTRAINT ck_mitre_technique_tactic CHECK (tactic IN ('Initial Access','Impact'));
-- Only the three roles of the Phase I process.
ALTER TABLE RESPONSE_OFFICER ADD CONSTRAINT ck_response_officer_role CHECK (role IN ('Analyst','Team Leader','Response Officer'));
-- A flag must be Y or N.
ALTER TABLE RESPONSE_OFFICER ADD CONSTRAINT ck_response_officer_is_active CHECK (is_active IN ('Y','N'));
-- Only the five workflow states are valid.
ALTER TABLE INCIDENT ADD CONSTRAINT ck_incident_status CHECK (status IN ('OPEN','ASSIGNED','IN_PROGRESS','CLOSED','ARCHIVED'));
-- A flag must be Y or N.
ALTER TABLE INCIDENT ADD CONSTRAINT ck_incident_has_disruption CHECK (has_disruption IN ('Y','N'));
-- An incident cannot end before it starts.
ALTER TABLE INCIDENT ADD CONSTRAINT ck_incident_end_date CHECK (end_date IS NULL OR start_date IS NULL OR end_date >= start_date);
-- A cost cannot be negative.
ALTER TABLE INCIDENT ADD CONSTRAINT ck_incident_economic_impact_value CHECK (economic_impact_value IS NULL OR economic_impact_value >= 0);
-- Only the two currencies present in the data.
ALTER TABLE INCIDENT ADD CONSTRAINT ck_incident_economic_impact_currency CHECK (economic_impact_currency IS NULL OR economic_impact_currency IN ('euro','dollar'));
-- An intensity cannot be negative.
ALTER TABLE INCIDENT ADD CONSTRAINT ck_incident_unweighted_intensity CHECK (unweighted_intensity IS NULL OR unweighted_intensity >= 0);
-- Positions start at 1.
ALTER TABLE INCIDENT_RECEIVER ADD CONSTRAINT ck_incident_receiver_receiver_seq CHECK (receiver_seq > 0);
-- Only the two kinds are valid.
ALTER TABLE INCIDENT_SOURCE ADD CONSTRAINT ck_incident_source_source_kind CHECK (source_kind IN ('INCIDENT','ATTRIBUTION'));
-- A flag must be Y or N.
ALTER TABLE ATTRIBUTION_INITIATOR ADD CONSTRAINT ck_attribution_initiator_is_settled CHECK (is_settled IN ('Y','N'));
-- Positions start at 1.
ALTER TABLE ATTRIBUTION_INITIATOR ADD CONSTRAINT ck_attribution_initiator_initiator_seq CHECK (initiator_seq > 0);
-- Only the two kinds exist.
ALTER TABLE GOVERNMENT_RESPONSE ADD CONSTRAINT ck_government_response_response_kind CHECK (response_kind IN ('POLITICAL','LEGAL'));
-- Only the five workflow states are valid.
ALTER TABLE RESPONSE_LOG ADD CONSTRAINT ck_response_log_status_after CHECK (status_after IS NULL OR status_after IN ('OPEN','ASSIGNED','IN_PROGRESS','CLOSED','ARCHIVED'));
-- The score is a percentage scale.
ALTER TABLE INCIDENT_PRIORITY ADD CONSTRAINT ck_incident_priority_risk_score CHECK (risk_score BETWEEN 0 AND 100);
-- Only the four levels are valid.
ALTER TABLE INCIDENT_PRIORITY ADD CONSTRAINT ck_incident_priority_priority_level CHECK (priority_level IN ('Low','Medium','High','Critical'));
-- Only the three actions are logged.
ALTER TABLE AUDIT_LOG ADD CONSTRAINT ck_audit_log_action CHECK (action IN ('INSERT','UPDATE','DELETE'));

-- ---------- Foreign keys with delete rules ----------
-- NO ACTION: A category that still has sectors must not disappear.
ALTER TABLE SECTOR ADD CONSTRAINT fk_sector_sector_category FOREIGN KEY (category_id) REFERENCES SECTOR_CATEGORY (category_id);
-- NO ACTION: A score label that incidents still use must not be removed.
ALTER TABLE INCIDENT ADD CONSTRAINT fk_incident_impact_level FOREIGN KEY (impact_score) REFERENCES IMPACT_LEVEL (impact_score);
-- CASCADE: A type link cannot exist without its incident.
ALTER TABLE INCIDENT_INCIDENT_TYPE ADD CONSTRAINT fk_incident_incident_type_incident FOREIGN KEY (incident_id) REFERENCES INCIDENT (incident_id) ON DELETE CASCADE;
-- NO ACTION: A type still used by incidents must not be removed.
ALTER TABLE INCIDENT_INCIDENT_TYPE ADD CONSTRAINT fk_incident_incident_type_type FOREIGN KEY (type_id) REFERENCES INCIDENT_TYPE (type_id);
-- CASCADE: A victim row cannot exist without its incident.
ALTER TABLE INCIDENT_RECEIVER ADD CONSTRAINT fk_incident_receiver_incident FOREIGN KEY (incident_id) REFERENCES INCIDENT (incident_id) ON DELETE CASCADE;
-- NO ACTION: History must keep the victim's country; deleting a used country is blocked.
ALTER TABLE INCIDENT_RECEIVER ADD CONSTRAINT fk_incident_receiver_country FOREIGN KEY (country_id) REFERENCES COUNTRY (country_id);
-- SET NULL: If a sector is retired the victim stays on record with an unknown sector.
ALTER TABLE INCIDENT_RECEIVER ADD CONSTRAINT fk_incident_receiver_sector FOREIGN KEY (sector_id) REFERENCES SECTOR (sector_id) ON DELETE SET NULL;
-- CASCADE: A source link is meaningless without its incident.
ALTER TABLE INCIDENT_SOURCE ADD CONSTRAINT fk_incident_source_incident FOREIGN KEY (incident_id) REFERENCES INCIDENT (incident_id) ON DELETE CASCADE;
-- CASCADE: A technique link cannot exist without its incident.
ALTER TABLE INCIDENT_MITRE ADD CONSTRAINT fk_incident_mitre_incident FOREIGN KEY (incident_id) REFERENCES INCIDENT (incident_id) ON DELETE CASCADE;
-- NO ACTION: A technique still used by incidents must not be removed.
ALTER TABLE INCIDENT_MITRE ADD CONSTRAINT fk_incident_mitre_technique FOREIGN KEY (technique_id) REFERENCES MITRE_TECHNIQUE (technique_id);
-- CASCADE: An attribution cannot exist without its incident.
ALTER TABLE ATTRIBUTION ADD CONSTRAINT fk_attribution_incident FOREIGN KEY (incident_id) REFERENCES INCIDENT (incident_id) ON DELETE CASCADE;
-- SET NULL: The attribution stays if the attributing country is removed.
ALTER TABLE ATTRIBUTION ADD CONSTRAINT fk_attribution_country FOREIGN KEY (attributing_country_id) REFERENCES COUNTRY (country_id) ON DELETE SET NULL;
-- CASCADE: An initiator link cannot exist without its attribution.
ALTER TABLE ATTRIBUTION_INITIATOR ADD CONSTRAINT fk_attribution_initiator_attribution FOREIGN KEY (attribution_id) REFERENCES ATTRIBUTION (attribution_id) ON DELETE CASCADE;
-- NO ACTION: A named attacker still in an attribution must not be removed.
ALTER TABLE ATTRIBUTION_INITIATOR ADD CONSTRAINT fk_attribution_initiator_initiator FOREIGN KEY (initiator_id) REFERENCES INITIATOR (initiator_id);
-- SET NULL: The link stays if the initiator's country is removed.
ALTER TABLE ATTRIBUTION_INITIATOR ADD CONSTRAINT fk_attribution_initiator_country FOREIGN KEY (country_id) REFERENCES COUNTRY (country_id) ON DELETE SET NULL;
-- SET NULL: The link stays if the category is removed.
ALTER TABLE ATTRIBUTION_INITIATOR ADD CONSTRAINT fk_attribution_initiator_category FOREIGN KEY (initiator_category_id) REFERENCES INITIATOR_CATEGORY (initiator_category_id) ON DELETE SET NULL;
-- CASCADE: A response record cannot exist without its incident.
ALTER TABLE GOVERNMENT_RESPONSE ADD CONSTRAINT fk_government_response_incident FOREIGN KEY (incident_id) REFERENCES INCIDENT (incident_id) ON DELETE CASCADE;
-- SET NULL: The response stays if the responding country is removed.
ALTER TABLE GOVERNMENT_RESPONSE ADD CONSTRAINT fk_government_response_country FOREIGN KEY (responding_country_id) REFERENCES COUNTRY (country_id) ON DELETE SET NULL;
-- CASCADE: An assignment cannot exist without its incident.
ALTER TABLE INCIDENT_ASSIGNMENT ADD CONSTRAINT fk_incident_assignment_incident FOREIGN KEY (incident_id) REFERENCES INCIDENT (incident_id) ON DELETE CASCADE;
-- NO ACTION: Assignment history must never be lost; deactivate officers instead of deleting.
ALTER TABLE INCIDENT_ASSIGNMENT ADD CONSTRAINT fk_incident_assignment_officer FOREIGN KEY (officer_id) REFERENCES RESPONSE_OFFICER (officer_id);
-- NO ACTION: The team leader who assigned work must stay on record.
ALTER TABLE INCIDENT_ASSIGNMENT ADD CONSTRAINT fk_incident_assignment_assigner FOREIGN KEY (assigned_by) REFERENCES RESPONSE_OFFICER (officer_id);
-- NO ACTION: Response history must never be lost: an incident with logged actions cannot be deleted.
ALTER TABLE RESPONSE_LOG ADD CONSTRAINT fk_response_log_incident FOREIGN KEY (incident_id) REFERENCES INCIDENT (incident_id);
-- NO ACTION: The officer who acted must stay on record.
ALTER TABLE RESPONSE_LOG ADD CONSTRAINT fk_response_log_officer FOREIGN KEY (officer_id) REFERENCES RESPONSE_OFFICER (officer_id);
-- CASCADE: A score is derived data; it goes with its incident.
ALTER TABLE INCIDENT_PRIORITY ADD CONSTRAINT fk_incident_priority_incident FOREIGN KEY (incident_id) REFERENCES INCIDENT (incident_id) ON DELETE CASCADE;

-- ---------- Status of every constraint ----------
COLUMN constraint_name FORMAT A45
COLUMN table_name FORMAT A25
SET LINESIZE 160 PAGESIZE 200
SELECT constraint_name, constraint_type, table_name, status, validated FROM user_constraints ORDER BY table_name, constraint_type, constraint_name;
