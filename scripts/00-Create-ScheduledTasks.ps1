
# PowerShell Scheduled Tasks - Master Setup
# Preserves existing tasks 01-09 and adds tasks 10-16.

$ErrorActionPreference = "Stop"

# 1. Configuration
if ((Split-Path $PSScriptRoot -Leaf) -eq "Scripts") {
    $Base = Split-Path $PSScriptRoot -Parent
}
else {
    $Base = $PSScriptRoot
}

$ScriptsFolder = Join-Path $Base "Scripts"
$FolderName = "PowerShell-Scripts"
$TaskFolderPath = "\$FolderName"

# 2. Connect to Task Scheduler
$Service = New-Object -ComObject Schedule.Service
$Service.Connect()

$TaskFolder = $Service.GetFolder($TaskFolderPath)

# 3. Read existing Task 01 configuration
$TemplateTask = $TaskFolder.GetTask("01-ServerHealth-Daily")
$TemplateDefinition = $TemplateTask.Definition

$PowerShell = $TemplateDefinition.Actions.Item(1).Path

if (-not $PowerShell) {
    throw "Could not read PowerShell executable from Task 01."
}

Write-Host "Existing Task 01 configuration loaded." -ForegroundColor Green

# 4. New scheduled scripts
$Tasks = @(
    @{
        Name = "10-SQLServer-Health-Monday"
        File = "10-SQLServer-HealthMonitoring.ps1"
        Day  = "Monday"
        Time = "07:30"
    }
    @{
        Name = "11-SQL-DatabaseBackup-Tuesday"
        File = "11-SQL-DatabaseBackupAudit.ps1"
        Day  = "Tuesday"
        Time = "08:00"
    }
    @{
        Name = "12-Defender-Security-Wednesday"
        File = "12-Defender-SecurityAudit.ps1"
        Day  = "Wednesday"
        Time = "07:30"
    }
    @{
        Name = "13-AD-Security-Thursday"
        File = "13-ActiveDirectory-SecurityAudit.ps1"
        Day  = "Thursday"
        Time = "08:00"
    }
    @{
        Name = "14-GPO-Configuration-Friday"
        File = "14-GPO-ConfigurationAudit.ps1"
        Day  = "Friday"
        Time = "08:00"
    }
    @{
        Name = "15-AD-Authentication-Saturday"
        File = "15-AD-Authentication-LDAP.ps1"
        Day  = "Saturday"
        Time = "08:00"
    }
    @{
        Name = "16-Enterprise-Infrastructure-Sunday"
        File = "16-Enterprise-InfrastructureAudit.ps1"
        Day  = "Sunday"
        Time = "09:00"
    }
)

# 5. Verify all seven scripts before making changes
foreach ($Task in $Tasks) {

    $ScriptPath = Join-Path $ScriptsFolder $Task.File

    if (-not (Test-Path $ScriptPath -PathType Leaf)) {
        throw "Missing script: $ScriptPath. No new tasks were created."
    }
}

Write-Host "All seven script files verified." -ForegroundColor Green

# 6. Weekly schedule values
$DayValues = @{
    Monday    = 2
    Tuesday   = 4
    Wednesday = 8
    Thursday  = 16
    Friday    = 32
    Saturday  = 64
    Sunday    = 1
}

# 7. Create or update tasks 10-16
foreach ($Task in $Tasks) {

    Write-Host "`nConfiguring $($Task.Name)..." -ForegroundColor Cyan

    # Copy the existing Task 01 definition
    $Definition = $TaskFolder.GetTask(
        "01-ServerHealth-Daily"
    ).Definition

    # Update PowerShell action
    $Action = $Definition.Actions.Item(1)

    $ScriptPath = Join-Path $ScriptsFolder $Task.File

    $Action.Path = $PowerShell
    $Action.Arguments = "-NoProfile -ExecutionPolicy Bypass -File `"$ScriptPath`""

    # Remove copied triggers
    $Triggers = $Definition.Triggers

    for ($i = $Triggers.Count; $i -ge 1; $i--) {
        $Triggers.Remove($i)
    }

    # Create weekly trigger
    $Trigger = $Triggers.Create(3)

    # Calculate next scheduled weekday
    $Today = (Get-Date).Date

    $TargetDay = [Enum]::Parse(
        [System.DayOfWeek],
        $Task.Day
    )

    $DaysUntil = (
        [int]$TargetDay - [int]$Today.DayOfWeek + 7
    ) % 7

    if ($DaysUntil -eq 0) {
        $DaysUntil = 7
    }

    $StartDate = $Today.AddDays($DaysUntil).Add(
        [TimeSpan]::Parse($Task.Time)
    )

    $Trigger.StartBoundary = $StartDate.ToString(
        "yyyy-MM-dd'T'HH:mm:ss"
    )

    $Trigger.DaysOfWeek = $DayValues[$Task.Day]
    $Trigger.WeeksInterval = 1
    $Trigger.Enabled = $true

    # Register using copied task configuration
    $TaskFolder.RegisterTaskDefinition(
        $Task.Name,
        $Definition,
        6,
        $null,
        $null,
        $null,
        $null
    ) | Out-Null

    Write-Host "Configured: $($Task.Name)" -ForegroundColor Green
}

# 8. Verify tasks 10-16
Write-Host "`nNew scheduled task verification:" -ForegroundColor Cyan

Get-ScheduledTask -TaskPath "$TaskFolderPath\" |
Where-Object { $_.TaskName -in $Tasks.Name } |
Select-Object TaskName, State,
    @{Name="RunAs";Expression={$_.Principal.UserId}},
    @{Name="RunLevel";Expression={$_.Principal.RunLevel}},
    @{Name="StartWhenAvailable";Expression={$_.Settings.StartWhenAvailable}} |
Format-Table -AutoSize

Write-Host "`nMaster scheduled task setup completed." -ForegroundColor Green
