# ==========================================
# Windows Server Service Monitor
# ==========================================

$services = @(
    "ADWS",
    "DNS",
    "DHCPServer",
    "W3SVC",
    "wuauserv"
)

Write-Host "==========================================" -ForegroundColor Cyan
Write-Host "       WINDOWS SERVICE MONITOR             " -ForegroundColor Cyan
Write-Host "==========================================" -ForegroundColor Cyan

foreach ($serviceName in $services) {

    $service = Get-Service -Name $serviceName -ErrorAction SilentlyContinue

    if ($null -eq $service) {
        Write-Host "$serviceName : Not Installed" -ForegroundColor Yellow
    }
    elseif ($service.Status -eq "Running") {
        Write-Host "$serviceName : Running" -ForegroundColor Green
    }
    else {
        Write-Host "$serviceName : $($service.Status)" -ForegroundColor Red
    }
}