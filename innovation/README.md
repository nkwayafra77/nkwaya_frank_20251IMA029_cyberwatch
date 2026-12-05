# Innovation: CyberWatch Streamlit app

Name: Nkwaya Frank | Student ID: 20251IMA029 | Group: I | Project: CyberWatch
PDB: i_20251ima029_frank_cyber_db

## What it does
A web app connected live to the Oracle PDB. It has three tabs:
- Incidents: bar chart of incidents by impact and a search box (bind variable) on open incidents.
- Assign officer: calls the PL/SQL procedure proc_assign_incident.
- Audit log: the last 50 rows of the audit log (ALLOWED and DENIED).

## Tool and versions
Python 3.14.10, Streamlit 1.68.0, python-oracledb 26.2.0 (thin mode, no Oracle client needed), pandas.

## Security
- The app logs in as FRANK_APP, not as the owner. FRANK_APP can only read 4 views (vw_incident_dashboard, vw_open_incidents, vw_officer_list, vw_audit_log) and run 4 procedures. It has no rights on tables and no access to pkg_rule_control.
- The app contains no business rules. The Phase VI triggers still decide. Proof: with today set as a holiday, clicking Assign gave the DENIED message and a DENIED row with changed_by FRANK_APP in the audit log. No assignment was saved.
- The password is typed in the browser and is never stored in a file. Use the placeholder <your_password> in instructions.
- The search uses a bind variable (:p), so typed text cannot change the SQL.

## How to connect and run
1. Create the user and grants (done once as the owner, see the Phase VII notes): CREATE USER frank_app IDENTIFIED BY <your_password> with CREATE SESSION, SELECT on the 4 views and EXECUTE on the 4 procedures.
2. Install: py -m pip install streamlit oracledb pandas
3. Test the connection: py connect_test.py (it asks for user and password).
4. Start the app: py -m streamlit run app.py
5. Open http://localhost:8501, type the password of frank_app in the left panel and click Connect.

## Files
- app.py: the Streamlit app
- connect_test.py: connection test
- screenshots/: evidence (phase7_*.png)