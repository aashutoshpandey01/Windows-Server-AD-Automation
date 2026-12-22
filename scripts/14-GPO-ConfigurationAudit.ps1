
# GPO Configuration Health Audit

# 1. Folder setup
$Base = "C:\AdminAutomation\PowerShell-Scripts"

$ReportFolder = "$Base\Reports\14-GPO-ConfigurationAudit"
$LogFolder = "$Base\Logs\14-GPO-ConfigurationAudit"

$Timestamp = Get-Date -Format "yyyy-MM-dd_HH-mm-ss"

$ReportFile = "$ReportFolder\14-GPO-ConfigurationAudit_$Timestamp.txt"
$LogFile = "$LogFolder\14-GPO-ConfigurationAudit_$Timestamp.txt"

New-Item -Path "$Base\Scripts" -ItemType Directory -Force | Out-Null
New-Item -Path $ReportFolder -ItemType Directory -Force | Out-Null
New-Item -Path $LogFolder -ItemType Directory -Force | Out-Null

# 2. Start logging
Start-Transcript -Path $LogFile

try {
    Write-Output "Starting GPO configuration audit..."

    Set-Content -Path $ReportFile -Value "GPO CONFIGURATION HEALTH AUDIT"
    Add-Content -Path $ReportFile -Value "Date: $(Get-Date)"

    # 3. GPO inventory
    Add-Content -Path $ReportFile -Value "`n--- GPO INVENTORY ---"

    Get-GPO -All |
    Select-Object DisplayName, Id, GpoStatus, CreationTime, ModificationTime |
    Format-Table -AutoSize |
    Out-File -FilePath $ReportFile -Append

    # 4. GPO reports
    Add-Content -Path $ReportFile -Value "`n--- GPO REPORTS ---"

    Get-GPO -All |
    ForEach-Object {
        Get-GPOReport -Guid $_.Id -ReportType Html -Path "$ReportFolder\$($_.DisplayName).html"
    }

    Add-Content -Path $ReportFile -Value "HTML reports saved in: $ReportFolder"

    # 5. Applied Group Policies
    Add-Content -Path $ReportFile -Value "`n--- APPLIED GROUP POLICIES ---"

    gpresult /r |
    Out-File -FilePath $ReportFile -Append

    # 6. GPO backup status
    Add-Content -Path $ReportFile -Value "`n--- GPO BACKUP STATUS ---"

    Get-ChildItem -Path "$Base\GPO-Backups" -ErrorAction SilentlyContinue |
    Select-Object Name, LastWriteTime |
    Format-Table -AutoSize |
    Out-File -FilePath $ReportFile -Append

    Write-Output "GPO configuration audit report generated successfully."
}
catch {
    Write-Warning "GPO configuration audit failed."
    Write-Output $_
}
finally {
    Write-Output "GPO audit completed."
    Stop-Transcript
}
