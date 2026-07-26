# ==========================================
# Windows Server Health Check
# ==========================================

Write-Host "==========================================" -ForegroundColor Cyan
Write-Host "       WINDOWS SERVER HEALTH CHECK        " -ForegroundColor Cyan
Write-Host "==========================================" -ForegroundColor Cyan

Write-Host "`nServer: $env:COMPUTERNAME"
Write-Host "Date: $(Get-Date)"

Write-Host "`n--- Uptime ---"
$os = Get-CimInstance Win32_OperatingSystem
$uptime = (Get-Date) - $os.LastBootUpTime
Write-Host "Uptime: $($uptime.Days) days, $($uptime.Hours) hours"

Write-Host "`n--- CPU ---"
$cpu = Get-CimInstance Win32_Processor |
    Measure-Object -Property LoadPercentage -Average

Write-Host "CPU Usage: $([math]::Round($cpu.Average, 2))%"

Write-Host "`n--- Memory ---"
$totalMemoryGB = [math]::Round($os.TotalVisibleMemorySize / 1MB, 2)
$freeMemoryGB = [math]::Round($os.FreePhysicalMemory / 1MB, 2)
$usedMemoryGB = $totalMemoryGB - $freeMemoryGB

Write-Host "Total Memory: $totalMemoryGB GB"
Write-Host "Used Memory: $usedMemoryGB GB"
Write-Host "Free Memory: $freeMemoryGB GB"

Write-Host "`n--- Disk ---"
Get-CimInstance Win32_LogicalDisk -Filter "DriveType=3" |
    Select-Object DeviceID,
        @{Name="SizeGB";Expression={[math]::Round($_.Size / 1GB, 2)}},
        @{Name="FreeGB";Expression={[math]::Round($_.FreeSpace / 1GB, 2)}}

Write-Host "`n--- Windows Firewall ---"
Get-NetFirewallProfile |
    Select-Object Name, Enabled

Write-Host "`n--- Critical Services ---"
Get-Service |
    Where-Object {
        $_.Name -in @(
            "ADWS",
            "DNS",
            "DHCPServer",
            "W3SVC",
            "wuauserv"
        )
    } |
    Select-Object Name, Status, StartType

Write-Host "`n--- Recent Critical Errors ---"
Get-WinEvent -FilterHashtable @{
    LogName = "System"
    Level = 1
} -MaxEvents 5 |
    Select-Object TimeCreated, ProviderName, Id, LevelDisplayName, Message

Write-Host "`n=========================================="
Write-Host "       HEALTH CHECK COMPLETED             "
Write-Host "=========================================="