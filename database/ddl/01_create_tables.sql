-- ============================================================
-- Name        : Nkwaya Frank
-- Student ID  : 20251IMA029
-- Group       : I
-- Project     : CyberWatch (Cyber Incident Classification, Risk Prioritization and Response Tracking)
-- Course      : INSY 8311 Database Development with PL/SQL
-- ============================================================
-- Script  : 01_create_tables.sql
-- Purpose : Task 3 - sequences and tables (parents first) in the cyberwatch_data tablespace
-- Run as  : frank_admin connected to the PDB
-- Note    : primary keys, unique, check and foreign keys are added in 02_constraints.sql.
--           NOT NULL constraints are named here (nn_<table>_<column>) so no SYS_C names appear.

CONNECT frank_admin/<your_password>@localhost:1521/i_20251ima029_frank_cyber_db
SET ECHO ON
SET SERVEROUTPUT ON

-- ---------- Sequences (surrogate keys) ----------
CREATE SEQUENCE seq_country START WITH 1 INCREMENT BY 1 NOCACHE;
CREATE SEQUENCE seq_sector_category START WITH 1 INCREMENT BY 1 NOCACHE;
CREATE SEQUENCE seq_sector START WITH 1 INCREMENT BY 1 NOCACHE;
CREATE SEQUENCE seq_incident_type START WITH 1 INCREMENT BY 1 NOCACHE;
CREATE SEQUENCE seq_initiator_category START WITH 1 INCREMENT BY 1 NOCACHE;
CREATE SEQUENCE seq_mitre_technique START WITH 1 INCREMENT BY 1 NOCACHE;
CREATE SEQUENCE seq_initiator START WITH 1 INCREMENT BY 1 NOCACHE;
CREATE SEQUENCE seq_response_officer START WITH 1 INCREMENT BY 1 NOCACHE;
CREATE SEQUENCE seq_incident_source START WITH 1 INCREMENT BY 1 NOCACHE;
CREATE SEQUENCE seq_government_response START WITH 1 INCREMENT BY 1 NOCACHE;
CREATE SEQUENCE seq_incident_assignment START WITH 1 INCREMENT BY 1 NOCACHE;
CREATE SEQUENCE seq_response_log START WITH 1 INCREMENT BY 1 NOCACHE;
CREATE SEQUENCE seq_audit_log START WITH 1 INCREMENT BY 1 NOCACHE;

-- ---------- Tables (parents first) ----------
CREATE TABLE COUNTRY (
  country_id NUMBER(10) DEFAULT seq_country.NEXTVAL,
  country_name VARCHAR2(120) CONSTRAINT nn_country_country_name NOT NULL,
  country_code VARCHAR2(10)
) TABLESPACE cyberwatch_data;

CREATE TABLE SECTOR_CATEGORY (
  category_id NUMBER(10) DEFAULT seq_sector_category.NEXTVAL,
  category_name VARCHAR2(150) CONSTRAINT nn_sector_category_category_name NOT NULL
) TABLESPACE cyberwatch_data;

CREATE TABLE SECTOR (
  sector_id NUMBER(10) DEFAULT seq_sector.NEXTVAL,
  category_id NUMBER(10) CONSTRAINT nn_sector_category_id NOT NULL,
  subcategory_name VARCHAR2(100) CONSTRAINT nn_sector_subcategory_name NOT NULL
) TABLESPACE cyberwatch_data;

CREATE TABLE INCIDENT_TYPE (
  type_id NUMBER(10) DEFAULT seq_incident_type.NEXTVAL,
  type_name VARCHAR2(50) CONSTRAINT nn_incident_type_type_name NOT NULL
) TABLESPACE cyberwatch_data;

CREATE TABLE INITIATOR_CATEGORY (
  initiator_category_id NUMBER(10) DEFAULT seq_initiator_category.NEXTVAL,
  category_name VARCHAR2(50) CONSTRAINT nn_initiator_category_category_name NOT NULL
) TABLESPACE cyberwatch_data;

CREATE TABLE IMPACT_LEVEL (
  impact_score NUMBER(2),
  impact_label VARCHAR2(20) CONSTRAINT nn_impact_level_impact_label NOT NULL
) TABLESPACE cyberwatch_data;

CREATE TABLE MITRE_TECHNIQUE (
  technique_id NUMBER(10) DEFAULT seq_mitre_technique.NEXTVAL,
  technique_name VARCHAR2(100) CONSTRAINT nn_mitre_technique_technique_name NOT NULL,
  tactic VARCHAR2(20) CONSTRAINT nn_mitre_technique_tactic NOT NULL
) TABLESPACE cyberwatch_data;

CREATE TABLE INITIATOR (
  initiator_id NUMBER(10) DEFAULT seq_initiator.NEXTVAL,
  initiator_name VARCHAR2(400) CONSTRAINT nn_initiator_initiator_name NOT NULL
) TABLESPACE cyberwatch_data;

CREATE TABLE RESPONSE_OFFICER (
  officer_id NUMBER(10) DEFAULT seq_response_officer.NEXTVAL,
  officer_name VARCHAR2(100) CONSTRAINT nn_response_officer_officer_name NOT NULL,
  role VARCHAR2(30) CONSTRAINT nn_response_officer_role NOT NULL,
  is_active CHAR(1) DEFAULT 'Y' CONSTRAINT nn_response_officer_is_active NOT NULL
) TABLESPACE cyberwatch_data;

CREATE TABLE INCIDENT (
  incident_id NUMBER(10),
  incident_name VARCHAR2(400) CONSTRAINT nn_incident_incident_name NOT NULL,
  description CLOB,
  start_date DATE,
  end_date DATE,
  impact_score NUMBER(2) DEFAULT 0 CONSTRAINT nn_incident_impact_score NOT NULL,
  unweighted_intensity NUMBER(2),
  weighted_intensity NUMBER(5,1),
  functional_impact VARCHAR2(50),
  has_disruption CHAR(1) DEFAULT 'N' CONSTRAINT nn_incident_has_disruption NOT NULL,
  data_theft VARCHAR2(150),
  affected_entities_range VARCHAR2(20),
  economic_impact_value NUMBER(15,2),
  economic_impact_currency VARCHAR2(10),
  added_to_db DATE,
  updated_at DATE,
  status VARCHAR2(20) DEFAULT 'OPEN' CONSTRAINT nn_incident_status NOT NULL
) TABLESPACE cyberwatch_data;

CREATE TABLE INCIDENT_INCIDENT_TYPE (
  incident_id NUMBER(10),
  type_id NUMBER(10)
) TABLESPACE cyberwatch_data;

CREATE TABLE INCIDENT_RECEIVER (
  incident_id NUMBER(10),
  receiver_seq NUMBER(5),
  receiver_name VARCHAR2(300) CONSTRAINT nn_incident_receiver_receiver_name NOT NULL,
  country_id NUMBER(10),
  sector_id NUMBER(10)
) TABLESPACE cyberwatch_data;

CREATE TABLE INCIDENT_SOURCE (
  source_id NUMBER(10) DEFAULT seq_incident_source.NEXTVAL,
  incident_id NUMBER(10) CONSTRAINT nn_incident_source_incident_id NOT NULL,
  source_url VARCHAR2(2500) CONSTRAINT nn_incident_source_source_url NOT NULL,
  source_kind VARCHAR2(10) DEFAULT 'INCIDENT' CONSTRAINT nn_incident_source_source_kind NOT NULL
) TABLESPACE cyberwatch_data;

CREATE TABLE INCIDENT_MITRE (
  incident_id NUMBER(10),
  technique_id NUMBER(10)
) TABLESPACE cyberwatch_data;

CREATE TABLE ATTRIBUTION (
  attribution_id NUMBER(10),
  incident_id NUMBER(10) CONSTRAINT nn_attribution_incident_id NOT NULL,
  attribution_date DATE,
  attribution_type VARCHAR2(200),
  attribution_basis VARCHAR2(100),
  attributing_actor VARCHAR2(300),
  attributing_company VARCHAR2(100),
  attributing_country_id NUMBER(10)
) TABLESPACE cyberwatch_data;

CREATE TABLE ATTRIBUTION_INITIATOR (
  attribution_id NUMBER(10),
  initiator_seq NUMBER(3),
  initiator_id NUMBER(10) CONSTRAINT nn_attribution_initiator_initiator_id NOT NULL,
  country_id NUMBER(10),
  initiator_category_id NUMBER(10),
  is_settled CHAR(1)
) TABLESPACE cyberwatch_data;

CREATE TABLE GOVERNMENT_RESPONSE (
  response_id NUMBER(10) DEFAULT seq_government_response.NEXTVAL,
  incident_id NUMBER(10) CONSTRAINT nn_government_response_incident_id NOT NULL,
  response_kind VARCHAR2(10) CONSTRAINT nn_government_response_response_kind NOT NULL,
  response_date DATE,
  response_type VARCHAR2(100),
  response_subtype VARCHAR2(150),
  responding_country_id NUMBER(10),
  responding_actor VARCHAR2(300)
) TABLESPACE cyberwatch_data;

CREATE TABLE INCIDENT_ASSIGNMENT (
  assignment_id NUMBER(10) DEFAULT seq_incident_assignment.NEXTVAL,
  incident_id NUMBER(10) CONSTRAINT nn_incident_assignment_incident_id NOT NULL,
  officer_id NUMBER(10) CONSTRAINT nn_incident_assignment_officer_id NOT NULL,
  assigned_by NUMBER(10) CONSTRAINT nn_incident_assignment_assigned_by NOT NULL,
  assigned_date DATE DEFAULT SYSDATE CONSTRAINT nn_incident_assignment_assigned_date NOT NULL
) TABLESPACE cyberwatch_data;

CREATE TABLE RESPONSE_LOG (
  log_id NUMBER(10) DEFAULT seq_response_log.NEXTVAL,
  incident_id NUMBER(10) CONSTRAINT nn_response_log_incident_id NOT NULL,
  officer_id NUMBER(10) CONSTRAINT nn_response_log_officer_id NOT NULL,
  action_taken VARCHAR2(1000) CONSTRAINT nn_response_log_action_taken NOT NULL,
  action_date DATE DEFAULT SYSDATE CONSTRAINT nn_response_log_action_date NOT NULL,
  status_after VARCHAR2(20)
) TABLESPACE cyberwatch_data;

CREATE TABLE INCIDENT_PRIORITY (
  incident_id NUMBER(10),
  risk_score NUMBER(5,2) CONSTRAINT nn_incident_priority_risk_score NOT NULL,
  priority_level VARCHAR2(10) CONSTRAINT nn_incident_priority_priority_level NOT NULL,
  calculated_at DATE DEFAULT SYSDATE CONSTRAINT nn_incident_priority_calculated_at NOT NULL
) TABLESPACE cyberwatch_data;

CREATE TABLE AUDIT_LOG (
  audit_id NUMBER(10) DEFAULT seq_audit_log.NEXTVAL,
  table_name VARCHAR2(50) CONSTRAINT nn_audit_log_table_name NOT NULL,
  record_id VARCHAR2(100) CONSTRAINT nn_audit_log_record_id NOT NULL,
  action VARCHAR2(10) CONSTRAINT nn_audit_log_action NOT NULL,
  old_value VARCHAR2(4000),
  new_value VARCHAR2(4000),
  changed_by VARCHAR2(50) DEFAULT USER CONSTRAINT nn_audit_log_changed_by NOT NULL,
  changed_at TIMESTAMP DEFAULT SYSTIMESTAMP CONSTRAINT nn_audit_log_changed_at NOT NULL
) TABLESPACE cyberwatch_data;

-- ---------- Cleanup (uncomment ONLY to reset and re-run) ----------
-- DROP TABLE AUDIT_LOG CASCADE CONSTRAINTS PURGE;
-- DROP TABLE INCIDENT_PRIORITY CASCADE CONSTRAINTS PURGE;
-- DROP TABLE RESPONSE_LOG CASCADE CONSTRAINTS PURGE;
-- DROP TABLE INCIDENT_ASSIGNMENT CASCADE CONSTRAINTS PURGE;
-- DROP TABLE GOVERNMENT_RESPONSE CASCADE CONSTRAINTS PURGE;
-- DROP TABLE ATTRIBUTION_INITIATOR CASCADE CONSTRAINTS PURGE;
-- DROP TABLE ATTRIBUTION CASCADE CONSTRAINTS PURGE;
-- DROP TABLE INCIDENT_MITRE CASCADE CONSTRAINTS PURGE;
-- DROP TABLE INCIDENT_SOURCE CASCADE CONSTRAINTS PURGE;
-- DROP TABLE INCIDENT_RECEIVER CASCADE CONSTRAINTS PURGE;
-- DROP TABLE INCIDENT_INCIDENT_TYPE CASCADE CONSTRAINTS PURGE;
-- DROP TABLE INCIDENT CASCADE CONSTRAINTS PURGE;
-- DROP TABLE RESPONSE_OFFICER CASCADE CONSTRAINTS PURGE;
-- DROP TABLE INITIATOR CASCADE CONSTRAINTS PURGE;
-- DROP TABLE MITRE_TECHNIQUE CASCADE CONSTRAINTS PURGE;
-- DROP TABLE IMPACT_LEVEL CASCADE CONSTRAINTS PURGE;
-- DROP TABLE INITIATOR_CATEGORY CASCADE CONSTRAINTS PURGE;
-- DROP TABLE INCIDENT_TYPE CASCADE CONSTRAINTS PURGE;
-- DROP TABLE SECTOR CASCADE CONSTRAINTS PURGE;
-- DROP TABLE SECTOR_CATEGORY CASCADE CONSTRAINTS PURGE;
-- DROP TABLE COUNTRY CASCADE CONSTRAINTS PURGE;
-- DROP SEQUENCE seq_country;
-- DROP SEQUENCE seq_sector_category;
-- DROP SEQUENCE seq_sector;
-- DROP SEQUENCE seq_incident_type;
-- DROP SEQUENCE seq_initiator_category;
-- DROP SEQUENCE seq_mitre_technique;
-- DROP SEQUENCE seq_initiator;
-- DROP SEQUENCE seq_response_officer;
-- DROP SEQUENCE seq_incident_source;
-- DROP SEQUENCE seq_government_response;
-- DROP SEQUENCE seq_incident_assignment;
-- DROP SEQUENCE seq_response_log;
-- DROP SEQUENCE seq_audit_log;

SELECT table_name FROM user_tables ORDER BY table_name;
