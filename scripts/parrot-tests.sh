# SIEM lab tests for Parrot OS.
# Run ONLY on your own lab machine, after taking a VM snapshot.
# Copy and run one section at a time. Do not run the whole file at once.

# 1. Allow SSH logins for the brute force test
sudo systemctl start ssh
hostname -I
# Stop SSH when finished
sudo systemctl stop ssh

# 2. New account with admin rights
sudo useradd -m labintruder
sudo usermod -aG sudo labintruder
# Clean up
sudo userdel -r labintruder

# 3. File integrity monitoring
mkdir -p ~/lab-fim
echo "original" > ~/lab-fim/payroll.txt
sleep 20
echo "changed" >> ~/lab-fim/payroll.txt
sleep 20
rm ~/lab-fim/payroll.txt

# 4. Malware: harmless EICAR test file
curl -o ~/lab-fim/eicar.com https://secure.eicar.org/eicar.com.txt
rm ~/lab-fim/eicar.com

# 5. Disabled monitoring
sudo systemctl stop wazuh-agent; sleep 60; sudo systemctl start wazuh-agent

# Restart the Wazuh agent after changing ossec.conf
sudo systemctl restart wazuh-agent
