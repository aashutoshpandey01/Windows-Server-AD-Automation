
# SQL Server Health Monitoring

# 1. Folder setup
$Base = "C:\AdminAutomation\PowerShell-Scripts"

$ReportFolder = "$Base\Reports\10-SQLServer-HealthMonitoring"
$LogFolder = "$Base\Logs\10-SQLServer-HealthMonitoring"

$Timestamp = Get-Date -Format "yyyy-MM-dd_HH-mm-ss"

$ReportFile = "$ReportFolder\10-SQLServer-HealthMonitoring_$Timestamp.txt"
$LogFile = "$LogFolder\10-SQLServer-HealthMonitoring_$Timestamp.txt"

New-Item -Path "$Base\Scripts" -ItemType Directory -Force | Out-Null
New-Item -Path $ReportFolder -ItemType Directory -Force | Out-Null
New-Item -Path $LogFolder -ItemType Directory -Force | Out-Null

# 2. Start logging
Start-Transcript -Path $LogFile

try {
    Write-Output "Starting SQL Server health check..."

    Set-Content -Path $ReportFile -Value "SQL SERVER HEALTH REPORT"
    Add-Content -Path $ReportFile -Value "Date: $(Get-Date)"

    # 3. SQL Server services
    Add-Content -Path $ReportFile -Value "`n--- SQL SERVER SERVICES ---"

    Get-Service | Where-Object {
        $_.Name -like "MSSQL*" -or $_.Name -like "SQL*"
    } |
    Select-Object Name, DisplayName, Status |
    Format-Table -AutoSize |
    Out-File -FilePath $ReportFile -Append

    # 4. Find installed SQL Server instances
    Add-Content -Path $ReportFile -Value "`n--- SQL SERVER INSTANCES ---"

    $RegistryPath = "HKLM:\SOFTWARE\Microsoft\Microsoft SQL Server\Instance Names\SQL"

    $Instances = @()

    if (Test-Path $RegistryPath) {

        $SQLInstances = Get-ItemProperty -Path $RegistryPath

        foreach ($Instance in $SQLInstances.PSObject.Properties) {

            if ($Instance.Name -notlike "PS*") {

                if ($Instance.Name -eq "MSSQLSERVER") {
                    $ServiceName = "MSSQLSERVER"
                    $ServerName = $env:COMPUTERNAME
                }
                else {
                    $ServiceName = "MSSQL`$$($Instance.Name)"
                    $ServerName = "$env:COMPUTERNAME\$($Instance.Name)"
                }

                $Service = Get-Service -Name $ServiceName -ErrorAction SilentlyContinue

                if ($Service) {

                    $Instances += [PSCustomObject]@{
                        Instance = $ServerName
                        Service  = $ServiceName
                        Status   = $Service.Status
                    }

                    Add-Content -Path $ReportFile -Value "`nInstance: $ServerName"
                    Add-Content -Path $ReportFile -Value "Service: $ServiceName"
                    Add-Content -Path $ReportFile -Value "Status: $($Service.Status)"
                }
            }
        }
    }

    if ($Instances.Count -eq 0) {
        Add-Content -Path $ReportFile -Value "No SQL Server instances found."
    }

    # 5. Database status and storage
    Add-Content -Path $ReportFile -Value "`n--- DATABASE STATUS AND STORAGE ---"

    foreach ($Instance in $Instances) {

        if ($Instance.Status -ne "Running") {
            Add-Content -Path $ReportFile -Value "`nSkipped: $($Instance.Instance) - Service is not running."
            continue
        }

        $Connection = New-Object System.Data.SqlClient.SqlConnection

        $Connection.ConnectionString = "Server=$($Instance.Instance);Database=master;Integrated Security=True;Encrypt=False;Connection Timeout=5"

        try {
            $Connection.Open()

            Add-Content -Path $ReportFile -Value "`nInstance: $($Instance.Instance)"
            Add-Content -Path $ReportFile -Value "Connection Status: Connected"

            $Command = $Connection.CreateCommand()

            $Command.CommandText = @"
SELECT
    d.name AS DatabaseName,
    d.state_desc AS DatabaseStatus,
    CAST(SUM(mf.size) * 8.0 / 1024 AS DECIMAL(18,2)) AS SizeMB
FROM sys.databases d
LEFT JOIN sys.master_files mf
    ON d.database_id = mf.database_id
GROUP BY d.name, d.state_desc
ORDER BY d.name
"@

            $Reader = $Command.ExecuteReader()

            while ($Reader.Read()) {

                $DatabaseName = $Reader["DatabaseName"]
                $DatabaseStatus = $Reader["DatabaseStatus"]
                $DatabaseSize = $Reader["SizeMB"]

                Add-Content -Path $ReportFile -Value "`nDatabase: $DatabaseName"
                Add-Content -Path $ReportFile -Value "Status: $DatabaseStatus"
                Add-Content -Path $ReportFile -Value "Size: $DatabaseSize MB"
            }

            $Reader.Close()

        }
        catch {
            Add-Content -Path $ReportFile -Value "Connection Failed: $($_.Exception.Message)"
            Write-Warning "Could not connect to $($Instance.Instance)"
        }
        finally {
            if ($Connection.State -ne "Closed") {
                $Connection.Close()
            }

            $Connection.Dispose()
        }
    }

    Write-Output "SQL Server health report generated successfully."
}
catch {
    Write-Warning "SQL Server health check failed."
    Write-Output $_
}
finally {
    Write-Output "Health check completed."
    Stop-Transcript
}
