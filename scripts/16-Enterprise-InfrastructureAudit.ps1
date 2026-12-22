
# Enterprise Infrastructure Audit

# 1. Folder setup
$Base = "C:\AdminAutomation\PowerShell-Scripts"

$ReportFolder = "$Base\Reports\16-Enterprise-InfrastructureAudit"
$LogFolder = "$Base\Logs\16-Enterprise-InfrastructureAudit"

$Timestamp = Get-Date -Format "yyyy-MM-dd_HH-mm-ss"

$ReportFile = "$ReportFolder\16-Enterprise-InfrastructureAudit_$Timestamp.txt"
$LogFile = "$LogFolder\16-Enterprise-InfrastructureAudit_$Timestamp.txt"

New-Item -Path "$Base\Scripts" -ItemType Directory -Force | Out-Null
New-Item -Path $ReportFolder -ItemType Directory -Force | Out-Null
New-Item -Path $LogFolder -ItemType Directory -Force | Out-Null

# 2. Start logging
Start-Transcript -Path $LogFile

try {
    Write-Output "Starting enterprise infrastructure audit..."

    Set-Content -Path $ReportFile -Value "ENTERPRISE INFRASTRUCTURE AUDIT"
    Add-Content -Path $ReportFile -Value "Date: $(Get-Date)"
    Add-Content -Path $ReportFile -Value "Computer: $env:COMPUTERNAME"

    # 3. Windows Server Roles and Features
    Add-Content -Path $ReportFile -Value "`n--- SERVER ROLES AND FEATURES ---"

    Get-WindowsFeature |
    Where-Object Installed |
    Select-Object DisplayName, Name, InstallState |
    Format-Table -AutoSize |
    Out-File -FilePath $ReportFile -Append

    # 4. Failover Cluster Health
    Add-Content -Path $ReportFile -Value "`n--- FAILOVER CLUSTER HEALTH ---"

    $ClusterFeature = Get-WindowsFeature -Name Failover-Clustering

    if ($ClusterFeature.Installed) {

        Add-Content -Path $ReportFile -Value "Failover Clustering: Installed"

        Get-Service -Name ClusSvc |
        Select-Object Name, Status |
        Format-Table -AutoSize |
        Out-File -FilePath $ReportFile -Append

        if (Get-Command Get-Cluster -ErrorAction SilentlyContinue) {

            Get-Cluster |
            Select-Object Name |
            Format-Table -AutoSize |
            Out-File -FilePath $ReportFile -Append

            Get-ClusterNode |
            Select-Object Name, State |
            Format-Table -AutoSize |
            Out-File -FilePath $ReportFile -Append

            Get-ClusterResource |
            Select-Object Name, State, ResourceType |
            Format-Table -AutoSize |
            Out-File -FilePath $ReportFile -Append
        }
        else {
            Add-Content -Path $ReportFile -Value "Cluster management cmdlets unavailable - Cluster details skipped."
        }
    }
    else {
        Add-Content -Path $ReportFile -Value "Failover Clustering: Not installed - Skipped"
    }

    # 5. Certificates and PKI
    Add-Content -Path $ReportFile -Value "`n--- CERTIFICATES AND PKI ---"

    Get-Service -Name CertSvc -ErrorAction SilentlyContinue |
    Select-Object Name, Status |
    Format-Table -AutoSize |
    Out-File -FilePath $ReportFile -Append

    Get-ChildItem Cert:\LocalMachine\My |
    Select-Object Subject, Issuer, NotAfter, Thumbprint |
    Format-Table -AutoSize |
    Out-File -FilePath $ReportFile -Append

    Get-ChildItem Cert:\LocalMachine\Root |
    Select-Object Subject, NotAfter, Thumbprint |
    Format-Table -AutoSize |
    Out-File -FilePath $ReportFile -Append

    # 6. Hyper-V
    Add-Content -Path $ReportFile -Value "`n--- HYPER-V ---"

    $HyperVFeature = Get-WindowsFeature -Name Hyper-V

    if ($HyperVFeature.Installed) {

        Add-Content -Path $ReportFile -Value "Hyper-V: Installed"

        Get-Service -Name vmms |
        Select-Object Name, Status |
        Format-Table -AutoSize |
        Out-File -FilePath $ReportFile -Append

        if (Get-Command Get-VM -ErrorAction SilentlyContinue) {
            Get-VM |
            Select-Object Name, State, CPUUsage, MemoryAssigned |
            Format-Table -AutoSize |
            Out-File -FilePath $ReportFile -Append
        }
        else {
            Add-Content -Path $ReportFile -Value "Hyper-V management cmdlets unavailable - VM details skipped."
        }
    }
    else {
        Add-Content -Path $ReportFile -Value "Hyper-V: Not installed - Skipped"
    }

    # 7. Remote Desktop Services
    Add-Content -Path $ReportFile -Value "`n--- REMOTE DESKTOP SERVICES ---"

    $RDSFeature = Get-WindowsFeature |
    Where-Object { $_.Name -like "RDS-*" -and $_.Installed }

    if ($RDSFeature) {

        $RDSFeature |
        Select-Object DisplayName, Name, InstallState |
        Format-Table -AutoSize |
        Out-File -FilePath $ReportFile -Append

        Get-Service -Name TermService |
        Select-Object Name, Status |
        Format-Table -AutoSize |
        Out-File -FilePath $ReportFile -Append
    }
    else {
        Add-Content -Path $ReportFile -Value "RDS: Not installed - Skipped"
    }

    # 8. WSUS
    Add-Content -Path $ReportFile -Value "`n--- WSUS ---"

    $WSUSFeature = Get-WindowsFeature -Name UpdateServices-Services

    if ($WSUSFeature.Installed) {

        Add-Content -Path $ReportFile -Value "WSUS: Installed"

        Get-Service -Name WsusService -ErrorAction SilentlyContinue |
        Select-Object Name, Status |
        Format-Table -AutoSize |
        Out-File -FilePath $ReportFile -Append
    }
    else {
        Add-Content -Path $ReportFile -Value "WSUS: Not installed - Skipped"
    }

    # 9. MECM
    Add-Content -Path $ReportFile -Value "`n--- MECM ---"

    $MECMService = Get-Service -Name CcmExec -ErrorAction SilentlyContinue

    if ($MECMService) {

        Add-Content -Path $ReportFile -Value "MECM Client: Detected"

        $MECMService |
        Select-Object Name, Status |
        Format-Table -AutoSize |
        Out-File -FilePath $ReportFile -Append
    }
    else {
        Add-Content -Path $ReportFile -Value "MECM Client: Not detected - Skipped"
    }

    Write-Output "Enterprise infrastructure audit report generated successfully."
}
catch {
    Write-Warning "Enterprise infrastructure audit failed."
    Write-Output $_
}
finally {
    Write-Output "Enterprise infrastructure audit completed."
    Stop-Transcript
}
