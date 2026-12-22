
# Defender Security Audit

# 1. Folder setup
$Base = "C:\AdminAutomation\PowerShell-Scripts"

$ReportFolder = "$Base\Reports\12-Defender-SecurityAudit"
$LogFolder = "$Base\Logs\12-Defender-SecurityAudit"

$Timestamp = Get-Date -Format "yyyy-MM-dd_HH-mm-ss"

$ReportFile = "$ReportFolder\12-Defender-SecurityAudit_$Timestamp.txt"
$LogFile = "$LogFolder\12-Defender-SecurityAudit_$Timestamp.txt"

New-Item -Path "$Base\Scripts" -ItemType Directory -Force | Out-Null
New-Item -Path $ReportFolder -ItemType Directory -Force | Out-Null
New-Item -Path $LogFolder -ItemType Directory -Force | Out-Null

# 2. Start logging
Start-Transcript -Path $LogFile

try {
    Write-Output "Starting Defender security audit..."

    Set-Content -Path $ReportFile -Value "DEFENDER SECURITY AUDIT"
    Add-Content -Path $ReportFile -Value "Date: $(Get-Date)"

    # 3. Microsoft Defender service
    Add-Content -Path $ReportFile -Value "`n--- DEFENDER SERVICE ---"

    Get-Service -Name WinDefend -ErrorAction SilentlyContinue |
    Select-Object Name, DisplayName, Status |
    Format-List |
    Out-File -FilePath $ReportFile -Append

    # 4. Defender protection status
    Add-Content -Path $ReportFile -Value "`n--- DEFENDER PROTECTION STATUS ---"

    Get-MpComputerStatus |
    Select-Object AMServiceEnabled, AntivirusEnabled,
    RealTimeProtectionEnabled, BehaviorMonitorEnabled,
    IoavProtectionEnabled, AntivirusSignatureLastUpdated |
    Format-List |
    Out-File -FilePath $ReportFile -Append

    # 5. Threat history
    Add-Content -Path $ReportFile -Value "`n--- DEFENDER THREAT HISTORY ---"

    Get-MpThreatDetection |
    Select-Object ThreatID, ThreatStatusID, InitialDetectionTime,
    LastThreatStatusChangeTime, Resources |
    Format-List |
    Out-File -FilePath $ReportFile -Append

    # 6. Windows Firewall status
    Add-Content -Path $ReportFile -Value "`n--- WINDOWS FIREWALL STATUS ---"

    Get-NetFirewallProfile |
    Select-Object Name, Enabled, DefaultInboundAction,
    DefaultOutboundAction |
    Format-Table -AutoSize |
    Out-File -FilePath $ReportFile -Append

    Write-Output "Defender security audit report generated successfully."
}
catch {
    Write-Warning "Defender security audit failed."
    Write-Output $_
}
finally {
    Write-Output "Security audit completed."
    Stop-Transcript
}
