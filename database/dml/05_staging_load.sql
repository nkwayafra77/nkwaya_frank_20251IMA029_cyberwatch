-- ============================================================
-- Name        : Nkwaya Frank
-- Student ID  : 20251IMA029
-- Group       : I
-- Project     : CyberWatch (Cyber Incident Classification, Risk Prioritization and Response Tracking)
-- Course      : INSY 8311 Database Development with PL/SQL
-- ============================================================
-- Script  : 05_staging_load.sql
-- Purpose : Task 7 - create the staging table (all columns text) for the raw EuRepoC file
-- Run as  : frank_admin connected to the PDB
-- Load    : the data is loaded by SQL*Loader with 05_staging_load.ctl (see the command below).
--
-- Notes:
--  * Every column is text so that no row is rejected during the load. Cleaning is done in 06_clean.sql.
--  * Seven columns hold more than 4,000 bytes in the raw file, so they are CLOB.
--  * The raw file has two columns named initiator_country and two named initiator_category.
--    The second pair is called initiator_country_2 and initiator_category_2 here.
--
-- SQL*Loader command (run in a Windows Command Prompt, not in SQL*Plus):
--   C:\oracle\homes\OraDB21Home1\bin\sqlldr.exe userid=frank_admin/<your_password>@localhost:1521/i_20251ima029_frank_cyber_db control=C:\capstone\dml\05_staging_load.ctl log=C:\capstone\dml\05_staging_load.log

CONNECT frank_admin/<your_password>@localhost:1521/i_20251ima029_frank_cyber_db

CREATE TABLE stg_eurepoc (
  incident_id VARCHAR2(4000),
  name VARCHAR2(4000),
  description CLOB,
  start_date VARCHAR2(4000),
  end_date VARCHAR2(4000),
  inclusion_criterion VARCHAR2(4000),
  inclusion_criterion_subcode VARCHAR2(4000),
  source_disclosure VARCHAR2(4000),
  incident_type VARCHAR2(4000),
  receiver_name CLOB,
  receiver_country CLOB,
  receiver_country_alpha_2_code VARCHAR2(4000),
  receiver_regions CLOB,
  receiver_category CLOB,
  receiver_subcategory CLOB,
  initiator_name VARCHAR2(4000),
  initiator_country VARCHAR2(4000),
  initiator_alpha_2 VARCHAR2(4000),
  initiator_category VARCHAR2(4000),
  initiator_subcategory VARCHAR2(4000),
  number_attributions VARCHAR2(4000),
  attribution_id VARCHAR2(4000),
  attribution_date VARCHAR2(4000),
  attribution_type VARCHAR2(4000),
  attribution_basis VARCHAR2(4000),
  attributing_actor VARCHAR2(4000),
  attributing_company VARCHAR2(4000),
  attributing_country VARCHAR2(4000),
  settled_initiator VARCHAR2(4000),
  initiator_country_2 VARCHAR2(4000),
  initiator_category_2 VARCHAR2(4000),
  attribution_source_url VARCHAR2(4000),
  cyber_conflict_issue VARCHAR2(4000),
  offline_conflict_issue VARCHAR2(4000),
  offline_conflict_name VARCHAR2(4000),
  offline_conflict_intensity VARCHAR2(4000),
  offline_conflict_intensity_subcode VARCHAR2(4000),
  number_political_responses VARCHAR2(4000),
  political_response_date VARCHAR2(4000),
  political_response_type VARCHAR2(4000),
  political_response_subtype VARCHAR2(4000),
  political_response_responding_country VARCHAR2(4000),
  political_response_responding_actor VARCHAR2(4000),
  zero_days VARCHAR2(4000),
  zero_days_subcode VARCHAR2(4000),
  mitre_initial_access VARCHAR2(4000),
  mitre_impact VARCHAR2(4000),
  user_interaction VARCHAR2(4000),
  has_disruption VARCHAR2(4000),
  data_theft VARCHAR2(4000),
  disruption VARCHAR2(4000),
  hijacking VARCHAR2(4000),
  physical_effects_spatial VARCHAR2(4000),
  physical_effects_temporal VARCHAR2(4000),
  unweighted_intensity VARCHAR2(4000),
  target_multiplier VARCHAR2(4000),
  weighted_intensity VARCHAR2(4000),
  impact_indicator_label VARCHAR2(4000),
  impact_indicator_score VARCHAR2(4000),
  functional_impact VARCHAR2(4000),
  intelligence_impact VARCHAR2(4000),
  affected_entities VARCHAR2(4000),
  affected_entities_value VARCHAR2(4000),
  affected_third_countries VARCHAR2(4000),
  affected_third_countries_value VARCHAR2(4000),
  economic_impact VARCHAR2(4000),
  economic_impact_value VARCHAR2(4000),
  economic_impact_currency VARCHAR2(4000),
  state_responsibility_actor VARCHAR2(4000),
  il_breach_indicator VARCHAR2(4000),
  il_breach_indicator_subcode VARCHAR2(4000),
  evidence_for_sanctions_indicator VARCHAR2(4000),
  number_legal_responses VARCHAR2(4000),
  legal_response_date VARCHAR2(4000),
  legal_response_type VARCHAR2(4000),
  legal_response_subtype VARCHAR2(4000),
  legal_response_responding_country VARCHAR2(4000),
  legal_response_responding_actor VARCHAR2(4000),
  attribution_legal_reference VARCHAR2(4000),
  attribution_legal_reference_subcode VARCHAR2(4000),
  response_indicator VARCHAR2(4000),
  casualties VARCHAR2(4000),
  source_url CLOB,
  added_to_db VARCHAR2(4000),
  updated_at VARCHAR2(4000)
) TABLESPACE cyberwatch_data;

SELECT COUNT(*) AS rows_in_staging FROM stg_eurepoc;
