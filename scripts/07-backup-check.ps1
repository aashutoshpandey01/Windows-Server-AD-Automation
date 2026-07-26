# ==========================================
# Windows Server Backup Check
# ==========================================

$backupPath = "C:\AdminAutomation\reports\backup-status.txt"

"==========================================" | Out-File $backupPath
"       WINDOWS SERVER BACKUP CHECK" | Out-File $backupPath -Append
"==========================================" | Out-File $backupPath -Append
"Checked: $(Get-Date)" | Out-File $backupPath -Append

"`n--- Available Volumes ---" | Out-File $backupPath -Append

Get-Volume |
    Where-Object DriveLetter |
    Select-Object DriveLetter, FileSystem, HealthStatus, SizeRemaining, Size |
    Format-Table -AutoSize |
    Out-String |
    Out-File $backupPath -Append

"`n--- Windows Backup Feature ---" | Out-File $backupPath -Append

Get-WindowsFeature Windows-Server-Backup |
    Select-Object Name, InstallState |
    Format-Table -AutoSize |
    Out-String |
    Out-File $backupPath -Append

Write-Host "Backup status report created:" -ForegroundColor Green
Write-Host $backupPath