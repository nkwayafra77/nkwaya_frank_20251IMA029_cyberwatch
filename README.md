
# CyberWatch: Cyber Incident Classification, Risk Prioritization and Response Tracking System

## 1. Student Information

- **Student Name:** Nkwaya Frank
- **Student ID:** 20251IMA029
- **Institution:** Adventist University of Central Africa (AUCA)
- **Course:** Database Development with PL/SQL
- **Academic Year:** 2026–2027

## 2. Problem Statement

Cybersecurity incidents such as phishing, ransomware and data breaches affect organizations and important services around the world. However, organizing incident information, understanding the types of attacks, assessing their severity and tracking response activities can be challenging without a structured database system.

CyberWatch aims to address this problem by providing a centralized system for recording, classifying, analyzing and prioritizing publicly reported cybersecurity incidents.

## 3. Project Objectives

The main objectives of CyberWatch are:

1. To store and organize publicly reported cybersecurity incidents in an Oracle database.
2. To classify incidents according to attack type, affected country and sector.
3. To calculate incident priority scores using predefined risk assessment rules.
4. To record and monitor incident response activities.
5. To maintain audit records of important changes made to incident information.
6. To provide interactive reports and visualizations to support cybersecurity analysis.

## 4. Data Source

**Proposed Dataset:** EuRepoC Global Dataset of Cyber Incidents.

**Dataset Link:** https://zenodo.org/records/14965395

The dataset contains publicly reported cybersecurity incidents from different countries and sectors. It will provide the historical records needed to develop and test the CyberWatch database.

**Note:** The dataset licence and educational-use permissions must be confirmed before final use.

## 5. Planned Database Tables

The following tables are proposed for the system:

- **INCIDENT:** Stores cybersecurity incident information.
- **COUNTRY:** Stores information about affected countries.
- **SECTOR:** Stores information about affected economic and organizational sectors.
- **ATTACK_TYPE:** Stores categories of cyberattacks.
- **INCIDENT_ATTACK_TYPE:** Connects incidents with their attack types.
- **INCIDENT_SECTOR:** Connects incidents with affected sectors.
- **SOURCE:** Stores information about incident information sources.
- **RESPONSE_LOG:** Records actions and response activities.
- **AUDIT_LOG:** Records important changes made to the system.

The final database structure will be refined during the database design phase.Update after Phase II: the final design has 21 tables in 3NF (for example INCIDENT, INCIDENT_RECEIVER, COUNTRY, INCIDENT_TYPE, INCIDENT_ASSIGNMENT, RESPONSE_LOG, INCIDENT_PRIORITY, RESPONSE_OFFICER, AUDIT_LOG, HOLIDAYS). Sections 5, 6 and 7 are the original Phase 0 plan. See docs/design/data_dictionary.md for the final tables.

## 6. Planned PL/SQL Features

CyberWatch will implement the following Oracle PL/SQL features:

- **Stored Procedures:** To register, update and manage cybersecurity incidents.
- **Functions:** To calculate incident risk and priority scores.
- **Cursors:** To generate reports about incidents by country, attack type and severity.
- **Packages:** To organize related database procedures and functions.
- **Triggers:** To automatically record important changes in the audit log.
- **Exception Handling:** To manage invalid inputs and database errors.

## 7. Planned Innovation

The project will include an interactive Power BI dashboard connected to the Oracle database.

The dashboard will display:

- Total number of cybersecurity incidents.
- Incidents by attack type.
- Incidents by country and affected sector.
- Incident severity and priority levels.
- Response activities and their statuses.

This will help users understand incident trends and identify which recorded incidents require greater attention.

**Project Scope:** CyberWatch will initially analyze historical publicly reported incidents. It is not intended to detect or prevent live cyberattacks automatically.

## 8. Technologies

- Oracle Database
- Oracle PL/SQL
- Microsoft Power BI
- GitHub

## 9. References

1. European Repository of Cyber Incidents (EuRepoC). (2025). *Global Dataset of Cyber Incidents*. Zenodo. https://doi.org/10.5281/zenodo.14965395

2. European Repository of Cyber Incidents (EuRepoC). *EuRepoC Database*. https://eurepoc.eu/database/

## 10 Phase I – Business Process Modeling

### Business Process
CyberWatch manages cybersecurity incident recording, classification, risk prioritization, and response tracking.

### Modeling Tool
diagrams.net (draw.io)

### Published Business Process Diagram LINK
https://viewer.diagrams.net/?tags=%7B%7D&lightbox=1&highlight=0000ff&edit=_blank&layers=1&link-icons=1&tooltip-icons=1&nav=1&title=CyberWatch_Business_Process.drawio&dark=auto#R%3Cmxfile%3E%3Cdiagram%20id%3D%22prtHgNgQTEPvFCAcTncT%22%20name%3D%22Page-1%22%3E7Vxbd6o4FP41PrYLCDcf1drTWdPbquecmT6mEDXTSBzAqufXT7gVCBQQjHg67UMXbJIN5Pv2LQkOwGS1%2B%2BbC9fKO2ogMFMneDcDVQFFMILP%2FgWAfCTQwjAQLF9uRSE4FM%2FwLxUIplm6wjbxcQ59S4uN1XmhRx0GWn5NB16XbfLM5Jfm7ruECFQQzC5Ki9C9s%2B8v4tRQjld8gvFgmd5b1%2BP1WMGkcv4m3hDbdZkRgOgATl1I%2FOlrtJogEY5eMS9Tv%2BoOr7w%2FmIsdv0sG%2B3%2B3v%2FzQsw3y53b55Nrq70S7kYVFNrNnz98kgeFu8ItBhZ%2BOlvyJMKLNDa4mJfQv3dBN09HxovSZnYxd5DMrHRKvMie5gwA8p0Edd%2FIs6PiSxgOlx%2FZgHSr7FLLhF3Cx6xjdINvEzPjJWxELk%2BmiXeZd4PL4hukK%2Bu2dNlhnITAVE%2FbYpvqoeg5aoSUDcc%2BcwptfiXXeKADuIQTgAkERxFpBK5GphqhjQj8ZyoOgkQNFi1syOF8Hx1ej7iLWaPfx4mkyZEK7WTOq8eOtQQ9SBvXK2Tys8ZE0q4qHm8RA3%2FFqkGNkFt1CDx7uZ041roaqGoABccLdZfEpdf0kX1IFkmkrHLt04NrJjwNI2t5SuY5z%2FQb6%2Fj3GGG5%2FmWRC7TuguUOVbqCVkKEPMRQT6%2BC0%2FSMeHAxw6%2BplBJYQFiWDwtkvso9kahrBsWZjKD80cEzKhhLphP6BLcCgboeG49BVlrihXhi4F4z9n1pORz8O%2FKkMKVDmLxCxm30dP3zMmk7%2FaymjUEpvhXJgqzGbU9iDleV0HFBv2a7jCJPDCN4i8IR9bML4QM19mIzWGBC8cdmKx50FuEWJD1yUTlkGsMpA1ozvE35iVKdIfjsWyFyc4vII%2BFA65WR21DK07A8a7p9Xy5nVzcTHd3K2v7QsTjy8AaOs136NYxmuW3qLMwMV7TRvN4Yb4t%2FAFkTFLPhahxoQXUe44JsHVR2jbmCEa3EqR1OYeF5yZxz0YOYH5R5DRSWH%2FUK7%2FuwmS5bGSHqYWFPUgOJGM7ke3zzPmZqVgQFjiwk6mdxkTTJtmhMEdO9ikYpiNc5ckldSE%2BeVh61wmKQFqcxm9D6tEjj0KSrvAwxPoediKhNeYHJrumMc2vrArezq4zzRYU%2Bz4XkbzYyDIOGo9zwmNq%2BQOas4OovunzHl%2FkQ5k0g%2Fljugg%2F1GEPkLwbxjkf7Jb2dBHQsJ7SRU05MK7fIR4XmkWrcBe0tXLxjsDoG1TkgxQBvRIkyS1MvKUAD0A18ITOINP4LR8AgcEJXDywZEhBZy9sp9Htgz4PAYODbOELGCxqABqMKiMF2QUX1hh2y4JIwUk7x9agSIbBVC4uSAz73xNUZiY6jHDd3lS3Uv03mH%2F76D7pRafPWeuXCUTg%2BHJPj7pmod3DejFECwNLzWVRWJTN1R9aJpyPqnTlcth9i%2BvP8pLYpUcTQ6L1VWwnk%2Bo7r8en1DXDZYH%2BinEDS7ll4X5ce3coO8%2FS5v51EW5yZgTz8KYJ0O%2FZDHnf4U%2Buy5LmYKe8wFhrTjfN%2BNCVll6eBqG6LoghjReXfqsDCmjBSTWhkRl3BP2XoO5Iit0GR9zI7xg4zdeVN7wxS2ZaSpvyi7k1J6Eb4o8FMQ30IFvZ1pXPE9nrWABRVj4RWYOlmQu8eioGB3ixGFraR0SuxoYepiROTzPE%2BbH9dbL1GULLpWreudfHLIXdvdRJ1U1E8FzKJD05DztG57lOj8iFzNgAr9wlHKzycyzXk64E63yNC0RRa7yPE1njw%2F3s2k7dzrUCtZYs9KiKkdwqOVreEZbc0yAqDVH0I85Hm2lBeglLvwkBlCemLTf53PeiB3XdZWP3XmtWIPG20%2BK052ftaYZMVNlt1Kkh%2FkcW8jte85DOUIiVOlWWoH%2FCVeqJnS1JiyTOcViVd0shipqnquLxZ93%2FfKELOrawUQE8tbU8aomIU4CoqkIwnDYfnWrJACX08TsJWXqVsFoufqlpng5QbA3h72maY03Ivxulj5hyrCzQae0dX53AcjvLlAkUdMVhi7c2NVedtV%2FMmNXjT6NXW282f%2B3M3ZCvT6XIBWFt3RRqZluird048vSu1t6r2FdNQ4lRduS%2FdT7TH5itA1D%2BppxzOvdznVR6bvaeAmpiOD5fpg1vb8SDpnGQabmCy4grGo2O0B2PuFVOtfCGfAzXsIqZ6U9jme6pt5yr26DJXU17xBlcah0XwI6z5Wdvj%2BNMZRLDkNTy6J1eI%2F8BzIl%2FY0P%2Br8%2FdJSjFvbvNlBVyLwFbwUeds%2FHv2hZgqyi8RQBlUyoaV9DSYX74EvmPzpoSkhekSJxAyOYjskMVCUdi5uOvoj3jiDQuHxRr%2F5WsKZ9DfEAR9uk98HEKyjiN7eJJp78RbyOHo8vVGqIV9O%2BzuOpRyJeQdGpidckL%2ByFeN1nmY7MyKLT4KKVarT1Prwi0zgtCZpkYV8kaIYd%2F9tPrUkATkuCYcn8y9eud%2BaQuV3vsvQxRT4o0dlp%2Bjt6EV7pjxGC6X8%3D%3C%2Fdiagram%3E%3C%2Fmxfile%3E#%7B%22pageId%22%3A%22prtHgNgQTEPvFCAcTncT%22%7D

### Business Process Diagram PDF
[View Diagram PDF](business_process_diagram.pdf)

### Business Process Explanation
[View Explanation PDF](business_process_explanation.pdf)

## Phase II – Data Sourcing, Normalization and Logical Design

The raw EuRepoC dataset (3,414 incidents, 85 columns) was analysed and normalised from one wide CSV file into 21 tables in Third Normal Form (3NF).

- Raw data: [data/raw](data/raw)
- Dataset card and quality report: [data/dataset_card.md](data/dataset_card.md)
- Normalization steps (UNF → 1NF → 2NF → 3NF) and field mapping: [docs/design/normalization.md](docs/design/normalization.md)
- Logical ERD (crow's foot): [docs/design/erd.png](docs/design/erd.png)
- Data dictionary: [docs/design/data_dictionary.md](docs/design/data_dictionary.md)

- ## Phase III – Database (PDB) Creation

A pluggable database was created in Oracle 21c Enterprise Edition and configured for the CyberWatch project.

| Item | Value |
|---|---|
| PDB name | i_20251ima029_frank_cyber_db |
| Admin user | frank_admin (DBA role) |
| Tablespaces | cyberwatch_data (100M, max 1G), cyberwatch_idx (50M, max 500M), cyberwatch_temp (50M, max 500M) |
| Archive log mode | ARCHIVELOG (enabled on my own local installation only) |
| EM Express | https://localhost:5529/em |

- Scripts: [database/setup](database/setup)
- Screenshots: [screenshots](screenshots)

Note: EM Express shows "UNLIMITED" in its Max Size column because the 1G and 500M limits are set on each datafile, not on the tablespace. The query in `05_verify.sql` shows the real limits (1024, 500 and 500 MB).


## Phase IV - Loading, Constraints and Validation
The raw EuRepoC file (3,414 records, 85 columns, about 11.5 MB) was converted, cleaned and loaded into 21 tables. Loading helper functions: fn_code, fn_na, fn_split_token, fn_token_count. Result: INCIDENT 3,414 rows, INCIDENT_RECEIVER 12,417 rows, 115 constraints ENABLED and VALIDATED, 4 views (vw_incident_report, vw_incidents_by_country_year, vw_incident_dashboard READ ONLY, vw_open_incidents WITH CHECK OPTION). Constraint tests, cascade tests and test queries are in database/ and queries/. Evidence: screenshots/phase4_*.png.

## Phase V - PL/SQL Development
Design answers are in [plsql/README.md](plsql/README.md). Test results (expected versus actual, all PASS) are in [tests/README.md](tests/README.md).
- Functions: fn_risk_score, fn_priority_level, fn_valid_status_change, fn_officer_workload.
- Procedures: proc_calculate_priority, proc_assign_incident (OUT parameter), proc_log_response_action (IN OUT parameter), proc_close_incident (OUT parameter).
- Package pkg_cyberwatch: public recalc_all_priorities (explicit cursor, BULK COLLECT LIMIT 500, FORALL MERGE) and count_by_level; private clamp_score.
- Window functions (plsql/analytics/): rank countries, incidents compared with the previous year (LAG), running total, top 3 incidents per type.
- Every subprogram has exception handling; all objects compile (tests/90_check_compile.sql); a rollback test is in tests/91_test_close_null_end_date.sql.

## Phase VI - Triggers, Security and Auditing
Rule: employees cannot INSERT, UPDATE or DELETE on weekdays (Monday to Friday) or on public holidays of the upcoming month. Report with the 8 answers: [docs/phase6_report.pdf](docs/phase6_report.pdf).
- HOLIDAYS table (Rwanda holidays) and a RESULT column (ALLOWED or DENIED) in AUDIT_LOG.
- Package pkg_rule_control: fn_check_day (HOLIDAY, WEEKDAY or OK), fn_upcoming_holidays, and a session-only test date for testing weekends and holidays on a normal weekday.
- proc_write_audit uses an autonomous transaction, so a denied attempt stays in the audit log after the rollback.
- 3 simple triggers (INCIDENT_ASSIGNMENT, RESPONSE_LOG, INCIDENT_PRIORITY) and 1 compound trigger on INCIDENT. Code is in plsql/triggers/.
- Tests (tests/92 to 96): weekday denied, weekend allowed, holiday denied, SQL injection fails, user without privileges blocked, SQL Trace and TKPROF on two transactions (trace/).
- Audit log queries: queries/10_audit_log_queries.sql.
- Security: least-privilege users (FRANK_VIEWER reads one view; FRANK_APP reads 4 views and runs 4 procedures), bind variables against SQL injection, and the test date cannot be changed by other users.

## Phase VII - Innovation
A Streamlit web app (Python 3.14, Streamlit 1.68, python-oracledb 26.2) connected live to the PDB. Tabs: Incidents (chart and bind-variable search), Assign officer (calls proc_assign_incident), Audit log. The app logs in as FRANK_APP and contains no business rules: with today set as a holiday, the Assign button returned the DENIED message and the audit log recorded a DENIED row for FRANK_APP. Details, run instructions and screenshots:Change from the Phase 0 plan: in Phase 0 I planned a Power BI dashboard on vw_incident_dashboard. I changed it to a Streamlit app for three reasons. Power BI needs an Oracle client driver (ODAC) that was not installed, while the Python driver python-oracledb connects directly. The app can call my PL/SQL procedures, so it shows that the database enforces the Phase VI rules even when an application uses it, which a read-only dashboard cannot show. It also uses a limited user (FRANK_APP) that cannot touch the tables.[innovation/README.md](innovation/README.md).

## Database Design Files
ERD: ![ERD](docs/design/erd.png)
Data dictionary: [docs/design/data_dictionary.md](docs/design/data_dictionary.md). Dataset card: [data/dataset_card.md](data/dataset_card.md).

## Data Pipeline
![Data pipeline](docs/pipeline/data_pipeline.png)
Stages: (1) data source, (2) quality check and design, (3) database, (4) cleaning and loading, (5) business logic, (6) rules, security and auditing, (7) innovation, (8) final results.

## How to Run (in order)
Use your own password. Never commit it; instructions use the placeholder <your_password>.
1. Create the PDB, the admin user and the tablespaces (Phase III scripts in database/, numbered, run in order).
2. Create the tables, constraints, indexes and views, then load the data (Phase IV scripts in database/, numbered, run in order).
3. Connect: CONNECT frank_admin/<your_password>@localhost:1521/i_20251ima029_frank_cyber_db
4. Phase V: run plsql/functions, then plsql/procedures, then plsql/packages (01 spec, 02 body), then plsql/analytics, in numbered order.
5. Phase V tests: tests/90_check_compile.sql and tests/91_test_close_null_end_date.sql.
6. Phase VI: run plsql/triggers/01 to 05 in order, then tests/92 to 96 and queries/10_audit_log_queries.sql. On a weekday the rule denies changes by design; the tests use the session test date.
7. Innovation: follow innovation/README.md.

## Challenges and How I Solved Them
- Data quality: casualties is Not available in all 3,414 rows, #N/A appears as a country code in 115 rows, and some multi-value columns are misaligned (see data/dataset_card.md). I counted every issue first, then converted values with the loading helper functions.
- Connection errors: a missing password gave ORA-12504 and a placeholder gave ORA-01017. I now type the real password each time and never store it.
- Reserved words and SQL errors: "share" as an alias gave ORA-00936 and mixed aggregates gave ORA-00937. I renamed the alias and joined two subqueries.
- Rule on a weekday: the rule depends on the date. I added a session-only test date to pkg_rule_control and protected it from other users.
- Denied attempts disappeared with the rollback: solved with an autonomous transaction in proc_write_audit.
- TKPROF of the second transaction did not list the audit INSERT. I checked the audit table (203 ALLOWED UPDATE rows) to prove the work was done, and explained the likely cause in the Phase VI report.
- Tablespace USERS did not exist in my PDB, so the extra users were created in CYBERWATCH_DATA.
- The app user could not see views without the owner name, so the app uses frank_admin.view_name.

## Future Work
- Add Eid holidays (their dates move every year) and a procedure that loads next year's holidays.
- Write audit rows in batches (FORALL) for large updates.
- Alerts on repeated DENIED attempts by the same user.
- Add a login per officer in the app, and a dashboard for risk priority by country.
- Refresh the data from newer EuRepoC releases.

## References (APA)
European Repository of Cyber Incidents (EuRepoC). (2025). Global dataset of cyber incidents [Data set]. Zenodo. https://doi.org/10.5281/zenodo.14965395

Oracle. (2021). Database PL/SQL language reference, 21c. https://docs.oracle.com/en/database/oracle/oracle-database/21/lnpls/

Oracle. (n.d.). python-oracledb documentation. https://python-oracledb.readthedocs.io/

Streamlit. (n.d.). Streamlit documentation. https://docs.streamlit.io/
