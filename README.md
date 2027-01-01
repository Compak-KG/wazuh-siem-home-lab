# SIEM Home Lab with Wazuh

A home lab that uses Wazuh to detect, investigate and explain five everyday security situations on Windows 10 and Parrot OS.

## Lab setup

| Machine | Role |
| --- | --- |
| Ubuntu Server 26.04.1 | Wazuh server: collects logs, applies rules, shows alerts |
| Windows 10 | Monitored endpoint with Wazuh agent |
| Parrot OS | Monitored endpoint with Wazuh agent |
| VMware Workstation | Hosts all three virtual machines |

All tests were run only on my own lab machines.

## Results

| Test | Rule ID | Level | Verdict | Screenshot |
| --- | --- | --- | --- | --- |
| Brute force (Windows) | 60122, 60204 | 5, 10 | True positive | [view](screenshots/s1-windows-bruteforce.png) |
| SSH brute force (Parrot) | 5710, 5712 | 5, 10 | True positive | [view](screenshots/s1-parrot-bruteforce.png) |
| Lynis audit message (Parrot) | 2501 | 5 | False positive | [view](screenshots/s1-parrot-false-positive.png) |
| Slow password guesses (Parrot) | 5710 only | 5 | False negative | [view](screenshots/s1-parrot-slow-attempts.png) |
| Normal login (Parrot) | 5715 | 3 | True negative | [view](screenshots/s1-parrot-normal-login.png) |
| New admin account (Windows) | 60154 | 12 | True positive | [view](screenshots/s2-windows-admin.png) |
| New admin account (Parrot) | 5902, 2947 | 8, 5 | True positive | [view](screenshots/s2-parrot-sudo.png) |
| File integrity (Windows) | 554, 550, 553 | 5, 7, 7 | True positive | [view](screenshots/s3-windows-fim.png) |
| File integrity (Parrot) | 554, 550, 553 | 5, 7, 7 | True positive | [view](screenshots/s3-parrot-fim.png) |
| Malware test file (Windows) | 62123, 62124 | 12, 3 | True positive | [view](screenshots/s4-windows-defender.png) |
| Malware test file (Parrot) | 554 | 5 | False negative | [view](screenshots/s4-parrot-file-added.png) |
| Security log cleared (Windows) | 63103 | 5 | True positive | [view](screenshots/s5-windows-logcleared.png) |
| Agent stopped (Parrot) | 506, 503 | 3, 3 | True positive | [view](screenshots/s5-parrot-agent.png) |

## Scenario reports

### 1. Failed logins and brute force

- **What I did:** made repeated wrong-password logins on Windows and, over SSH, on Parrot.
- **What Wazuh showed:** Windows raised "Multiple Windows Logon Failures" (level 10). Parrot raised 5712, brute force with a non-existent user (level 10). MITRE ATT&CK T1110.
- **Verdict:** true positive. Slow guesses raised no brute force alert, a Lynis message was a false positive, and a normal login was a true negative.
- **In plain English:** fast password guessing raised the alarm, but slow guessing did not.
- **Recommendation:** set an account lockout policy and add a rule for slow, repeated failures.

### 2. New accounts and admin rights

- **What I did:** created a test account and gave it admin rights on both machines.
- **What Wazuh showed:** Windows 60154, Administrators group changed (level 12). Parrot 5902, new user added (level 8), and 2947, user added to group sudo (level 5). MITRE ATT&CK T1136.001 and T1098.
- **Verdict:** true positive on both.
- **In plain English:** a new account was created and given full control.
- **Recommendation:** investigate unapproved admin changes and raise the Parrot alert level.

### 3. File integrity monitoring

- **What I did:** created, changed and deleted `payroll.txt` in a watched folder on both machines.
- **What Wazuh showed:** 554 added (level 5), 550 changed (level 7) and 553 deleted (level 7).
- **Verdict:** true positive on both.
- **In plain English:** Wazuh noticed each change to an important file.
- **Recommendation:** enable who-data to record which user made each change.

### 4. Malware detection

- **What I did:** tested both machines with the harmless EICAR test file.
- **What Wazuh showed:** Windows 62123, detected (level 12), and 62124, action taken (level 3). Parrot 554, file added only (level 5).
- **Verdict:** true positive on Windows; false negative for malware detection on Parrot.
- **In plain English:** Windows recognised the harmful file, but Parrot only saw a new file.
- **Recommendation:** add a malware scanner on Parrot, such as ClamAV.

### 5. Log tampering and disabled monitoring

- **What I did:** cleared the Windows Security log, and stopped then restarted the Parrot agent.
- **What Wazuh showed:** 63103, audit log cleared (level 5). 506 agent stopped and 503 agent started (level 3), about one minute apart.
- **Verdict:** true positive on both.
- **In plain English:** records were erased on one computer and monitoring was switched off on the other.
- **Recommendation:** raise these alert levels with custom rules.

## What I learned

- An alert is not proof of an attack: check the original log.
- No alert is not proof of safety: slow attacks and unknown files can be missed.
- Default alert levels differ between Windows and Linux for similar actions.
