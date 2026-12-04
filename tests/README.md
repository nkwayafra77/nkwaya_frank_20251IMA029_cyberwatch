# CyberWatch - Phase V test record

- Name: Nkwaya Frank | Student ID: 20251IMA029 | Group: I
- Project: CyberWatch (cyber incident classification, risk prioritization and response tracking)
- PDB: i_20251ima029_frank_cyber_db | User: frank_admin
- Course: INSY 8311 Database Development with PL/SQL

Every test below was run on my own PDB. The full text of each run is in the `*_output.txt` file named in the first column. Every test script ends with ROLLBACK, so the data is back to its starting state (INCIDENT 3414 rows all OPEN; INCIDENT_ASSIGNMENT, RESPONSE_LOG and INCIDENT_PRIORITY empty).

Result: PASS means the actual result is the same as the expected result. An ORA-200xx error is the expected result for an invalid input.

## 1. Functions

| No. | Subprogram (output file) | Input | Expected | Actual | Result |
|---|---|---|---|---|---|
| F1.1 | fn_risk_score (01_fn_risk_score_output.txt) | incident 179 (normal) | score 5.45 | 5.45 | PASS |
| F1.2 | fn_risk_score | all incidents (boundary) | every score between 0 and 100 | min 0, max 81.03 | PASS |
| F2.1 | fn_priority_level (02_fn_priority_level_output.txt) | score 0 | Low | Low | PASS |
| F2.2 | fn_priority_level | score 24.99 | Low | Low | PASS |
| F2.3 | fn_priority_level | score 25 | Medium | Medium | PASS |
| F2.4 | fn_priority_level | score 49.99 | Medium | Medium | PASS |
| F2.5 | fn_priority_level | score 50 | High | High | PASS |
| F2.6 | fn_priority_level | score 74.99 | High | High | PASS |
| F2.7 | fn_priority_level | score 75 | Critical | Critical | PASS |
| F2.8 | fn_priority_level | score 100 | Critical | Critical | PASS |
| F2.9 | fn_priority_level | score -1 (invalid) | ORA-20008 | ORA-20008 Score out of range 0 to 100: -1 | PASS |
| F2.10 | fn_priority_level | score 101 (invalid) | ORA-20008 | ORA-20008 Score out of range 0 to 100: 101 | PASS |
| F2.11 | fn_priority_level | score NULL (invalid) | ORA-20007 | ORA-20007 Score is missing | PASS |
| F2.12 | fn_priority_level | all 3414 incidents | Low 1854, Medium 1230, High 329, Critical 1 | same numbers | PASS |
| F3.1 | fn_valid_status_change (03_fn_valid_status_change_output.txt) | OPEN to ASSIGNED, ASSIGNED to IN_PROGRESS, IN_PROGRESS to CLOSED, CLOSED to ARCHIVED | Y | Y | PASS |
| F3.2 | fn_valid_status_change | IN_PROGRESS to IN_PROGRESS (edge: same status) | Y | Y | PASS |
| F3.3 | fn_valid_status_change | open to assigned (edge: lower case) | Y | Y | PASS |
| F3.4 | fn_valid_status_change | OPEN to CLOSED, OPEN to ARCHIVED, CLOSED to OPEN, ARCHIVED to OPEN, ASSIGNED to OPEN | N | N | PASS |
| F3.5 | fn_valid_status_change | OPEN to DELETED (unknown status) | N | N | PASS |
| F3.6 | fn_valid_status_change | NULL to OPEN, OPEN to NULL (invalid) | ORA-20007 | ORA-20007 Status value is missing | PASS |
| F3.7 | fn_valid_status_change | called inside a SELECT | Y and N | Y and N | PASS |
| F4.1 | fn_officer_workload (04_fn_officer_workload_output.txt) | officers 13 to 18, no assignments yet | 0 each | 0 each | PASS |
| F4.2 | fn_officer_workload | officer 99999 (invalid) | ORA-20002 | ORA-20002 Officer not found: 99999 | PASS |
| F4.3 | fn_officer_workload | officer NULL (invalid) | ORA-20007 | ORA-20007 Officer id is missing | PASS |
| F4.4 | fn_officer_workload | one temporary assignment for officer 13 | 1 inside, 0 after ROLLBACK | 1, then 0 | PASS |

## 2. Procedures

| No. | Subprogram (output file) | Input | Expected | Actual | Result |
|---|---|---|---|---|---|
| P1.1 | proc_calculate_priority (01_proc_calculate_priority_output.txt) | incident 179 (normal) | score 5.45, level Low | 5.45, Low | PASS |
| P1.2 | proc_calculate_priority | incident 179 again | still 1 row (updated, not duplicated) | 1 row | PASS |
| P1.3 | proc_calculate_priority | incident 3137 and incident 1820 (edge) | 81.03 Critical and 0 Low | 81.03 Critical and 0 Low | PASS |
| P1.4 | proc_calculate_priority | incident 99999 (invalid) | ORA-20001, nothing saved | ORA-20001, rows 3 before and 3 after | PASS |
| P1.5 | proc_calculate_priority | incident NULL (invalid) | ORA-20007, nothing saved | ORA-20007 Incident id is missing | PASS |
| P2.1 | proc_assign_incident (02_proc_assign_incident_output.txt) | Team Leader 15 assigns incident 4025 to officer 13 | assignment row, status ASSIGNED, log row | all three created | PASS |
| P2.2 | proc_assign_incident | incident already assigned (edge) | ORA-20005 | ORA-20005 Only an OPEN incident can be assigned | PASS |
| P2.3 | proc_assign_incident | officer 14 not active (invalid) | ORA-20003 | ORA-20003 Officer 14 is not active | PASS |
| P2.4 | proc_assign_incident | assigner is an Analyst (invalid) | ORA-20004 | ORA-20004 Only an active Team Leader can assign incidents | PASS |
| P2.5 | proc_assign_incident | incident 99999, officer 99999, NULL incident (invalid) | ORA-20001, ORA-20002, ORA-20007 | same three codes | PASS |
| P2.6 | proc_assign_incident | closed incident 3 (invalid) | ORA-20006 | ORA-20006 Incident 3 is already CLOSED | PASS |
| P2.7 | proc_assign_incident | 6 incidents to officer 16, limit is 5 (part-way failure) | 6th refused with ORA-20010, 5 assignments kept, incident 9 back to OPEN, 0 log rows for it | exactly that | PASS |
| P3.1 | proc_log_response_action (03_proc_log_response_action_output.txt) | move to IN_PROGRESS (normal) | OUT status IN_PROGRESS | IN_PROGRESS | PASS |
| P3.2 | proc_log_response_action | NULL status (keep status) | OUT status IN_PROGRESS | IN_PROGRESS | PASS |
| P3.3 | proc_log_response_action | jump to ARCHIVED, step back to OPEN, status DELETED | ORA-20005 each time | ORA-20005 three times | PASS |
| P3.4 | proc_log_response_action | officer 16 not assigned | ORA-20011 | ORA-20011 | PASS |
| P3.5 | proc_log_response_action | officer 14 not active | ORA-20003 | ORA-20003 | PASS |
| P3.6 | proc_log_response_action | incident 99999, officer 99999 | ORA-20001, ORA-20002 | ORA-20001, ORA-20002 | PASS |
| P3.7 | proc_log_response_action | NULL incident, empty action text | ORA-20007 | ORA-20007 twice | PASS |
| P3.8 | proc_log_response_action | action text of 1001 characters (OTHERS branch) | ORA-20009 wrapping ORA-12899 | ORA-20009 with ORA-12899 (actual 1001, maximum 1000) | PASS |
| P3.9 | proc_log_response_action | log rows after all tests | only T1 and T2 saved (3 rows with the assignment) | 3 rows, status IN_PROGRESS | PASS |
| P3.10 | proc_log_response_action | closed incident (edge) | ORA-20006 | ORA-20006 Incident 4025 is already CLOSED | PASS |
| P4.1 | proc_close_incident (04_proc_close_incident_output.txt) | close incident 4025 with a note (normal) | OK, end date returned | OK, end date 2024-11-05 | PASS |
| P4.2 | proc_close_incident | close incident 4 with NULL note | default text "Incident closed", end date unchanged | text correct, end date 2000-05-20 before and after | PASS |
| P4.3 | proc_close_incident | close the same incident again | ORA-20006 | ORA-20006 | PASS |
| P4.4 | proc_close_incident | incident 2 only ASSIGNED | ORA-20005 | ORA-20005 ASSIGNED to CLOSED | PASS |
| P4.5 | proc_close_incident | officer 16 not assigned | ORA-20011 | ORA-20011 | PASS |
| P4.6 | proc_close_incident | NULL incident, incident 99999, officer 99999 | ORA-20007, ORA-20001, ORA-20002 | same three codes | PASS |
| P4.7 | proc_close_incident (tests/91_test_close_null_end_date_output.txt) | incident 2, end_date empty, path OPEN, ASSIGNED, IN_PROGRESS, CLOSED | end_date filled with today, never before start_date, status CLOSED, ROLLBACK restores the data | RESULT: PASS | PASS |

## 3. Package pkg_cyberwatch

| No. | Subprogram (output file) | Input | Expected | Actual | Result |
|---|---|---|---|---|---|
| K1 | recalc_all_priorities (02_pkg_cyberwatch_body_output.txt) | speed: row by row against bulk (3414 rows) | bulk is faster | row by row 276, bulk 146 hundredths of a second | PASS |
| K2 | recalc_all_priorities and count_by_level | recalculate all incidents (normal) | 3414 rows; Low 1854, Medium 1230, High 329, Critical 1 | same numbers, min 0, max 81.03 | PASS |
| K3 | recalc_all_priorities | run a second time (edge) | still 3414 rows | 3414 rows | PASS |
| K4 | count_by_level | level Urgent, level NULL (invalid) | ORA-20012, ORA-20007 | ORA-20012 Unknown priority level: Urgent, ORA-20007 | PASS |
| K5 | clamp_score (private) | call it from outside the package | PLS-00302 | PLS-00302 component CLAMP_SCORE must be declared | PASS |

## 4. Proof that a failed transaction leaves the data unchanged

- P2.7: the 6th assignment fails after the first changes, and the data goes back to the state before that call (officer 16 keeps 5, incident 9 is OPEN, no log row).
- P1.4, P3.x and P4.x: every refused case saves nothing (row counts checked).
- Every test script ends with ROLLBACK: INCIDENT_ASSIGNMENT 0, RESPONSE_LOG 0, INCIDENT_OPEN 3414.

## 5. Compile proof

`90_check_compile_output.txt`: 14 objects VALID (8 functions, 4 procedures, 1 package, 1 package body; 4 of the functions are Phase IV loading helpers) and USER_ERRORS has no rows.