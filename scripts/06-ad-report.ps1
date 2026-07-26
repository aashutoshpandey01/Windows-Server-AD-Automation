# ==========================================
# Active Directory Report
# ==========================================

Import-Module ActiveDirectory

$reportPath = "C:\AdminAutomation\reports\ad-report.txt"

"==========================================" | Out-File $reportPath
"       ACTIVE DIRECTORY REPORT" | Out-File $reportPath -Append
"==========================================" | Out-File $reportPath -Append
"Generated: $(Get-Date)" | Out-File $reportPath -Append

"`n--- USERS ---" | Out-File $reportPath -Append

Get-ADUser -Filter * |
    Select-Object Name, SamAccountName, Enabled |
    Format-Table -AutoSize |
    Out-String |
    Out-File $reportPath -Append

"`n--- GROUPS ---" | Out-File $reportPath -Append

Get-ADGroup -Filter * |
    Select-Object Name, GroupScope, GroupCategory |
    Format-Table -AutoSize |
    Out-String |
    Out-File $reportPath -Append

"`n--- COMPUTERS ---" | Out-File $reportPath -Append

Get-ADComputer -Filter * |
    Select-Object Name, Enabled |
    Format-Table -AutoSize |
    Out-String |
    Out-File $reportPath -Append

"`n--- DISABLED USERS ---" | Out-File $reportPath -Append

Get-ADUser -Filter 'Enabled -eq $false' |
    Select-Object Name, SamAccountName |
    Format-Table -AutoSize |
    Out-String |
    Out-File $reportPath -Append

Write-Host "AD report created:" -ForegroundColor Green
Write-Host $reportPath