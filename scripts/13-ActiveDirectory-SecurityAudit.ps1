
# Active Directory Security Audit

# 1. Folder setup
$Base = "C:\AdminAutomation\PowerShell-Scripts"

$ReportFolder = "$Base\Reports\13-ActiveDirectory-SecurityAudit"
$LogFolder = "$Base\Logs\13-ActiveDirectory-SecurityAudit"

$Timestamp = Get-Date -Format "yyyy-MM-dd_HH-mm-ss"

$ReportFile = "$ReportFolder\13-ActiveDirectory-SecurityAudit_$Timestamp.txt"
$LogFile = "$LogFolder\13-ActiveDirectory-SecurityAudit_$Timestamp.txt"

New-Item -Path "$Base\Scripts" -ItemType Directory -Force | Out-Null
New-Item -Path $ReportFolder -ItemType Directory -Force | Out-Null
New-Item -Path $LogFolder -ItemType Directory -Force | Out-Null

# 2. Start logging
Start-Transcript -Path $LogFile

try {
    Write-Output "Starting Active Directory security audit..."

    Set-Content -Path $ReportFile -Value "ACTIVE DIRECTORY SECURITY AUDIT"
    Add-Content -Path $ReportFile -Value "Date: $(Get-Date)"

    # 3. Privileged group membership
    Add-Content -Path $ReportFile -Value "`n--- PRIVILEGED GROUP MEMBERSHIP ---"

    Get-ADGroupMember -Identity "Domain Admins" |
    Select-Object Name, SamAccountName, ObjectClass |
    Format-Table -AutoSize |
    Out-File -FilePath $ReportFile -Append

    Get-ADGroupMember -Identity "Enterprise Admins" |
    Select-Object Name, SamAccountName, ObjectClass |
    Format-Table -AutoSize |
    Out-File -FilePath $ReportFile -Append

    Get-ADGroupMember -Identity "Schema Admins" |
    Select-Object Name, SamAccountName, ObjectClass |
    Format-Table -AutoSize |
    Out-File -FilePath $ReportFile -Append

    Get-ADGroupMember -Identity "Administrators" |
    Select-Object Name, SamAccountName, ObjectClass |
    Format-Table -AutoSize |
    Out-File -FilePath $ReportFile -Append

    # 4. Disabled accounts
    Add-Content -Path $ReportFile -Value "`n--- DISABLED USER ACCOUNTS ---"

    Get-ADUser -Filter 'Enabled -eq $false' |
    Select-Object Name, SamAccountName, Enabled |
    Format-Table -AutoSize |
    Out-File -FilePath $ReportFile -Append

    # 5. Locked accounts
    Add-Content -Path $ReportFile -Value "`n--- LOCKED USER ACCOUNTS ---"

    Search-ADAccount -LockedOut -UsersOnly |
    Select-Object Name, SamAccountName, Enabled |
    Format-Table -AutoSize |
    Out-File -FilePath $ReportFile -Append

    # 6. Failed login events
    Add-Content -Path $ReportFile -Value "`n--- FAILED LOGIN EVENTS (EVENT ID 4625) ---"

    Get-WinEvent -FilterHashtable @{LogName='Security'; Id=4625} -MaxEvents 20 |
    Select-Object TimeCreated, Id, ProviderName, Message |
    Format-List |
    Out-File -FilePath $ReportFile -Append

    Write-Output "Active Directory security audit report generated successfully."
}
catch {
    Write-Warning "Active Directory security audit failed."
    Write-Output $_
}
finally {
    Write-Output "Security audit completed."
    Stop-Transcript
}
