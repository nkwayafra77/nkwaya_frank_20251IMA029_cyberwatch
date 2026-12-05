-- ============================================================
-- Name       : Nkwaya Frank
-- Student ID : 20251IMA029
-- Group      : I
-- Project    : CyberWatch (INSY 8311, Phase VI)
-- Script     : 01_holidays_and_audit.sql
-- Purpose    : Create HOLIDAYS table and add RESULT column to AUDIT_LOG
-- ============================================================
SET DEFINE OFF
SET SERVEROUTPUT ON
SET LINESIZE 150
SET PAGESIZE 50
SPOOL C:\capstone\plsql\triggers\01_holidays_and_audit_output.txt

SELECT 'EVIDENCE: user=' || USER || ' pdb=' || SYS_CONTEXT('USERENV','CON_NAME') || ' time=' || TO_CHAR(SYSDATE,'DD-MON-YYYY HH24:MI:SS') AS evidence FROM dual;

-- 1. HOLIDAYS table (drop first so the script can run again)
BEGIN
  EXECUTE IMMEDIATE 'DROP TABLE holidays PURGE';
EXCEPTION
  WHEN OTHERS THEN NULL;
END;
/

CREATE TABLE holidays (
  holiday_id    NUMBER GENERATED ALWAYS AS IDENTITY,
  holiday_date  DATE NOT NULL,
  holiday_name  VARCHAR2(100) NOT NULL,
  CONSTRAINT pk_holidays PRIMARY KEY (holiday_id),
  CONSTRAINT uq_holidays_date UNIQUE (holiday_date),
  CONSTRAINT ck_holidays_date CHECK (holiday_date = TRUNC(holiday_date))
);

INSERT INTO holidays (holiday_date, holiday_name) VALUES (DATE '2026-12-25', 'Christmas Day');
INSERT INTO holidays (holiday_date, holiday_name) VALUES (DATE '2026-12-26', 'Boxing Day');
INSERT INTO holidays (holiday_date, holiday_name) VALUES (DATE '2027-01-01', 'New Year''s Day');
INSERT INTO holidays (holiday_date, holiday_name) VALUES (DATE '2027-01-02', 'Day after New Year');
INSERT INTO holidays (holiday_date, holiday_name) VALUES (DATE '2027-02-01', 'National Heroes Day');
INSERT INTO holidays (holiday_date, holiday_name) VALUES (DATE '2027-03-26', 'Good Friday');
INSERT INTO holidays (holiday_date, holiday_name) VALUES (DATE '2027-04-07', 'Genocide Memorial Day');
INSERT INTO holidays (holiday_date, holiday_name) VALUES (DATE '2027-05-01', 'Labour Day');
COMMIT;

-- 2. Add RESULT column to AUDIT_LOG (only if it is not there yet)
DECLARE
  v_count NUMBER;
BEGIN
  SELECT COUNT(*) INTO v_count FROM user_tab_columns
   WHERE table_name = 'AUDIT_LOG' AND column_name = 'RESULT';
  IF v_count = 0 THEN
    EXECUTE IMMEDIATE 'ALTER TABLE audit_log ADD (result VARCHAR2(10) DEFAULT ''ALLOWED'' NOT NULL)';
    EXECUTE IMMEDIATE 'ALTER TABLE audit_log ADD CONSTRAINT ck_audit_result CHECK (result IN (''ALLOWED'',''DENIED''))';
  END IF;
END;
/

-- 3. Show the result
SELECT holiday_id, TO_CHAR(holiday_date,'DY DD-MON-YYYY','NLS_DATE_LANGUAGE=ENGLISH') AS holiday_day, holiday_name FROM holidays ORDER BY holiday_date;

SELECT column_name, data_type, data_length, nullable FROM user_tab_columns WHERE table_name = 'AUDIT_LOG' ORDER BY column_id;

SELECT constraint_name, status FROM user_constraints WHERE table_name IN ('HOLIDAYS','AUDIT_LOG') ORDER BY table_name, constraint_name;

SPOOL OFF