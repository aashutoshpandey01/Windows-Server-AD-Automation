# ==========================================
# Inactive Active Directory User Report
# ==========================================

Import-Module ActiveDirectory

$reportPath = "C:\AdminAutomation\reports\inactive-users.csv"

$cutoffDate = (Get-Date).AddDays(-30)

$inactiveUsers = Get-ADUser -Filter * -Properties LastLogonDate |
    Where-Object {
        $_.Enabled -eq $true -and
        (
            $null -eq $_.LastLogonDate -or
            $_.LastLogonDate -lt $cutoffDate
        )
    } |
    Select-Object Name, SamAccountName, Enabled, LastLogonDate

$inactiveUsers | Export-Csv -Path $reportPath -NoTypeInformation

Write-Host "Inactive user report created:" -ForegroundColor Green
Write-Host $reportPath
Write-Host "Users found: $($inactiveUsers.Count)"