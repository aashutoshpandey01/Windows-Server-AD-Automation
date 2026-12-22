# Windows Server & Active Directory Automation

A PowerShell automation project for Windows Server administration, infrastructure monitoring, Active Directory auditing, and scheduled operational reporting.

This repository contains practical PowerShell scripts developed and tested in a Windows Server lab environment.

## Project Overview

The purpose of this project is to automate common Windows Server administration tasks and demonstrate practical infrastructure support and system administration skills.

The scripts cover:

- Windows Server health monitoring
- Windows service monitoring
- Storage monitoring
- Windows event log monitoring
- Active Directory auditing
- DNS and DHCP monitoring
- IIS and file server auditing
- Backup and patch auditing
- Remote server auditing
- SQL Server health monitoring
- SQL database backup auditing
- Windows Defender security auditing
- Active Directory security auditing
- Group Policy configuration auditing
- AD authentication and LDAP diagnostics
- Enterprise infrastructure auditing
- Scheduled task automation

## Repository Structure

```text
Windows-Server-AD-Automation/
│
├── scripts/
│   ├── 00-Create-ScheduledTasks.ps1
│   ├── 01-ServerHealth.ps1
│   ├── 02-ServiceMonitoring.ps1
│   ├── 03-StorageMonitoring.ps1
│   ├── 04-EventLogMonitoring.ps1
│   ├── 05-ActiveDirectoryAudit.ps1
│   ├── 06-DNS-DHCPMonitoring.ps1
│   ├── 07-IIS-FileServerAudit.ps1
│   ├── 08-Backup-PatchAudit.ps1
│   ├── 09-RemoteServerAudit.ps1
│   ├── 10-SQLServer-HealthMonitoring.ps1
│   ├── 11-SQL-DatabaseBackupAudit.ps1
│   ├── 12-Defender-SecurityAudit.ps1
│   ├── 13-ActiveDirectory-SecurityAudit.ps1
│   ├── 14-GPO-ConfigurationAudit.ps1
│   ├── 15-AD-Authentication-LDAP.ps1
│   └── 16-Enterprise-InfrastructureAudit.ps1
│
├── Logs/
│   └── .gitkeep
│
├── Reports/
│   └── .gitkeep
│
├── .gitignore
└── README.md
```

The `Logs/` and `Reports/` directories contain automatically generated subdirectories for individual monitoring tasks.

## PowerShell Scripts

### 00 — Scheduled Tasks Setup

**File:** `00-Create-ScheduledTasks.ps1`

Master setup script for creating or updating all sixteen scheduled automation tasks.

Responsibilities:

- Creates the Task Scheduler folder if it does not exist.
- Preserves the existing configuration of scheduled tasks 01–09.
- Registers the seven additional automation tasks (10–16).
- Configures daily, weekly, and monthly schedules.
- Reuses the existing Task 01 execution configuration.
- Configures highest privileges.
- Enables execution after a missed scheduled start.
- Uses the script directory dynamically through `$PSScriptRoot`.

### 01 — Server Health Monitoring

**File:** `01-ServerHealth.ps1`

Performs routine Windows Server health checks and generates operational information about server resources.

### 02 — Service Monitoring

**File:** `02-ServiceMonitoring.ps1`

Monitors Windows services and provides information useful for identifying service-related issues.

### 03 — Storage Monitoring

**File:** `03-StorageMonitoring.ps1`

Checks server storage information and helps identify potential disk-space issues.

### 04 — Event Log Monitoring

**File:** `04-EventLogMonitoring.ps1`

Collects Windows event log information to help identify system and operational errors.

### 05 — Active Directory Audit

**File:** `05-ActiveDirectoryAudit.ps1`

Performs Active Directory auditing and generates directory-related operational information.

### 06 — DNS and DHCP Monitoring

**File:** `06-DNS-DHCPMonitoring.ps1`

Checks DNS and DHCP infrastructure components and provides information for troubleshooting network services.

### 07 — IIS and File Server Audit

**File:** `07-IIS-FileServerAudit.ps1`

Performs auditing of IIS and file server components to support routine infrastructure administration.

### 08 — Backup and Patch Audit

**File:** `08-Backup-PatchAudit.ps1`

Collects backup and patch-related information to support operational checks and maintenance activities.

### 09 — Remote Server Audit

**File:** `09-RemoteServerAudit.ps1`

Performs remote server auditing to support centralized infrastructure administration.

### 10 — SQL Server Health Monitoring

**File:** `10-SQLServer-HealthMonitoring.ps1`

Monitors local SQL Server instances, database availability, SQL Server services, database states, and database storage information.

### 11 — SQL Database Backup Audit

**File:** `11-SQL-DatabaseBackupAudit.ps1`

Audits SQL Server database backup history, backup metadata, and available backup files. Performs backup verification where supported.

### 12 — Windows Defender Security Audit

**File:** `12-Defender-SecurityAudit.ps1`

Checks Microsoft Defender Antivirus service status, real-time protection, security signatures, threat detection history, and Windows Firewall profiles.

### 13 — Active Directory Security Audit

**File:** `13-ActiveDirectory-SecurityAudit.ps1`

Audits privileged Active Directory groups, disabled accounts, locked accounts, and relevant failed logon events.

### 14 — Group Policy Configuration Audit

**File:** `14-GPO-ConfigurationAudit.ps1`

Audits Group Policy Objects, generates GPO reports, checks applied Group Policy information, and identifies available GPO backup files.

### 15 — AD Authentication and LDAP Diagnostics

**File:** `15-AD-Authentication-LDAP.ps1`

Performs Active Directory authentication and connectivity diagnostics, including domain controller discovery, DNS checks, LDAP/LDAPS connectivity, and SPN information.

### 16 — Enterprise Infrastructure Audit

**File:** `16-Enterprise-InfrastructureAudit.ps1`

Audits enterprise infrastructure components, including Windows Server roles and features, Failover Clustering, Hyper-V, Remote Desktop Services, WSUS, MECM, and certificate authority information.

## Automated Task Schedule

The master setup script defines the following schedules:

| Script | Frequency | Schedule |
|---|---|---|
| 01 — Server Health | Daily | 07:00 AM |
| 02 — Service Monitoring | Daily | 07:00 AM |
| 03 — Storage Monitoring | Daily | 07:00 AM |
| 04 — Event Log Monitoring | Daily | 07:00 AM |
| 05 — Active Directory Audit | Weekly | Sunday, 08:00 AM |
| 06 — DNS/DHCP Monitoring | Daily | 07:00 AM |
| 07 — IIS/File Server Audit | Daily | 07:00 AM |
| 08 — Backup/Patch Audit | Weekly | Sunday, 08:00 AM |
| 09 — Remote Server Audit | Monthly | First day, 09:00 AM |
| 10 — SQL Server Health | Weekly | Monday, 07:30 AM |
| 11 — SQL Database Backup | Weekly | Tuesday, 08:00 AM |
| 12 — Defender Security | Weekly | Wednesday, 07:30 AM |
| 13 — AD Security | Weekly | Thursday, 08:00 AM |
| 14 — GPO Configuration | Weekly | Friday, 08:00 AM |
| 15 — AD Authentication | Weekly | Saturday, 08:00 AM |
| 16 — Enterprise Infrastructure | Weekly | Sunday, 09:00 AM |

All sixteen scheduled tasks are defined in the master setup script.

### Task Scheduler Configuration

- Task Scheduler folder: `\PowerShell-Scripts\`
- Execution account: Inherited from the existing Task 01 configuration.
- Privilege level: Highest.
- Missed-start handling: Enabled.
- PowerShell executable: PowerShell 7 (`pwsh.exe`).

## Requirements

- Windows Server
- PowerShell 7
- Administrator privileges for initial task registration
- Appropriate Windows Server roles and features for the scripts being used
- Active Directory PowerShell module for Active Directory operations
- SQL Server connectivity for SQL Server monitoring and auditing
- Network connectivity and suitable permissions for remote auditing

Some scripts require specific server roles, modules, permissions, or configured infrastructure components.

## Installation and Usage

### 1. Clone the Repository

```powershell
git clone git@github.com:aashutoshpandey01/Windows-Server-AD-Automation.git
```

### 2. Navigate to the Project

```powershell
cd Windows-Server-AD-Automation
```

### 3. Run an Individual Script

Example:

```powershell
.\scripts\01-ServerHealth.ps1
```

Run PowerShell as an administrator when the script requires elevated privileges.

### 4. Configure Scheduled Tasks

Open an elevated PowerShell 7 session and execute:

```powershell
.\scripts\00-Create-ScheduledTasks.ps1
```

The master setup script creates or updates the scheduled tasks while preserving the existing configuration of tasks 01–09.

### 5. Verify Scheduled Tasks

```powershell
Get-ScheduledTask -TaskPath "\PowerShell-Scripts\"
```

Check the task execution information:

```powershell
Get-ScheduledTaskInfo -TaskName "01-ServerHealth-Daily" -TaskPath "\PowerShell-Scripts\"
```

## Logs and Reports

The project uses two main directories:

- `Logs/` — stores execution transcripts.
- `Reports/` — stores generated operational reports.

Each monitoring script creates its own subdirectory under both locations.

Every execution generates a separate report and transcript log using a timestamped filename.

Filename format:

```text
ScriptName_yyyy-MM-dd_HH-mm-ss.txt
```

Example:

```text
Reports/
└── 01-ServerHealth/
    ├── ServerHealth_2026-12-19_07-00-00.txt
    └── ServerHealth_2026-12-20_07-00-00.txt

Logs/
└── 01-ServerHealth/
    ├── 01-ServerHealth_2026-12-19_07-00-00.txt
    └── 01-ServerHealth_2026-12-20_07-00-00.txt
```

This allows previous reports and execution logs to be retained without overwriting files from earlier runs.

Generated log and report files are excluded from Git tracking through `.gitignore`.

The `.gitkeep` files preserve the main `Logs/` and `Reports/` directories in the repository.

## Important Notes

- Review script configuration and environment requirements before running scripts on production servers.
- Update any environment-specific settings before using the scripts on another server.
- Remote auditing requires appropriate connectivity and permissions.
- Running tasks under a local account does not automatically grant access to remote network resources.
- Scheduled execution does not replace manual verification of script results.
- Review generated reports and logs regularly.
- Timestamped filenames help preserve historical execution records.
- A successful script execution does not necessarily mean every audited component is healthy; review the generated findings.

## Technologies Used

- Windows Server
- PowerShell 7
- Active Directory
- DNS and DHCP
- IIS
- Microsoft SQL Server
- Microsoft Defender
- Windows Task Scheduler
- Group Policy
- LDAP/LDAPS
- Git and GitHub

## Skills Demonstrated

- Windows Server administration
- PowerShell scripting and automation
- Active Directory administration and auditing
- Infrastructure monitoring
- Windows services and event log troubleshooting
- Storage administration
- DNS and DHCP operations
- IIS and file server administration
- SQL Server monitoring and backup auditing
- Windows security auditing
- Group Policy administration
- LDAP and LDAPS diagnostics
- Enterprise infrastructure auditing
- Scheduled task management
- Backup and patch auditing
- Remote server administration
- Git and GitHub version control

## Author

**Aashutosh Pandey**

GitHub: [@aashutoshpandey01](https://github.com/aashutoshpandey01)

Repository: [Windows-Server-AD-Automation](https://github.com/aashutoshpandey01/Windows-Server-AD-Automation)

---

*This project is part of a hands-on learning journey focused on Windows Server administration, infrastructure operations, and cloud infrastructure support.*