# ==========================================
# Active Directory User Management
# ==========================================

Import-Module ActiveDirectory

Write-Host "==========================================" -ForegroundColor Cyan
Write-Host "       ACTIVE DIRECTORY USER MANAGEMENT    " -ForegroundColor Cyan
Write-Host "==========================================" -ForegroundColor Cyan

Write-Host "`n--- Domain Users ---"

Get-ADUser -Filter * |
    Select-Object Name, SamAccountName, Enabled |
    Format-Table -AutoSize

Write-Host "`n--- Disabled Users ---"

Get-ADUser -Filter 'Enabled -eq $false' |
    Select-Object Name, SamAccountName, Enabled |
    Format-Table -AutoSize

Write-Host "`n--- Total Users ---"

$totalUsers = (Get-ADUser -Filter *).Count

Write-Host "Total AD Users: $totalUsers"