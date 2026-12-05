-- ============================================================
-- Name       : Nkwaya Frank
-- Student ID : 20251IMA029
-- Group      : I
-- Project    : CyberWatch (INSY 8311, Phase VI)
-- Script     : 02_pkg_rule_control.sql
-- Purpose    : Weekday / holiday check function with a test date
-- ============================================================
SET DEFINE OFF
SET SERVEROUTPUT ON
SET LINESIZE 150
SET PAGESIZE 50
SPOOL C:\capstone\plsql\triggers\02_pkg_rule_control_output.txt

SELECT 'EVIDENCE: user=' || USER || ' pdb=' || SYS_CONTEXT('USERENV','CON_NAME') || ' time=' || TO_CHAR(SYSDATE,'DD-MON-YYYY HH24:MI:SS') AS evidence FROM dual;

CREATE OR REPLACE PACKAGE pkg_rule_control AS
  -- Returns 'HOLIDAY', 'WEEKDAY' or 'OK' for the given date (default: today)
  FUNCTION fn_check_day (p_date IN DATE DEFAULT NULL) RETURN VARCHAR2;
  -- Number of holidays in the month after the given date (default: today)
  FUNCTION fn_upcoming_holidays (p_date IN DATE DEFAULT NULL) RETURN NUMBER;
  -- Testing only: pretend that today is this date, in this session only
  PROCEDURE set_test_date (p_date IN DATE);
  PROCEDURE clear_test_date;
END pkg_rule_control;
/

CREATE OR REPLACE PACKAGE BODY pkg_rule_control AS
  g_test_date DATE := NULL;

  -- Private: the date the rule must use
  FUNCTION get_day (p_date IN DATE) RETURN DATE IS
  BEGIN
    RETURN TRUNC(NVL(p_date, NVL(g_test_date, SYSDATE)));
  END get_day;

  FUNCTION fn_check_day (p_date IN DATE DEFAULT NULL) RETURN VARCHAR2 IS
    v_day   DATE := get_day(p_date);
    v_count NUMBER;
    v_dow   NUMBER;
  BEGIN
    SELECT COUNT(*) INTO v_count FROM holidays WHERE holiday_date = v_day;
    IF v_count > 0 THEN
      RETURN 'HOLIDAY';
    END IF;
    -- 0 = Monday ... 6 = Sunday (does not depend on NLS settings)
    v_dow := v_day - TRUNC(v_day, 'IW');
    IF v_dow <= 4 THEN
      RETURN 'WEEKDAY';
    END IF;
    RETURN 'OK';
  END fn_check_day;

  FUNCTION fn_upcoming_holidays (p_date IN DATE DEFAULT NULL) RETURN NUMBER IS
    v_day   DATE := get_day(p_date);
    v_start DATE := ADD_MONTHS(TRUNC(v_day, 'MM'), 1);
    v_end   DATE := LAST_DAY(ADD_MONTHS(v_day, 1));
    v_count NUMBER;
  BEGIN
    SELECT COUNT(*) INTO v_count FROM holidays
     WHERE holiday_date BETWEEN v_start AND v_end;
    RETURN v_count;
  END fn_upcoming_holidays;

  PROCEDURE set_test_date (p_date IN DATE) IS
  BEGIN
    g_test_date := TRUNC(p_date);
  END set_test_date;

  PROCEDURE clear_test_date IS
  BEGIN
    g_test_date := NULL;
  END clear_test_date;
END pkg_rule_control;
/

SHOW ERRORS

-- Tests: expected results are in the comments
SELECT TO_DATE('2026-12-04','YYYY-MM-DD') AS test_date, pkg_rule_control.fn_check_day(DATE '2026-12-04') AS result, 'Friday, expected WEEKDAY' AS expected FROM dual
UNION ALL SELECT DATE '2026-12-05', pkg_rule_control.fn_check_day(DATE '2026-12-05'), 'Saturday, expected OK' FROM dual
UNION ALL SELECT DATE '2026-12-06', pkg_rule_control.fn_check_day(DATE '2026-12-06'), 'Sunday, expected OK' FROM dual
UNION ALL SELECT DATE '2026-12-07', pkg_rule_control.fn_check_day(DATE '2026-12-07'), 'Monday, expected WEEKDAY' FROM dual
UNION ALL SELECT DATE '2026-12-26', pkg_rule_control.fn_check_day(DATE '2026-12-26'), 'Saturday holiday, expected HOLIDAY' FROM dual
UNION ALL SELECT DATE '2026-12-25', pkg_rule_control.fn_check_day(DATE '2026-12-25'), 'Friday holiday, expected HOLIDAY' FROM dual;

SELECT 'Dec 10 2026' AS from_date, pkg_rule_control.fn_upcoming_holidays(DATE '2026-12-10') AS holidays_next_month, 'expected 2 (Jan 2027)' AS expected FROM dual
UNION ALL SELECT 'Nov 20 2026', pkg_rule_control.fn_upcoming_holidays(DATE '2026-11-20'), 'expected 2 (Dec 2026)' FROM dual
UNION ALL SELECT 'Jan 15 2027', pkg_rule_control.fn_upcoming_holidays(DATE '2027-01-15'), 'expected 1 (Feb 2027)' FROM dual;

-- Test date: pretend today is Saturday 05-DEC-2026
EXEC pkg_rule_control.set_test_date(DATE '2026-12-05')
SELECT 'with test date 05-DEC-2026' AS note, pkg_rule_control.fn_check_day AS result FROM dual;
EXEC pkg_rule_control.clear_test_date
SELECT 'test date cleared (real today)' AS note, pkg_rule_control.fn_check_day AS result FROM dual;

SELECT object_name, object_type, status FROM user_objects WHERE object_name = 'PKG_RULE_CONTROL' ORDER BY object_type;

SPOOL OFF