# ==========================================
# AdminAutomation - Daily Reports Task
# ==========================================

$projectRoot = "C:\AdminAutomation"
$scriptPath = "$projectRoot\scripts"
$logPath = "$projectRoot\logs"

$timestamp = Get-Date -Format "yyyy-MM-dd_HH-mm-ss"
$logFile = "$logPath\daily-reports-$timestamp.log"

Start-Transcript -Path $logFile

Write-Host "=========================================="
Write-Host " ADMIN AUTOMATION DAILY REPORTS"
Write-Host " Started: $(Get-Date)"
Write-Host "=========================================="

Write-Host "`n--- INACTIVE USER REPORT ---"
& "$scriptPath\05-inactive-user-report.ps1"

Write-Host "`n--- ACTIVE DIRECTORY REPORT ---"
& "$scriptPath\06-ad-report.ps1"

Write-Host "`n--- BACKUP STATUS REPORT ---"
& "$scriptPath\07-backup-check.ps1"

Write-Host "`n=========================================="
Write-Host " DAILY REPORTS COMPLETED"
Write-Host "=========================================="

Stop-Transcript