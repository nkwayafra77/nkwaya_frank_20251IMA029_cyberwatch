-- ============================================================
-- Name       : Nkwaya Frank
-- Student ID : 20251IMA029
-- Group      : I
-- Project    : CyberWatch (cyber incident classification, risk prioritization and response tracking)
-- Script     : 01_fn_risk_score.sql
-- Purpose    : Phase V function (calculate) - risk score 0 to 100 of one incident
-- Run as     : frank_admin, already connected to the PDB
-- ============================================================
SET SQLBLANKLINES ON
SET DEFINE OFF
SET LINESIZE 150 PAGESIZE 50
SET SERVEROUTPUT ON
SPOOL C:\capstone\plsql\functions\01_fn_risk_score_output.txt
SELECT 'USER: ' || USER || ' | PDB: ' || SYS_CONTEXT('USERENV','CON_NAME') || ' | TIME: ' || TO_CHAR(SYSDATE,'YYYY-MM-DD HH24:MI:SS') AS evidence FROM dual;

CREATE OR REPLACE FUNCTION fn_risk_score (
  p_incident_id IN incident.incident_id%TYPE
) RETURN NUMBER
IS
  -- weights and limits: change them here only (design answer 3)
  c_weight_impact   CONSTANT NUMBER := 40;
  c_weight_intens   CONSTANT NUMBER := 30;
  c_weight_disrupt  CONSTANT NUMBER := 15;
  c_max_impact      CONSTANT NUMBER := 15;
  c_max_intensity   CONSTANT NUMBER := 11;
  -- breadth points for each range of affected entities
  c_pts_1_10        CONSTANT NUMBER := 3;
  c_pts_11_50       CONSTANT NUMBER := 6;
  c_pts_51_200      CONSTANT NUMBER := 9;
  c_pts_201_500     CONSTANT NUMBER := 12;
  c_pts_501_10000   CONSTANT NUMBER := 15;

  v_impact      incident.impact_score%TYPE;
  v_intensity   incident.weighted_intensity%TYPE;
  v_disruption  incident.has_disruption%TYPE;
  v_range       incident.affected_entities_range%TYPE;
  v_breadth     NUMBER;
  v_score       NUMBER;

  e_missing_input EXCEPTION;
  PRAGMA EXCEPTION_INIT(e_missing_input, -20007);
BEGIN
  IF p_incident_id IS NULL THEN
    RAISE_APPLICATION_ERROR(-20007, 'Incident id is missing');
  END IF;

  SELECT impact_score, weighted_intensity, has_disruption, affected_entities_range
    INTO v_impact, v_intensity, v_disruption, v_range
    FROM incident
   WHERE incident_id = p_incident_id;

  v_breadth := CASE TRIM(v_range)
                 WHEN '1-10'      THEN c_pts_1_10
                 WHEN '11-50'     THEN c_pts_11_50
                 WHEN '51-200'    THEN c_pts_51_200
                 WHEN '201-500'   THEN c_pts_201_500
                 WHEN '501-10000' THEN c_pts_501_10000
                 ELSE 0
               END;

  v_score := (LEAST(NVL(v_impact, 0), c_max_impact) / c_max_impact) * c_weight_impact
           + (LEAST(NVL(v_intensity, 0), c_max_intensity) / c_max_intensity) * c_weight_intens
           + CASE WHEN v_disruption = 'Y' THEN c_weight_disrupt ELSE 0 END
           + v_breadth;

  RETURN ROUND(v_score, 2);
EXCEPTION
  WHEN e_missing_input THEN
    RAISE;
  WHEN NO_DATA_FOUND THEN
    RAISE_APPLICATION_ERROR(-20001, 'Incident not found: ' || p_incident_id);
  WHEN OTHERS THEN
    RAISE_APPLICATION_ERROR(-20009, 'fn_risk_score failed: ' || SQLERRM);
END fn_risk_score;
/
SHOW ERRORS

PROMPT === Quick check: 5 incidents and their score
SELECT incident_id, impact_score, weighted_intensity, has_disruption, affected_entities_range, fn_risk_score(incident_id) AS score FROM incident WHERE ROWNUM <= 5;
PROMPT === Quick check: lowest and highest score over all incidents (must stay between 0 and 100)
SELECT MIN(fn_risk_score(incident_id)) AS min_score, MAX(fn_risk_score(incident_id)) AS max_score FROM incident;
SPOOL OFF