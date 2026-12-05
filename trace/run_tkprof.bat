for %%f in ("C:\ORACLE\diag\rdbms\orcl\orcl\trace\*CYBER_TXN1.trc") do "C:\oracle\WINDOWS.X64_213000_db_home\bin\tkprof.exe" "%%f" C:\capstone\trace\tkprof_txn1_1row.txt sys=no sort=exeela
for %%f in ("C:\ORACLE\diag\rdbms\orcl\orcl\trace\*CYBER_TXN2.trc") do "C:\oracle\WINDOWS.X64_213000_db_home\bin\tkprof.exe" "%%f" C:\capstone\trace\tkprof_txn2_500rows.txt sys=no sort=exeela
