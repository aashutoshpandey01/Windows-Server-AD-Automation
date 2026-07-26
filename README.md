# Windows Server + Active Directory Automation with PowerShell

## What is this repository?

### Question: What is the purpose of this project?

**Answer:**
This project demonstrates practical Windows Server and Active Directory administration using PowerShell automation.

The goal is to automate common administrative tasks such as server health monitoring, service monitoring, Active Directory user management, reporting, backup checks, scheduled automation, logging, and version control.

---

### Question: What problem does this project solve?

**Answer:**
Windows Server administrators often perform repetitive tasks manually.

This project automates routine operations so that administrators can:

* Monitor server health
* Check critical services
* Manage Active Directory users
* Create users in bulk
* Identify inactive users
* Generate administration reports
* Check backup status
* Schedule recurring automation
* Store execution logs

---

### Question: What does the server health monitoring script check?

**Answer:**
The server health monitoring script checks important server resources, including:

* Server uptime
* CPU usage
* Memory usage
* Disk space
* Windows Firewall status
* Critical system errors

Script:

```text
scripts/01-server-health.ps1
```

---

### Question: How are Windows services monitored?

**Answer:**
The service monitoring script checks the status of important Windows Server services.

Examples include:

* Active Directory Web Services
* DNS
* DHCP
* IIS
* Windows Update

Script:

```text
scripts/02-service-monitor.ps1
```

---

### Question: How is Active Directory user administration automated?

**Answer:**
The project uses PowerShell to retrieve and display Active Directory user information.

The script can show:

* Domain users
* Enabled users
* Disabled users
* Total user count

Script:

```text
scripts/03-ad-user-management.ps1
```

---

### Question: How can multiple Active Directory users be created?

**Answer:**
User information can be stored in a CSV file and processed using PowerShell.

The bulk user creation script:

* Reads user data from CSV
* Creates multiple Active Directory accounts
* Checks whether an account already exists
* Prevents duplicate user creation

Script:

```text
scripts/04-bulk-user-creation.ps1
```

---

### Question: How are inactive Active Directory users identified?

**Answer:**
The project checks user activity and identifies enabled accounts that have not logged in for a defined period.

The results are exported into a CSV report for administrative review.

Script:

```text
scripts/05-inactive-user-report.ps1
```

Example output:

```text
reports/inactive-users.csv
```

---

### Question: How is Active Directory reporting automated?

**Answer:**
The AD reporting script generates an administration report containing information about the Active Directory environment.

The report can include:

* Users
* Groups
* Computers
* Disabled accounts

Script:

```text
scripts/06-ad-report.ps1
```

Example output:

```text
reports/ad-report.txt
```

---

### Question: How is backup status checked?

**Answer:**
The backup check script checks relevant Windows Server storage and backup information and generates a status report for administrative review.

Script:

```text
scripts/07-backup-check.ps1
```

Example output:

```text
reports/backup-status.txt
```

---

### Question: How does automatic server monitoring work?

**Answer:**
Windows Task Scheduler runs a master PowerShell script automatically every 15 minutes.

The workflow is:

```text
Windows Task Scheduler
        ↓
00-monitoring-task.ps1
        ↓
01-server-health.ps1
02-service-monitor.ps1
        ↓
logs/
```

This allows server health and service status to be checked automatically without manually running the scripts.

---

### Question: How does daily reporting work?

**Answer:**
A separate scheduled task runs the reporting scripts daily.

The workflow is:

```text
Windows Task Scheduler
        ↓
00-daily-reports-task.ps1
        ↓
05-inactive-user-report.ps1
06-ad-report.ps1
07-backup-check.ps1
        ↓
reports/
```

---

### Question: Where are execution logs stored?

**Answer:**
The automation generates execution logs using PowerShell transcript logging.

Logs are stored locally in:

```text
logs/
```

Example:

```text
logs/monitoring-YYYY-MM-DD_HH-mm-ss.log
logs/daily-reports-YYYY-MM-DD_HH-mm-ss.log
```

Logs help with:

* Troubleshooting
* Verifying scheduled task execution
* Reviewing previous automation runs
* Identifying script errors

---

### Question: Why are some scripts manual while others are scheduled?

**Answer:**
Monitoring and reporting scripts are suitable for automatic execution because they primarily collect information.

User management and bulk user creation can make changes to Active Directory. Therefore, these scripts are run manually when an administrator intentionally needs to perform those operations.

---

### Question: What is the project structure?

**Answer:**

```text
Windows-Server-AD-Automation/
│
├── scripts/
│   ├── 00-daily-reports-task.ps1
│   ├── 00-monitoring-task.ps1
│   ├── 01-server-health.ps1
│   ├── 02-service-monitor.ps1
│   ├── 03-ad-user-management.ps1
│   ├── 04-bulk-user-creation.ps1
│   ├── 05-inactive-user-report.ps1
│   ├── 06-ad-report.ps1
│   └── 07-backup-check.ps1
│
├── logs/
│   └── Generated locally
│
├── reports/
│   └── Generated locally
│
├── .gitignore
└── README.md
```

Generated logs and reports are intentionally excluded from Git tracking.

---

### Question: How is Git and GitHub used?

**Answer:**
Git is used for local version control, while GitHub stores the remote repository.

The workflow is:

```text
Modify PowerShell script
        ↓
git status
        ↓
git add
        ↓
git commit
        ↓
git push
        ↓
GitHub
```

The repository is connected to GitHub using SSH authentication.

---

### Question: What technologies are used?

**Answer:**

* Windows Server
* Active Directory Domain Services
* PowerShell
* Windows Task Scheduler
* Git
* GitHub
* SSH

---

### Question: What skills does this project demonstrate?

**Answer:**
This project demonstrates practical skills in:

* Windows Server administration
* Active Directory administration
* PowerShell scripting
* Server monitoring
* Windows service monitoring
* User administration
* CSV data processing
* Report generation
* Scheduled task automation
* Logging
* Troubleshooting
* Git version control
* GitHub repository management
* SSH authentication

---

## Project Status

* [x] Windows Server health monitoring
* [x] Windows service monitoring
* [x] Active Directory user management
* [x] Bulk Active Directory user creation
* [x] Inactive user reporting
* [x] Active Directory reporting
* [x] Backup status monitoring
* [x] Scheduled monitoring automation
* [x] Daily report automation
* [x] Execution logging
* [x] Git and GitHub integration

---

## Author

**Aashutosh Pandey**
