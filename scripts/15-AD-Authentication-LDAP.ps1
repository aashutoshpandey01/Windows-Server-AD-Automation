
# AD Authentication & LDAP Diagnostic

# 1. Folder setup
$Base = "C:\AdminAutomation\PowerShell-Scripts"

$ReportFolder = "$Base\Reports\15-AD-Authentication-LDAP"
$LogFolder = "$Base\Logs\15-AD-Authentication-LDAP"

$Timestamp = Get-Date -Format "yyyy-MM-dd_HH-mm-ss"

$ReportFile = "$ReportFolder\15-AD-Authentication-LDAP_$Timestamp.txt"
$LogFile = "$LogFolder\15-AD-Authentication-LDAP_$Timestamp.txt"

New-Item -Path "$Base\Scripts" -ItemType Directory -Force | Out-Null
New-Item -Path $ReportFolder -ItemType Directory -Force | Out-Null
New-Item -Path $LogFolder -ItemType Directory -Force | Out-Null

# 2. Start logging
Start-Transcript -Path $LogFile

try {
    Write-Output "Starting AD authentication and LDAP diagnostic..."

    # 3. Automatic domain and DC discovery
    $Domain = (Get-ADDomain).DNSRoot
    $DCInfo = Get-ADDomainController -Discover

    $DC = [string]($DCInfo.HostName | Select-Object -First 1)
    $DCName = [string]($DCInfo.Name | Select-Object -First 1)

    Set-Content -Path $ReportFile -Value "AD AUTHENTICATION & LDAP DIAGNOSTIC"
    Add-Content -Path $ReportFile -Value "Date: $(Get-Date)"
    Add-Content -Path $ReportFile -Value "Domain: $Domain"
    Add-Content -Path $ReportFile -Value "Domain Controller: $DC"

    # 4. Kerberos tickets
    Add-Content -Path $ReportFile -Value "`n--- KERBEROS TICKETS ---"

    klist |
    Out-File -FilePath $ReportFile -Append

    # 5. SPN checks
    Add-Content -Path $ReportFile -Value "`n--- SPN CHECKS ---"

    setspn -L $DCName |
    Out-File -FilePath $ReportFile -Append

    # 6. LDAP connectivity
    Add-Content -Path $ReportFile -Value "`n--- LDAP CONNECTIVITY (PORT 389) ---"

    Test-NetConnection $DC -Port 389 |
    Select-Object ComputerName, RemotePort, TcpTestSucceeded |
    Format-List |
    Out-File -FilePath $ReportFile -Append

    # 7. LDAPS connectivity
    Add-Content -Path $ReportFile -Value "`n--- LDAPS CONNECTIVITY (PORT 636) ---"

    Test-NetConnection $DC -Port 636 |
    Select-Object ComputerName, RemotePort, TcpTestSucceeded |
    Format-List |
    Out-File -FilePath $ReportFile -Append

    # 8. Domain Controller discovery
    Add-Content -Path $ReportFile -Value "`n--- DOMAIN CONTROLLER DISCOVERY ---"

    nltest "/dsgetdc:$Domain" |
    Out-File -FilePath $ReportFile -Append

    # 9. DNS check
    Add-Content -Path $ReportFile -Value "`n--- DNS CHECK ---"

    Resolve-DnsName $DC |
    Select-Object Name, Type, NameHost, IPAddress |
    Format-Table -AutoSize |
    Out-File -FilePath $ReportFile -Append

    # 10. Time synchronization
    Add-Content -Path $ReportFile -Value "`n--- TIME SYNCHRONIZATION ---"

    w32tm /query /status |
    Out-File -FilePath $ReportFile -Append

    Write-Output "AD authentication and LDAP diagnostic report generated successfully."
}
catch {
    Write-Warning "AD authentication and LDAP diagnostic failed."
    Write-Output $_
}
finally {
    Write-Output "AD diagnostic completed."
    Stop-Transcript
}
