# Windows Server & Active Directory Automation

A practical PowerShell infrastructure administration and automation project focused on Windows Server monitoring, Active Directory auditing, network services, storage, IIS, backup and patch auditing, and remote server administration.

This project demonstrates real-world Windows Server administration tasks using PowerShell 7 and Windows Task Scheduler.

---

## Project Objectives

- Automate routine Windows Server administration tasks.
- Monitor server health, services, storage and event logs.
- Audit Active Directory users, groups and organizational units.
- Monitor DNS and DHCP infrastructure.
- Audit IIS websites, application pools and file server resources.
- Review backup and Windows patch information.
- Perform remote server administration checks.
- Schedule recurring administrative tasks using Windows Task Scheduler.

## Technology Stack

| Technology | Purpose |
|---|---|
| Windows Server 2025 | Server operating system |
| PowerShell 7.7.1 | Administration and automation |
| Active Directory | Identity and directory management |
| DNS / DHCP | Network infrastructure services |
| IIS | Web server administration |
| Windows Task Scheduler | Automated script execution |
| PowerShell Remoting | Remote administration |
| Git | Version control |
| GitHub | Source code hosting |
| VMware Workstation | Virtualized lab environment |

## Repository Structure

```text
Windows-Server-AD-Automation/
│
├── README.md
├── .gitignore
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
│   └── 09-RemoteServerAudit.ps1
│
├── Logs/
│   └── .gitkeep
│
└── Reports/
    └── .gitkeep
```

## Automation Scripts

### 00 - Scheduled Tasks Setup

**File:** `scripts/00-Create-ScheduledTasks.ps1`

**Purpose:**
Creates and configures Windows Task Scheduler tasks for recurring PowerShell administration scripts.

**Key functions:**
- Registers scheduled PowerShell scripts.
- Configures execution using SYSTEM.
- Enables highest privileges.
- Configures missed-start execution.
- Organizes tasks under a dedicated Task Scheduler folder.

**Execution:**

```powershell
.\00-Create-ScheduledTasks.ps1
```

### 01 - Server Health Monitoring

**File:** `scripts/01-ServerHealth.ps1`

**Purpose:**
Collects important Windows Server health information.

**Key functions:**
- Operating system information.
- CPU information and utilization.
- Memory information.
- Server uptime and system details.
- Basic infrastructure health checks.

### 02 - Windows Service Monitoring

**File:** `scripts/02-ServiceMonitoring.ps1`

**Purpose:**
Checks Windows services and identifies services that are not running as expected.

**Key functions:**
- Retrieves Windows service status.
- Identifies stopped services.
- Checks important infrastructure services.
- Provides service monitoring information.

### 03 - Storage Monitoring

**File:** `scripts/03-StorageMonitoring.ps1`

**Purpose:**
Monitors server storage capacity and available disk space.

**Key functions:**
- Lists disk volumes.
- Checks total disk capacity.
- Calculates available storage.
- Identifies volumes with low free space.

### 04 - Windows Event Log Monitoring

**File:** `scripts/04-EventLogMonitoring.ps1`

**Purpose:**
Reviews Windows event logs for system and operational issues.

**Key functions:**
- Checks Windows event logs.
- Identifies error and warning events.
- Reviews relevant event information.
- Supports troubleshooting and incident investigation.

### 05 - Active Directory Audit

**File:** `scripts/05-ActiveDirectoryAudit.ps1`

**Purpose:**
Collects and audits Active Directory information.

**Key functions:**
- User account information.
- Group information.
- Organizational unit information.
- Directory account auditing.
- Supports basic identity administration reviews.

**Requirement:** Active Directory PowerShell module and appropriate domain permissions.

### 06 - DNS and DHCP Monitoring

**File:** `scripts/06-DNS-DHCPMonitoring.ps1`

**Purpose:**
Checks important DNS and DHCP infrastructure components.

**Key functions:**
- DNS service and configuration checks.
- DHCP service information.
- Infrastructure status checks.
- Supports network service troubleshooting.

**Requirement:** Relevant DNS/DHCP management tools and permissions.

### 07 - IIS and File Server Audit

**File:** `scripts/07-IIS-FileServerAudit.ps1`

**Purpose:**
Reviews IIS and file server administration information.

**Key functions:**
- IIS website information.
- Application pool status.
- File server resource auditing.
- Shared resource and infrastructure checks.

**Requirement:** IIS management tools and appropriate file server permissions.

### 08 - Backup and Patch Audit

**File:** `scripts/08-Backup-PatchAudit.ps1`

**Purpose:**
Reviews backup-related information and Windows patch status.

**Key functions:**
- Backup status checks.
- Windows update and patch information.
- Administrative audit information.
- Helps identify maintenance and backup review requirements.

**Note:** This is an auditing script. Its execution should not be confused with creating or running a backup job.

### 09 - Remote Server Audit

**File:** `scripts/09-RemoteServerAudit.ps1`

**Purpose:**
Performs administrative checks against remote Windows servers.

**Key functions:**
- Remote server connectivity checks.
- Remote system information.
- Server status auditing.
- Supports centralized infrastructure administration.

**Requirement:** Network connectivity, configured PowerShell Remoting and appropriate remote permissions.

---

## Scheduled Automation

The administration scripts are configured through Windows Task Scheduler.

| Script | Frequency | Schedule |
|---|---|---|
| 01 - Server Health | Daily | 07:00 AM |
| 02 - Service Monitoring | Daily | 07:00 AM |
| 03 - Storage Monitoring | Daily | 07:00 AM |
| 04 - Event Log Monitoring | Daily | 07:00 AM |
| 05 - Active Directory Audit | Weekly | Sunday, 08:00 AM |
| 06 - DNS/DHCP Monitoring | Daily | 07:00 AM |
| 07 - IIS/File Server Audit | Daily | 07:00 AM |
| 08 - Backup/Patch Audit | Weekly | Sunday, 08:00 AM |
| 09 - Remote Server Audit | Monthly | First day, 09:00 AM |

### Scheduled Task Configuration

- Execution account: SYSTEM
- Privilege level: Highest
- Missed execution: Run as soon as possible after a scheduled start is missed.
- PowerShell executable: `pwsh.exe`
- Task Scheduler folder: `\PowerShell-Scripts\`

Script 08 is registered separately in the current lab configuration. The master setup script should include it before being used to recreate all nine scheduled tasks on another system.

## Installation and Requirements

### Prerequisites

1. Windows Server or a compatible Windows environment.
2. PowerShell 7.
3. Administrative permissions where required.
4. Required PowerShell modules and Windows management tools.
5. Network access to remote systems where applicable.
6. Configured Active Directory and PowerShell Remoting for domain-specific tasks.

Some scripts depend on Windows Server roles and features such as AD DS, DNS, DHCP, IIS and Windows Server Backup.

Install only the features and management tools needed for the scripts you intend to execute.

## Running the Scripts

Open PowerShell with appropriate administrative permissions.

Navigate to the scripts directory:

```powershell
Set-Location "C:\AdminAutomation\powershell-scripts\scripts"
```

Run an individual script:

```powershell
.\01-ServerHealth.ps1
```

Run all nine administration scripts sequentially:

```powershell
Get-ChildItem ".\0[1-9]-*.ps1" |
Sort-Object Name |
ForEach-Object {
    Write-Host "`nRunning $($_.Name)" -ForegroundColor Cyan
    & $_.FullName
}
```

The command above executes scripts 01 through 09. It does not execute the scheduled-task setup script.

To inspect registered scheduled tasks:

```powershell
Get-ScheduledTask -TaskPath "\PowerShell-Scripts\"
```

To inspect their execution information:

```powershell
Get-ScheduledTask -TaskPath "\PowerShell-Scripts\" |
ForEach-Object {
    $_ | Get-ScheduledTaskInfo
}
```

## Logs and Reports

The project contains dedicated directories for generated operational data:

- `Logs/` - Intended for script execution logs and monitoring records.
- `Reports/` - Intended for generated administrative audit reports.

Generated logs and reports are excluded from Git tracking to avoid committing machine-specific runtime data.

## Security and Operational Considerations

- Review scripts before executing them in production.
- Use the minimum permissions required for each task.
- Protect administrative credentials.
- Configure PowerShell Remoting securely.
- Verify remote server permissions and connectivity.
- Test changes in a lab environment before production deployment.
- Review script output and generated reports after execution.
- Validate backup status independently when required.

## Skills Demonstrated

- Windows Server Administration
- PowerShell Scripting and Automation
- Active Directory Administration
- DNS and DHCP Management
- IIS Administration
- File Server Auditing
- Server Health Monitoring
- Storage Monitoring
- Windows Event Log Analysis
- Backup and Patch Auditing
- Windows Task Scheduler
- PowerShell Remoting
- Git and GitHub

## Author

**GitHub:** [@aashutoshpandey01](https://github.com/aashutoshpandey01)

**Repository:** [Windows-Server-AD-Automation](https://github.com/aashutoshpandey01/Windows-Server-AD-Automation)

---

This project is maintained as a practical Windows Server infrastructure administration and automation lab.
