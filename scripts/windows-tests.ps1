# SIEM lab tests for Windows 10 (PowerShell as Administrator).
# Run ONLY on your own lab machine, after taking a VM snapshot.
# Copy and run one section at a time. Do not run the whole file at once.

# Setup: record successful and failed logins
auditpol /set /subcategory:"Logon" /success:enable /failure:enable

# 1. Brute force: 10 failed logins with a user that does not exist
1..10 | ForEach-Object { net use \\127.0.0.1\IPC$ /user:labtest WrongPass123 }

# 1. Brute force against Parrot over SSH
1..10 | ForEach-Object { ssh -o BatchMode=yes labtest@PARROT_IP }

# True negative: one correct login, then type exit
ssh PARROT_USER@PARROT_IP

# 2. New account with admin rights
net user labintruder 'CHOOSE_A_TEST_PASSWORD' /add
net localgroup administrators labintruder /add
# Clean up
net user labintruder /delete

# 3. File integrity monitoring
New-Item C:\LabFIM -ItemType Directory -Force
Set-Content C:\LabFIM\payroll.txt "original"
Start-Sleep 20
Add-Content C:\LabFIM\payroll.txt "changed"
Start-Sleep 20
Remove-Item C:\LabFIM\payroll.txt

# 4. Malware: download the EICAR test file from https://www.eicar.org

# 5. Log tampering: ERASES the Security log
wevtutil cl Security

# Restart the Wazuh agent after changing ossec.conf
Restart-Service -Name wazuh
