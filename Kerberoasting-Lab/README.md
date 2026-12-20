# 🛡️ Active Directory Kerberoasting Lab

This project provides an automated, reproducible Active Directory environment designed to safely learn, practice, and understand the **Kerberoasting** attack technique. It is based on the educational concepts demonstrated by John Hammond.

## 📖 What is Kerberoasting?
Kerberoasting is a post-exploitation attack where an attacker requests a Kerberos Ticket Granting Service (TGS) ticket for a service account that has a Service Principal Name (SPN) registered. These tickets are encrypted with the service account's NTLM hash. Because any authenticated domain user can request a TGS ticket, the attacker can take the ticket offline and brute-force it to reveal the service account's plaintext password.

## 🏗️ Architecture
- **Domain Controller (DC)**: Windows Server running Active Directory Domain Services (AD DS).
- **Management Client**: Windows 10/11 machine with RSAT (Remote Server Administration Tools) installed, used to run the provisioning scripts.
- **Attacker Machine**: Kali Linux, used to execute the Kerberoasting attack.

## 📋 Prerequisites
1. A Windows Server Domain Controller (e.g., `xyz.com`).
2. A Windows Management Client with the **Active Directory PowerShell Module** installed.
3. WinRM enabled on the Domain Controller for remote management.
4. Kali Linux with `impacket` and `john` (or `hashcat`) installed.

## ⚙️ Setup & Execution Procedures

### Step 1: Prepare the Management Client
1. Clone or download this repository to your Windows Management Client.
2. Open `refresh.ps1` and update the `$DcIp` and `$Domain` variables to match your environment.
3. Open an **Administrator PowerShell** terminal.
4. Run the refresh script:
   ```powershell
   .\refresh.ps1