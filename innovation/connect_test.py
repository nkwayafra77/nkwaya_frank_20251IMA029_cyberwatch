# ============================================================
# Name       : Nkwaya Frank
# Student ID : 20251IMA029
# Group      : I
# Project    : CyberWatch (INSY 8311, Phase VII innovation)
# Script     : connect_test.py
# Purpose    : Test the connection from Python to the PDB (password is typed, never stored)
# ============================================================
import getpass
import oracledb

DSN = "localhost:1521/i_20251ima029_frank_cyber_db"

user = input("Database user: ")
password = getpass.getpass("Password (nothing appears while you type): ")

with oracledb.connect(user=user, password=password, dsn=DSN) as conn:
    with conn.cursor() as cur:
        cur.execute("SELECT USER, SYS_CONTEXT('USERENV','CON_NAME') FROM dual")
        print("Connected as:", cur.fetchone())
        cur.execute("SELECT COUNT(*) FROM incident")
        print("Incidents visible:", cur.fetchone()[0])