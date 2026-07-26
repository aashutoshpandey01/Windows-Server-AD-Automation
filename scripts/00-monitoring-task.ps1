# ==========================================
# AdminAutomation - Monitoring Task
# ==========================================

$projectRoot = "C:\AdminAutomation"
$scriptPath = "$projectRoot\scripts"
$logPath = "$projectRoot\logs"

$timestamp = Get-Date -Format "yyyy-MM-dd_HH-mm-ss"
$logFile = "$logPath\monitoring-$timestamp.log"

Start-Transcript -Path $logFile

Write-Host "=========================================="
Write-Host " ADMIN AUTOMATION MONITORING"
Write-Host " Started: $(Get-Date)"
Write-Host "=========================================="

Write-Host "`n--- SERVER HEALTH ---"
& "$scriptPath\01-server-health.ps1"

Write-Host "`n--- SERVICE MONITOR ---"
& "$scriptPath\02-service-monitor.ps1"

Write-Host "`n=========================================="
Write-Host " MONITORING COMPLETED"
Write-Host "=========================================="

Stop-Transcript