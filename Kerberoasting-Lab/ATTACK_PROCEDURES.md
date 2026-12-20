Kerberoasting Attack Procedures

This guide documents how to investigate Kerberoasting in an authorized Active Directory lab using Kali Linux. It covers network connectivity, SPN discovery, service-ticket auditing, password-strength testing, and defensive recommendations.

Lab use only: Perform these procedures only in an Active Directory environment you own or have explicit permission to assess. Use dedicated test accounts and avoid reusing real credentials.
1. Objective

Understand how Kerberoasting works by identifying accounts with Service Principal Names (SPNs), examining Kerberos service-ticket requests, and evaluating whether service-account passwords meet organizational security requirements.

2. Prerequisites
Attacker machine
Kali Linux
Python 3
Impacket tools
John the Ripper or Hashcat, if performing an approved offline password audit
Network connectivity to the lab Domain Controller
Active Directory lab

Have the following information available:

Setting	Example	Description
Domain name	xyz.com	Lab Active Directory domain
Domain Controller IP	192.168.11.155	Replace with your actual DC address
Test user	Alice	Authorized domain account
SPN account	HTTP_SERVICE	Example service account

The example names, addresses, and credentials in this document are placeholders. Replace them with values from your own lab.

3. Step One: Verify Network Connectivity

First, confirm that the Domain Controller is reachable from Kali Linux.

Check connectivity to the Domain Controller:

ping -c 10 192.168.11.155


Check domain-name resolution:

getent hosts xyz.com


If name resolution fails, verify the Kali DNS configuration and ensure that the lab domain resolves to the correct Domain Controller.

You can also test whether the Kerberos service is reachable:

nc -vz 192.168.11.155 88


Kerberos normally uses TCP and UDP port 88. A successful TCP test confirms TCP connectivity, but does not independently verify that authentication is working.

4. Step Two: Identify Accounts with SPNs

A Service Principal Name identifies a service associated with an account in Active Directory. Accounts with SPNs may be eligible for Kerberos service-ticket requests.

Use an authorized directory query or your lab's Active Directory management tools to identify service accounts and review their SPNs.

For example, an administrator can inspect a service account on the Domain Controller using PowerShell:

Get-ADUser -Identity "HTTP_SERVICE" -Properties ServicePrincipalName |
    Select-Object SamAccountName, ServicePrincipalName


This requires the Active Directory PowerShell module and appropriate directory permissions.

Record the following information:

Service-account name
Registered SPNs
Account purpose and owner
Whether the account uses a managed or manually maintained password
Kerberos encryption types supported by the account
5. Step Three: Understand Service-Ticket Exposure

Kerberoasting involves requesting Kerberos service tickets for accounts associated with SPNs and assessing the security of the encrypted ticket material.

The security concern is that certain ticket material can be subjected to offline password guessing. The risk depends on factors such as password strength, encryption type, and available computing resources.

For a defensive assessment, document:

Which service accounts are exposed to this risk
Whether RC4 or AES encryption is used
Whether service-account passwords are sufficiently strong and unique
Whether managed service accounts can replace manually managed credentials

Do not treat the presence of an SPN alone as proof that an account is compromised.

6. Step Four: Handle Audit Artifacts Securely

If your authorized lab produces ticket or password-audit artifacts, store them in a dedicated directory with restricted access.

Create an artifact directory:

mkdir -p ~/kerberoasting_lab
cd ~/kerberoasting_lab


Keep the following information in your lab notes:

Date and time of the assessment
Test account and SPN
Domain Controller used
Tools and versions
Encryption types observed
Findings and recommended remediation

Do not put fabricated or truncated hash strings into an audit file and assume they are valid. Preserve genuine test artifacts only when necessary, and protect them as sensitive security data.

7. Step Five: Assess Password Security

Evaluate service-account passwords against your organization's password policy and threat model.

Consider the following:

Use long, unique, randomly generated passwords.
Avoid dictionary words, predictable patterns, and reused credentials.
Prefer Group Managed Service Accounts (gMSAs) when supported.
Review whether service accounts have unnecessary administrative privileges.
Rotate credentials according to a documented policy and after suspected exposure.

For an offline password audit, use only approved test material and a controlled wordlist. Record whether the audit identifies weak passwords without including recovered credentials in general-purpose reports.

On Kali Linux, the rockyou.txt wordlist may be available in compressed form. Check whether it needs to be extracted before using it in an approved audit.

8. Step Six: Validate and Document Findings

For each service account assessed, record:

Field	Finding
Account name	Record the lab account
SPNs	List the registered SPNs
Account purpose	Document the associated service
Encryption type	Record the observed configuration
Password management	Manual password or managed account
Privileges	Document assigned permissions
Risk rating	Assign based on evidence
Remediation	Record the corrective action

A finding should be based on observed evidence rather than assumptions. A service account with a strong managed password and minimal privileges presents a different level of risk from an account with a weak password and broad administrative access.

9. Mitigation and Defense
9.1 Use strong service-account passwords

Use long, randomly generated, unique passwords for service accounts that require conventional passwords. Password length alone does not guarantee security; randomness, uniqueness, and secure storage also matter.

9.2 Prefer Group Managed Service Accounts

Where compatible, use Group Managed Service Accounts (gMSAs). Active Directory manages their password lifecycle, reducing the risks associated with manually selected and reused service-account passwords.

9.3 Review Kerberos encryption

Prefer AES-based Kerberos encryption where supported and compatible with the environment. Investigate unnecessary RC4 usage and plan its removal carefully to avoid disrupting legacy applications.

AES does not eliminate Kerberoasting risk: weak passwords can still be vulnerable to offline guessing.

9.4 Monitor Kerberos service-ticket activity

Review Windows Security Event ID 4769, which records Kerberos service-ticket operations on Domain Controllers when the relevant auditing is enabled.

Investigate suspicious patterns, including:

Unusual numbers of service-ticket requests
Requests involving many different SPNs
Activity from unexpected workstations or accounts
Unusual encryption-type usage
Requests that deviate from normal service-account access patterns

Use a baseline of normal activity rather than relying on a single event or fixed request threshold.

9.5 Apply least privilege

Service accounts should have only the permissions required for their intended services. Avoid unnecessary membership in privileged groups and separate service identities from interactive user accounts.

9.6 Review and remove unused SPNs

Regularly inventory service accounts and SPNs. Remove obsolete registrations and disable or retire unused accounts through the organization's approved change process.

10. Troubleshooting
Domain name does not resolve

Check DNS resolution:

getent hosts xyz.com


Confirm that Kali uses the lab's intended DNS server.

Domain Controller is unreachable

Check the route and network configuration:

ip addr
ip route


Then test connectivity:

ping -c 10 192.168.11.155


A failed ping does not always mean the Domain Controller is down; ICMP may be filtered.

Python virtual environment

If you use a Python virtual environment for your lab tools, activate it from a Linux shell:

source venv/bin/activate


If the environment has not been created, create it first:

python3 -m venv venv


If Python reports that the venv module is unavailable on Kali Linux, install the appropriate package:

sudo apt update
sudo apt install python3-venv

Active Directory PowerShell commands fail

Run Active Directory management commands on a Windows machine with the appropriate PowerShell module installed and the required permissions.

11. Lab Completion Checklist
Confirm network connectivity to the Domain Controller.
Verify that domain-name resolution works.
Inventory service accounts and their SPNs.
Review encryption settings and password-management practices.
Assess service-account privileges.
Review relevant Kerberos security events.
Document evidence and remediation recommendations.
Protect or securely remove sensitive audit artifacts.
12. References
Microsoft Learn: Kerberos authentication overview
Microsoft Learn: Group Managed Service Accounts
Microsoft Learn: Audit Kerberos Service Ticket Operations

End of document.

This guide is intended for an authorized lab and defensive security assessment. All test accounts, network addresses, and findings should be specific to your own environment.