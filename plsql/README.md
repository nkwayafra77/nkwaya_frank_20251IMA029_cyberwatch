# CyberWatch - Phase V: PL/SQL design answers

- Name: Nkwaya Frank | Student ID: 20251IMA029 | Group: I
- Project: CyberWatch (cyber incident classification, risk prioritization and response tracking)
- PDB: i_20251ima029_frank_cyber_db | User: frank_admin
- Course: INSY 8311 Database Development with PL/SQL | Instructor: Eric Maniraguha

## What was built

| Type | Object | Task it solves |
|---|---|---|
| Function | fn_risk_score | Calculates a risk score from 0 to 100 for an incident: impact up to 40, weighted intensity up to 30, disruption 15, breadth of affected entities up to 15 |
| Function | fn_priority_level | Turns a score into a level: Low below 25, Medium below 50, High below 75, Critical from 75 |
| Function | fn_valid_status_change | Returns Y or N: the status may stay the same or move one step forward (OPEN, ASSIGNED, IN_PROGRESS, CLOSED, ARCHIVED) |
| Function | fn_officer_workload | Counts the ASSIGNED and IN_PROGRESS incidents of an officer |
| Procedure | proc_calculate_priority | Calculates and saves the priority of one incident (IN incident, OUT score, MERGE) |
| Procedure | proc_assign_incident | A Team Leader assigns an incident to an officer (IN, OUT assignment id, SAVEPOINT, limit of 5 active incidents) |
| Procedure | proc_log_response_action | Writes a response log line and moves the status (IN OUT status) |
| Procedure | proc_close_incident | Closes an incident and fills the end date (IN, OUT end date); calls proc_log_response_action |
| Package | pkg_cyberwatch | Public: recalc_all_priorities (explicit cursor cur_incidents, BULK COLLECT LIMIT 500, FORALL MERGE) and count_by_level. Private: clamp_score |

Window-function analyses (folder analytics):

| Script | Function | Business question | Decision |
|---|---|---|---|
| 01_rank_countries | RANK, RATIO_TO_REPORT | Which countries receive the most attacks and what share of the victims do they carry? | Where to focus monitoring and partner support. United States is first with 1651 victims (13.6 percent), then Russia 452 |
| 02_incidents_vs_previous_year | LAG | How many incidents start each year, higher or lower than the year before? | Plan staff and budget. Growth from 3 (2000) to 723 (2023), 700 in 2024 |
| 03_running_total | SUM OVER | How many incidents in total up to each year? | The archive passed half of its size in 2022 (46.5 percent in 2021, 57.2 percent in 2022) |
| 04_top3_per_type | ROW_NUMBER, PARTITION BY | Which 3 incidents are the most severe for each attack type? | Which incidents analysts study first. One incident can appear under several types |

## Design questions

**1. Which business problem does each procedure and function solve, and why in the database?**
The table above gives the task of each object. The rules (who may assign, which status moves are allowed, the limit of 5 active incidents) must be the same for every tool that uses CyberWatch: SQL Developer, a dashboard or an app. If the rules live in the database, no tool can bypass them, and the data stays consistent. The calculations also run next to the data, so no rows travel over the network.

**2. How does the code keep working if the data type or size of a column changes?**
Variables and parameters are anchored with %TYPE (for example incident.incident_id%TYPE, response_log.action_taken%TYPE, incident.end_date%TYPE). If a column changes, the code follows it after recompilation. The test T12 of proc_log_response_action shows the real column limit of 1000 characters (ORA-12899, actual 1001).

**3. Which values may change, and how are they kept out of the code?**
Values such as the status names, the default note text, the level limits and the limit of 5 active incidents are the values most likely to change. They are written as named constants in the declaration section (for example c_status_closed and c_default_note in proc_close_incident), not repeated inside the logic.

**4. Which Oracle errors can each subprogram raise, and what does the user see?**
NO_DATA_FOUND is caught as a predefined error, and any other unexpected error is caught by WHEN OTHERS. The expected business errors get their own user-defined code with a clear message. An unexpected error is wrapped in -20009 with the original SQLERRM.

| Code | Meaning |
|---|---|
| -20001 | Incident not found |
| -20002 | Officer not found |
| -20003 | Officer not active |
| -20004 | Assigner is not an active Team Leader |
| -20005 | Status change not allowed (or incident not OPEN) |
| -20006 | Incident already closed or archived |
| -20007 | Missing input (NULL or empty) |
| -20008 | Score out of range 0 to 100 |
| -20009 | Unexpected error (wraps SQLERRM) |
| -20010 | Officer has too many active incidents (limit 5) |
| -20011 | Officer is not assigned to the incident |
| -20012 | Unknown priority level |

**5. Where does each COMMIT happen?**
No COMMIT is inside any procedure or function. The program that calls them decides when the whole business operation is complete and then commits. This lets one caller combine several procedures into one unit. Each procedure sets its own SAVEPOINT, so on an error it undoes only its own work (ROLLBACK TO the savepoint) and then raises the error. Every test script ends with ROLLBACK, so the test data never stays in the tables.

**6. What does each window-function result tell the business?**
See the analytics table above: ranking shows where attacks concentrate, LAG shows whether the threat grows or falls, the running total shows the growth of the case history, and ROW_NUMBER with PARTITION BY gives the worklist of the most severe incidents per attack type.

**7. How is it proved that every object compiled?**
tests/90_check_compile.sql lists the objects from USER_OBJECTS and reads USER_ERRORS. Result: 14 objects VALID (8 functions, 4 procedures, 1 package, 1 package body; 4 of the functions are Phase IV loading helpers) and no rows in USER_ERRORS. Screenshot: screenshots/phase5_15_compile_check.png.

**8. Naming convention**
Procedures proc_..., functions fn_..., package pkg_..., cursor cur_..., exceptions e_..., parameters p_..., local variables v_..., constants c_.... Lower case and underscores. A convention makes the code readable in one look: the name shows the kind of object and where a value comes from, which helps the next developer and the defence.

## Package and cursor

pkg_cyberwatch groups what belongs together: recalc_all_priorities and count_by_level are public. clamp_score keeps a score between 0 and 100 and is private: a call from outside raises PLS-00302 (test K5). recalc_all_priorities handles all 3414 incidents with an explicit cursor, BULK COLLECT LIMIT 500 and FORALL MERGE. Speed test: row by row 276 hundredths of a second, bulk 146 hundredths of a second, for the same 3414 rows. Bulk processing is faster because it makes far fewer switches between the SQL and the PL/SQL engines.

## Testing

All tests and their expected-versus-actual table are in tests/README.md. Every test ends with ROLLBACK, so the data is back to its starting state (3414 OPEN incidents; INCIDENT_ASSIGNMENT, RESPONSE_LOG and INCIDENT_PRIORITY empty).