# ============================================================
# Name       : Nkwaya Frank
# Student ID : 20251IMA029
# Group      : I
# Project    : CyberWatch (INSY 8311, Phase VII innovation)
# Script     : app.py
# Purpose    : Streamlit app on the PDB. Logs in as FRANK_APP (views + procedures only).
#              Business rules stay in PL/SQL: the Phase VI triggers still decide.
# ============================================================
import oracledb
import pandas as pd
import streamlit as st

DSN = "localhost:1521/i_20251ima029_frank_cyber_db"
APP_USER = "frank_app"

st.set_page_config(page_title="CyberWatch", layout="wide")
st.title("CyberWatch: incident response")

# ---- Login (password is typed, never stored in a file) ----
password = st.sidebar.text_input("Password for " + APP_USER, type="password")
if st.sidebar.button("Connect"):
    try:
        st.session_state["conn"] = oracledb.connect(user=APP_USER, password=password, dsn=DSN)
    except oracledb.DatabaseError as e:
        st.session_state.pop("conn", None)
        st.sidebar.error(str(e.args[0].message))

conn = st.session_state.get("conn")
if conn is None:
    st.info("Type the password in the left panel and click Connect.")
    st.stop()


def query(sql, params=None):
    with conn.cursor() as cur:
        cur.execute(sql, params or {})
        cols = [d[0] for d in cur.description]
        return pd.DataFrame(cur.fetchall(), columns=cols)


with conn.cursor() as c0:
    c0.execute("SELECT USER, SYS_CONTEXT('USERENV','CON_NAME') FROM dual")
    who, pdb = c0.fetchone()
st.sidebar.success("Connected as " + who + " on " + pdb)

tab1, tab2, tab3 = st.tabs(["Incidents", "Assign officer", "Audit log"])

# ---- Tab 1: KPIs and search ----
with tab1:
    kpi = query("SELECT impact_label, COUNT(*) AS incidents FROM frank_admin.vw_incident_dashboard "
                "GROUP BY impact_label ORDER BY incidents DESC")
    st.subheader("Incidents by impact")
    st.bar_chart(kpi.set_index("IMPACT_LABEL"))
    st.subheader("Search open incidents")
    text = st.text_input("Part of the incident name", "")
    # bind variable :p -> the typed text can never change the SQL
    rows = query("SELECT incident_id, incident_name, start_date, status, impact_score "
                 "FROM frank_admin.vw_open_incidents WHERE UPPER(incident_name) LIKE UPPER(:p) "
                 "ORDER BY impact_score DESC, incident_id FETCH FIRST 200 ROWS ONLY",
                 {"p": "%" + text + "%"})
    st.write(str(len(rows)) + " row(s) shown (maximum 200)")
    st.dataframe(rows, use_container_width=True)

# ---- Tab 2: assign an officer (calls the PL/SQL procedure) ----
with tab2:
    st.subheader("Assign an officer to an incident")
    officers = query("SELECT officer_id, officer_name, role FROM frank_admin.vw_officer_list ORDER BY officer_id")
    labels = {int(r.OFFICER_ID): str(r.OFFICER_ID) + " - " + str(r.OFFICER_NAME) + " (" + str(r.ROLE) + ")"
              for r in officers.itertuples()}
    incident_id = st.number_input("Incident id", min_value=1, value=4025, step=1)
    officer_id = st.selectbox("Officer", list(labels.keys()), format_func=lambda k: labels[k])
    assigned_by = st.selectbox("Assigned by", list(labels.keys()), format_func=lambda k: labels[k])
    if st.button("Assign"):
        try:
            with conn.cursor() as cur:
                out = cur.var(int)
                cur.callproc("frank_admin.proc_assign_incident",
                             [int(incident_id), int(officer_id), int(assigned_by), out])
            conn.commit()
            st.success("Assigned. New assignment id: " + str(out.getvalue()))
        except oracledb.DatabaseError as e:
            conn.rollback()
            st.error(str(e.args[0].message))

# ---- Tab 3: audit log ----
with tab3:
    st.subheader("Last 50 audit log rows")
    st.button("Refresh")
    st.dataframe(query("SELECT audit_id, table_name, action, result, changed_by, changed_at, new_value "
                       "FROM frank_admin.vw_audit_log ORDER BY audit_id DESC FETCH FIRST 50 ROWS ONLY"),
                 use_container_width=True)


